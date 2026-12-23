# AKIRO – Spezifikation

> Stand: 2026-12-23 · Beschreibt den Ist-Zustand des Repositories und offene Punkte.

## 1. Ziel

AKIRO ist eine Open-Source-Lernplattform für mobile Robotik auf Basis von **ROS 2 Humble**, inspiriert vom TurtleBot3
Burger. Der Roboter soll

1. per Gamepad fernsteuerbar sein,
2. einem (Tennis-)Ball autonom folgen können (Kamera + OpenCV),
3. seine Umgebung mit einer Tiefenkamera (Kinect) als Punktwolke erfassen und Objekte segmentieren,
4. als Lernobjekt für ROS-2-Konzepte dienen (Pakete, Launch-Files, Topics, QoS, TF, eigene Messages).

## 2. Hardware

| Komponente      | Beschreibung                                                                                         |
|-----------------|------------------------------------------------------------------------------------------------------|
| Rechner         | Raspberry Pi 5, Ebene 2 (Ubuntu 22.04 / ROS 2 Humble)                                                |
| Motorcontroller | ROBOTIS OpenRB-150, per USB (`/dev/ttyACM0`, 57600 Baud)                                             |
| Antrieb         | 2 × Dynamixel-Servo (Protokoll 2.0), ID 1 = links, ID 2 = rechts, Velocity-Mode, Differentialantrieb |
| Kamera          | USB-Webcam (`/dev/video0`, 640×480, YUYV) über `v4l2_camera`                                         |
| Tiefenkamera    | Microsoft Kinect über `kinect_ros2`                                                                  |
| Eingabe         | Gamepad (Logitech oder Xbox) über `joy`                                                              |
| Shutdown-Taster | GPIO 17 (BCM, Pull-up, aktiv low)                                                                    |
| Lidar           | RPLIDAR A1M8 auf Ebene 3; im URDF enthalten, noch nicht im Launch                                    |
| Pi-Kamera       | Raspberry Pi AI Camera (IMX500), Halter auf Ebene 2; im URDF enthalten, noch nicht im Launch         |
| Stromversorgung | LiPo 2200 mAh, DC-DC-Wandler HW-851 (Ebene 1)                                                        |
| Mechanik        | 3D-Druckteile in `3d_models/` (OpenSCAD + STL): drei Grundplatten, Räder, Halter, Lidar-Haube        |

Geometrie-Defaults (parametrierbar): Radradius 0,0435 m, Spurweite 0,197 m, max. 120 RPM. Das URDF verwendet dieselben
Maße.

## 3. Repository-Struktur

```
akiro/
├── src/                      ROS-2-Workspace (colcon)
│   ├── ball_tracker/         Hauptpaket (Python): Antrieb, Odometrie, Teleop, Ballverfolgung, URDF
│   ├── image_pipeline_bringup/  Launch der Kinect-Punktwolken-Pipeline
│   ├── voxel_filter/         C++/PCL: Voxel-Downsampling
│   ├── plane_segmentation/   C++/PCL: Bodenebene vs. Objekte
│   ├── euclidean_cluster/    C++/PCL: Objekt-Clustering
│   ├── system_monitor/       C++: CPU-/RAM-Monitoring
│   ├── akiro_interfaces/     eigene Messages (CpuLoad)
│   ├── my_first_package/     Lern-/Beispielpaket
│   ├── image_pipeline/       Submodul (ros-perception, humble)
│   └── kinect_ros2/          Submodul (Fork, galactic-Branch)
├── test_opencv/              OpenCV-Experimente, HSV-Range-Detector, Tests
├── 3d_models/                Druckteile (OpenSCAD-Quellen in scad/, STL in stl/), Lizenz CC BY-NC-SA 4.0
├── apt-requirements.txt, pip-requirements.txt
├── ros2-packages.lock        eingefrorene ROS-Paketversionen
└── install_ros2_packages.yml Ansible-Playbook zur Installation aus dem Lock
```

## 4. Systemarchitektur

### 4.1 Antrieb & Teleoperation (aktiv)

```
joy_node ──► teleop_twist_joy ──► /cmd_vel_prio ─┐  (Prio 100, Timeout 0,5 s)
                                                 ├─► twist_mux ──► /cmd_vel_out ──► openrb_drive_bot ──► Dynamixel
follow_ball ──────────────────────► /cmd_vel ────┘  (Prio 50,  Timeout 0,5 s)
```

Das Gamepad hat immer Vorrang vor autonomen Fahrbefehlen.

Rückmeldung und TF:

```
Dynamixel ──► openrb_drive_bot ──► /odom, TF odom → base_footprint
                               └─► /joint_states ──► robot_state_publisher (urdf/akiro.urdf) ──► TF der Roboter-Links
```

TF-Baum: `odom` → `base_footprint` → `base_link` → Räder, Caster, `level2_link` (→ `camera_link` →
`camera_optical_frame`) und `level2_link` → `level3_link` → `laser_frame`. Die Kinect ist nicht angebunden (siehe §8).

### 4.2 Ballverfolgung (in Arbeit)

