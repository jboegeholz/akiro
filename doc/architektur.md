# Architektur

Diese Seite beschreibt, wie die Software von AKIRO aufgebaut ist: welche Nodes es
gibt, wie sie zusammenspielen und welche Parameter du beim Nachbau anpassen musst.

## Überblick

```mermaid
flowchart LR
    joy[joy_node] -->|/joy| teleop[teleop_node]
    teleop -->|/cmd_vel_prio| mux[twist_mux]
    cam[v4l2_camera_node] -->|/image_raw| img[process_image]
    img -->|/ball_keypoint| follow[follow_ball]
    follow -->|/cmd_vel| mux
    mux -->|/cmd_vel_out| drive[openrb_drive_bot]
    drive <-->|USB| motors[OpenRB-150 + Dynamixel]
    drive -->|/joint_states| rsp[robot_state_publisher]
```

Der Fahrbetrieb mit dem Gamepad funktioniert. Die Ballverfolgung ist noch in Arbeit.

## Fahrbefehle und Priorität

`twist_mux` entscheidet, welcher Fahrbefehl bei den Motoren ankommt:

| Quelle         | Topic           | Priorität | Timeout |
|----------------|-----------------|-----------|---------|
| Gamepad        | `/cmd_vel_prio` | 100       | 0,5 s   |
| Ballverfolgung | `/cmd_vel`      | 50        | 0,5 s   |

Das Gamepad hat Vorrang, solange die Freigabetaste gedrückt ist. So kannst du
jederzeit eingreifen, wenn der Roboter autonom fährt.

Neue autonome Funktionen veröffentlichen auf `/cmd_vel`, nie direkt auf
`/cmd_vel_out`. Sonst umgehen sie den Vorrang des Gamepads. Alle Fahrbefehle sind
vom Typ `geometry_msgs/TwistStamped`.

## Nodes

### `openrb_drive_bot` (Paket `akiro_teleop`)

Rechnet Fahrbefehle in Radgeschwindigkeiten um, steuert die Motoren und berechnet
aus den Encodern die Odometrie.

| Richtung  | Topic           | Typ                          |
|-----------|-----------------|------------------------------|
| Subscribe | `/cmd_vel_out`  | `geometry_msgs/TwistStamped` |
| Publish   | `/odom`         | `nav_msgs/Odometry`          |
| Publish   | `/joint_states` | `sensor_msgs/JointState`     |
| Publish   | `/tf`           | `odom` → `base_footprint`    |

**Kinematik** des Differentialantriebs:

```
v_links  = v − ω · k · b / 2
v_rechts = v + ω · k · b / 2
rpm      = v_rad / (2π · r) · 60
```

mit `v` = Lineargeschwindigkeit, `ω` = Winkelgeschwindigkeit, `b` = Spurweite,
`r` = Radradius, `v_rad` = Geschwindigkeit des jeweiligen Rads und
`k` = `angular_gain`.

**Sicherheit:** Kommt 0,5 s lang kein Befehl an, stoppt der Node die Motoren. Auch
beim Beenden werden sie gestoppt.

**Parameter, die du beim Nachbau prüfen solltest:**

| Parameter                         | Default         | Bedeutung                               |
|-----------------------------------|-----------------|-----------------------------------------|
| `port`                            | `/dev/ttyACM0`  | serieller Port des OpenRB-150           |
| `baud_rate`                       | `57600`         | muss zur Einstellung der Motoren passen |
| `left_motor_id`, `right_motor_id` | `1`, `2`        | Dynamixel-IDs                           |
| `invert_left`, `invert_right`     | `false`, `true` | Drehrichtung                            |
| `wheel_radius_m`                  | `0.0435`        | Radradius in Metern                     |
| `wheel_base_m`                    | `0.197`         | Spurweite in Metern                     |
| `angular_gain`                    | `2.0`           | Verstärkung der Drehung                 |
| `max_rpm`                         | `120.0`         | Maximaldrehzahl der Räder               |

Radradius und Spurweite stehen auch im URDF. Ändere immer beide Stellen. Alle
weiteren Parameter findest du in
[openrb_drive_bot.py](../src/akiro_teleop/akiro_teleop/openrb_drive_bot.py).

### `process_image` (Paket `ball_follower`)

