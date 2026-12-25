# AKIRO – Spezifikation

> Stand: 2026-12-23 · Beschreibt den Ist-Zustand des Repositories und offene Punkte.

## 1. Ziel

AKIRO ist eine Open-Source-Lernplattform für mobile Robotik auf Basis von **ROS 2 Lyrical**, inspiriert vom TurtleBot3
Burger. Der Roboter soll

1. per Gamepad fernsteuerbar sein,
2. einem (Tennis-)Ball autonom folgen können (Kamera + OpenCV),
3. als Lernobjekt für ROS-2-Konzepte dienen (Pakete, Launch-Files, Topics, QoS, TF, eigene Messages).

## 2. Hardware

| Komponente      | Beschreibung                                                                                         |
|-----------------|------------------------------------------------------------------------------------------------------|
| Rechner         | Raspberry Pi 4 oder 5, Ebene 2 (Ubuntu 26.04 / ROS 2 Lyrical)                                                |
| Motorcontroller | ROBOTIS OpenRB-150, per USB (`/dev/ttyACM0`, 57600 Baud)                                             |
| Antrieb         | 2 × Dynamixel-Servo (Protokoll 2.0), ID 1 = links, ID 2 = rechts, Velocity-Mode, Differentialantrieb |
| Kamera          | USB-Webcam (`/dev/video0`, 640×480, YUYV) über `v4l2_camera`                                         |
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
│   ├── akiro_description/    URDF und Meshes (Symlink auf 3d_models/stl)
│   ├── akiro_teleop/         Fahren mit dem Gamepad (Python): Antrieb, Odometrie, Teleop, Configs
│   ├── ball_tracker/         Ballverfolgung (Python), Hauptstart
│   ├── system_monitor/       C++: CPU-/RAM-Monitoring
│   ├── akiro_interfaces/     eigene Messages (CpuLoad)
│   └── my_first_package/     Lern-/Beispielpaket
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
                               └─► /joint_states ──► robot_state_publisher (akiro_description/urdf/akiro.urdf) ──► TF der Roboter-Links
```

TF-Baum: `odom` → `base_footprint` → `base_link` → Räder, Caster, `level2_link` (→ `camera_link` →
`camera_optical_frame`) und `level2_link` → `level3_link` → `laser_frame`.

### 4.2 Ballverfolgung (in Arbeit)

```
v4l2_camera_node ──► /image_raw ──► process_image ──► /ball_keypoint ──► follow_ball ──► /cmd_vel
```

### 4.3 Systemüberwachung

`system_monitor_node` ──► `cpu_load` (`akiro_interfaces/msg/CpuLoad`)

## 5. Nodes im Detail

### 5.1 `openrb_drive_bot` (akiro_teleop, Python)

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

### 5.4 Teleop (akiro_teleop, `teleop_twist_joy.launch.py`)

Startet `joy_node`, `teleop_twist_joy` (Remap `/cmd_vel` → `/cmd_vel_prio`, Config
`config/twist_joy_logitech.yaml`) und `twist_mux` (`config/twist_mux.yaml`).

### 5.5 `system_monitor_node` (C++)

Veröffentlicht `CpuLoad`: Gesamt- und Pro-Kern-CPU-Last, Kernanzahl, Load Average (1/5/15 min), CPU-Frequenz, RAM
gesamt/belegt/prozentual, Header.

### 5.6 `shutdown_button.py`

Standalone-Skript (kein ROS-Node): fährt den Pi bei gedrücktem Taster an GPIO 17 per `sudo shutdown now` herunter.

## 6. Launch-Files

| Datei                                                    | Inhalt                                                                                                 |
|----------------------------------------------------------|--------------------------------------------------------------------------------------------------------|
| `akiro_teleop/launch/drive_robot.launch.py`              | Minimalstart zum Fahren mit dem Gamepad: `openrb_drive_bot`, Teleop                                    |
| `ball_tracker/launch/start_robot.launch.py`              | Hauptstart. Aktiv: `robot_state_publisher`, `openrb_drive_bot`, Teleop. Auskommentiert: Kamera, `process_image`, `follow_ball` |
| `akiro_teleop/launch/teleop_twist_joy.launch.py`         | joy + teleop + twist_mux                                                                               |
| `ball_tracker/launch/test_blob_detection.launch.py`      | Test der Blob-Erkennung                                                                                |

## 7. Build & Betrieb

```bash
# Abhängigkeiten: apt-requirements.txt, pip install -r pip-requirements.txt
#   alternativ: ansible-playbook install_ros2_packages.yml
colcon build
source install/setup.bash
ros2 launch akiro_teleop drive_robot.launch.py   # nur Fahren mit dem Gamepad
ros2 launch ball_tracker start_robot.launch.py   # Hauptstart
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
| 10 | Lidar                           | RPLIDAR im CAD und URDF, aber kein Treiber im Launch                             | Treiber-Node mit Frame `laser_frame` ergänzen                   |
| 11 | URDF                            | Keine Massen (`<inertial>`)                                                      | Massen für Gazebo ergänzen                                      |

## 9. Mögliche nächste Schritte

1. Ballverfolgung lauffähig machen (Punkte 1, 2, 4, 5).
2. Lidar in Betrieb nehmen (Punkt 10).
3. Unit-Tests für die Kinematik von `openrb_drive_bot` (`_twist_to_rpm`, Clamping).