```
v4l2_camera_node ──► /image_raw ──► process_image ──► /ball_keypoint ──► follow_ball ──► /cmd_vel
```

### 4.3 3D-Wahrnehmung (in Arbeit)

```
kinect_ros2_node ──► /depth/image_raw + /depth/camera_info
      ──► depth_image_proc/point_cloud_xyz_node ──► /points
      ──► voxel_filter ──► /voxel_points
      ──► plane_segmentation ──► plane_points, objects_points
      ──► euclidean_cluster ──► clustered_points
```

Zusätzlich: statische TF `kinect_depth` → `kinect_depth_fixed` (RPY π, −π/2, −π/2).

### 4.4 Systemüberwachung

`system_monitor_node` ──► `cpu_load` (`akiro_interfaces/msg/CpuLoad`)

## 5. Nodes im Detail

### 5.1 `openrb_drive_bot` (ball_tracker, Python)

**Aufgabe:** Wandelt Twist-Kommandos in Radgeschwindigkeiten und steuert die Dynamixel direkt über `dynamixel_sdk`.

- **Subscribe:** `cmd_vel_topic` (Default `/cmd_vel_out`), `geometry_msgs/Twist`
- **Publish:** `/odom` (`nav_msgs/Odometry`), `/joint_states` (`sensor_msgs/JointState`), TF `odom` → `base_footprint`
  (abschaltbar über `publish_odom_tf`)
- **Kinematik:**
  `v_l = v − ω·k·b/2`, `v_r = v + ω·k·b/2` (k = `angular_gain`, b = `wheel_base_m`)
  `rpm = v / (2π·r) · 60`
- **Begrenzung:** ±`max_rpm`, danach Umrechnung in Rohwert (`velocity_unit_rpm` = 0,229) und Clamp auf das aus dem Servo
  gelesene Velocity Limit (Fallback 1023).
- **Initialisierung:** Ping je Motor → Torque aus → Velocity-Mode → Torque an → Velocity Limit lesen. Fehler führen zum
  Abbruch.
- **Odometrie:** Liest mit `odom_rate_hz` (20 Hz) Position und Geschwindigkeit beider Servos; `WheelOdometry`
  (`wheel_odometry.py`, ohne ROS-Abhängigkeit) integriert daraus die Pose. Encoder-Überläufe werden abgefangen, nach
  Lesefehlern wird die verpasste Bewegung beim nächsten Lesen nachgeholt.
- **Watchdog:** 20 Hz Timer; kommt länger als `cmd_timeout_sec` (0,5 s) kein Befehl, werden die Motoren einmalig
  gestoppt.
- **Shutdown:** Motoren stoppen (`stop_on_shutdown`), optional Torque aus, Port schließen.
- **Parameter:** `port`, `baud_rate`, `protocol_version`, `left_motor_id`, `right_motor_id`, `wheel_radius_m`,
  `wheel_base_m`, `angular_gain`, `velocity_unit_rpm`, `max_rpm`, `invert_left` (false), `invert_right` (true),
  `cmd_vel_topic`, `cmd_timeout_sec`, `stop_on_shutdown`, `disable_torque_on_shutdown`, Control-Table-Adressen
  (`addr_*`), `ticks_per_rev` (4096), `odom_rate_hz`, `odom_frame`, `base_frame`, `publish_odom_tf`,
  `left_joint_name`, `right_joint_name`.

### 5.2 `process_image` (ball_tracker, Python)

- **Subscribe:** `/image_raw` (`sensor_msgs/Image`)
- **Publish:** `/ball_keypoint` (`geometry_msgs/Point`): `x`, `y` normiert auf 0–1, `z` = Blob-Größe in Pixeln
- **Algorithmus (`BlobDetector`):** Gaussian Blur → HSV → `inRange` (35,31,18)– (74,255,255) → Invertieren →
  `SimpleBlobDetector` (Fläche 7000–25000, Circularity ≥ 0,5, Convexity ≥ 0,9, Inertia ≥ 0,5). Der größte Blob wird
  veröffentlicht.
- Zeigt ein Debug-Fenster (`cv2.imshow`).

### 5.3 `follow_ball` (ball_tracker, Python)

- **Subscribe:** `/ball_keypoint`
- **Publish:** `/cmd_vel` (`Twist`)
- **Soll-Verhalten:** Ball horizontal zentrieren (Winkelgeschwindigkeit aus Abweichung `x − 0,5`), Abstand über
  Blob-Größe regeln (Lineargeschwindigkeit). Bei fehlendem Ball stoppt der Roboter über den Watchdog/Timeout von
  twist_mux.
- **Ist-Zustand:** Regelung nicht implementiert (siehe §8).

### 5.4 Teleop (`teleop_twist_joy.launch.py`)

Startet `joy_node`, `teleop_twist_joy` (Remap `/cmd_vel` → `/cmd_vel_prio`, Config `twist_joy_logitech.yaml` bzw.
`twist_joy_xbox.yaml`) und `twist_mux` (`config/twist_mux.yaml`).

### 5.5 Punktwolken-Nodes (C++/PCL)