Sucht im Kamerabild nach dem Ball und veröffentlicht den größten Treffer.

| Richtung  | Topic               | Typ                   |
|-----------|---------------------|-----------------------|
| Subscribe | `/image_raw`        | `sensor_msgs/Image`   |
| Publish   | `/ball_keypoint`    | `geometry_msgs/Point` |
| Publish   | `/ball_debug_image` | `sensor_msgs/Image`   |

In `/ball_keypoint` stehen:

- `x`, `y`: Position im Bild, normiert auf 0 bis 1 (Bildmitte = 0,5)
- `z`: Durchmesser des Balls in Pixeln, also abhängig von der Auflösung

Ablauf: Weichzeichnen → HSV-Farbraum → Farbfilter → Blob-Detection. Farbbereich und
Filterwerte stehen in
[blob_detector.py](../src/ball_follower/ball_follower/blob_detector.py).

`process_image` läuft auch per SSH ohne Display. Für die Vorschau auf einem
Rechner im selben ROS-2-Netz in `rqt_image_view` das Topic `/ball_debug_image`
auswählen. Nur solange das Topic abonniert ist, zeichnet der Node die Treffer
rot in die Filtermaske ein und sendet das Bild.

### `follow_ball` (Paket `ball_follower`)

Soll den Ball in der Bildmitte halten und über seine Größe den Abstand regeln. Die
Regelung ist noch nicht implementiert.

| Richtung  | Topic            | Typ                          |
|-----------|------------------|------------------------------|
| Subscribe | `/ball_keypoint` | `geometry_msgs/Point`        |
| Publish   | `/cmd_vel`       | `geometry_msgs/TwistStamped` |

Ist kein Ball zu sehen, sendet der Node nichts, und `openrb_drive_bot` stoppt die
Motoren nach Ablauf des Timeouts.

### `system_monitor` (Paket `system_monitor`)

Veröffentlicht einmal pro Sekunde CPU- und RAM-Auslastung auf `/cpu_load`. Der
Node ist unabhängig vom Rest und wird von keinem der unten genannten Launch-Files
gestartet. Die Felder beschreibt
[CpuLoad.msg](../src/akiro_interfaces/msg/CpuLoad.msg).

## Koordinatensysteme (TF)

```
odom
└── base_footprint            Boden, Mitte zwischen den Rädern
    └── base_link             Höhe der Radachse
        ├── left_wheel_link
        ├── right_wheel_link
        ├── caster_link
        └── level2_link
            ├── camera_link
            │   └── camera_optical_frame
            └── level3_link
                └── laser_frame
```

- `odom` → `base_footprint` kommt von `openrb_drive_bot`.
- Alles darunter kommt von `robot_state_publisher` aus dem
  [URDF](../src/akiro_description/urdf/akiro.urdf).

Raspberry Pi AI Camera und Lidar sind im URDF schon enthalten, ihre Treiber aber
noch nicht eingebunden. Die derzeit verwendete USB-Webcam ist im URDF nicht
beschrieben.

## Launch-Files

| Launch-File                                   | Startet                                                                              |
|-----------------------------------------------|--------------------------------------------------------------------------------------|
| `akiro_teleop drive_robot.launch.py`          | Gamepad und Motoren                                                                  |
| `ball_follower start_robot.launch.py`         | zusätzlich `robot_state_publisher`; Ballverfolgung ist vorbereitet, aber deaktiviert |
| `ball_follower test_blob_detection.launch.py` | nur Kamera und `process_image`, auch ohne Display                                     |
| `akiro_teleop teleop_twist_joy.launch.py`     | nur Gamepad und `twist_mux`, wird von den ersten beiden eingebunden                  |

Für das Robotermodell in RViz brauchst du `start_robot.launch.py`. Mit
`drive_robot.launch.py` fehlen die Koordinatensysteme unterhalb von
`base_footprint`.

## Hintergrund

- [Pakete und Nodes in ROS schreiben](https://creatronix.de/so-schreibst-du-pakete-und-nodes-in-ros/)
- [Den SimpleBlobDetector von OpenCV verwenden](https://creatronix.de/so-verwendest-du-den-simpleblobdetector-von-opencv/)
- [Die Kamera unter ROS 2 benutzen](https://creatronix.de/so-benutzt-du-die-kamera-unter-ros2/)