| Node                     | Input                       | Output                           | Parameter                                                                  |
|--------------------------|-----------------------------|----------------------------------|----------------------------------------------------------------------------|
| `voxel_node`             | `/points` (QoS best effort) | `/voxel_points`                  | `leaf_size` = 0,005                                                        |
| `plane_seg_node`         | `/voxel_points`             | `plane_points`, `objects_points` | –                                                                          |
| `euclidean_cluster_node` | `objects_points`            | `clustered_points`               | `cluster_tolerance` 0,02, `min_cluster_size` 100, `max_cluster_size` 25000 |

### 5.6 `system_monitor_node` (C++)

Veröffentlicht `CpuLoad`: Gesamt- und Pro-Kern-CPU-Last, Kernanzahl, Load Average (1/5/15 min), CPU-Frequenz, RAM
gesamt/belegt/prozentual, Header.

### 5.7 `shutdown_button.py`

Standalone-Skript (kein ROS-Node): fährt den Pi bei gedrücktem Taster an GPIO 17 per `sudo shutdown now` herunter.

## 6. Launch-Files

| Datei                                                    | Inhalt                                                                                                 |
|----------------------------------------------------------|--------------------------------------------------------------------------------------------------------|
| `ball_tracker/launch/start_robot.launch.py`              | Hauptstart. Aktiv: `robot_state_publisher`, `openrb_drive_bot`, Teleop. Auskommentiert: Kamera, `process_image`, `follow_ball` |
| `ball_tracker/launch/teleop_twist_joy.launch.py`         | joy + teleop + twist_mux                                                                               |
| `ball_tracker/launch/test_blob_detection.launch.py`      | Test der Blob-Erkennung                                                                                |
| `image_pipeline_bringup/launch/image_pipeline_launch.py` | Kinect → Punktwolke → Voxel → Ebene → Cluster                                                          |

## 7. Build & Betrieb

```bash
git submodule update --init --recursive
# Abhängigkeiten: apt-requirements.txt, pip install -r pip-requirements.txt
#   alternativ: ansible-playbook install_ros2_packages.yml
colcon build
source install/setup.bash
ros2 launch ball_tracker start_robot.launch.py
ros2 launch image_pipeline_bringup image_pipeline_launch.py
```

Voraussetzungen: User in Gruppe `dialout` (serieller Port), Kamera unter `/dev/video0`.

## 8. Bekannte Probleme / offene Punkte

| #  | Bereich                         | Problem                                                                          | Vorschlag                                                       |
|----|---------------------------------|----------------------------------------------------------------------------------|-----------------------------------------------------------------|
| 1  | `follow_ball.py`                | `linear_x`, `angular_z` undefiniert → `NameError` bei erster Nachricht           | P-Regler gemäß §5.3 implementieren                              |
| 2  | `start_robot.launch.py`         | Kamera/Ballverfolgung auskommentiert                                             | Per Launch-Argument zuschaltbar machen                          |
| 3  | README                          | `ros2 run … start_robot.launch.py`                                               | Korrekt: `ros2 launch …`                                        |
| 4  | `process_image.py`              | `cv2.imshow` blockiert headless-Betrieb auf dem Pi                               | Debug-Bild als Topic publizieren oder per Parameter abschaltbar |
| 5  | `process_image.py` / `setup.py` | `from blob_detector import …` nur über Workaround in `data_files`                | Relativer Import `from .blob_detector import …`                 |
| 6  | `shutdown_button.py`            | Kein ROS-Node, kein Entry Point                                                  | In Node überführen                                              |
| 7  | `setup.py`, `package.xml`       | Platzhalter für Beschreibung, Lizenz, Maintainer-Mail                            | Ausfüllen                                                       |
| 8  | `.gitignore`                    | `__pycache__/` nur in zwei Ordnern ignoriert                                     | Allgemeinen Eintrag `__pycache__/` ergänzen                     |
| 9  | `blob_detector.py`              | TODO „normalize keypoints“ (erfolgt bereits in `process_image`)                  | TODO entfernen                                                  |
| 10 | TF / URDF                       | Kinect-Frames (`kinect_depth`) nicht mit dem Roboter-TF-Baum verbunden           | Kinect als Link ins URDF aufnehmen                              |
| 11 | Lidar                           | RPLIDAR im CAD und URDF, aber kein Treiber im Launch                             | Treiber-Node mit Frame `laser_frame` ergänzen                   |
| 12 | URDF                            | Abstand der Ebenen (0,075 m) geschätzt, keine Massen (`<inertial>`)              | Nachmessen; Massen für Gazebo ergänzen                          |

## 9. Mögliche nächste Schritte

1. Ballverfolgung lauffähig machen (Punkte 1, 2, 4, 5).
2. Kinect in den TF-Baum aufnehmen (Punkt 10) und Punktwolken in das Roboter-Frame transformieren.
3. Cluster-Ergebnisse als Objektliste bzw. Marker für RViz publizieren.
4. Lidar in Betrieb nehmen (Punkt 11).
5. Unit-Tests für die Kinematik von `openrb_drive_bot` (`_twist_to_rpm`, Clamping).
