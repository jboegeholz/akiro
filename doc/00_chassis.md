# Zusammenbau des Chassis

## Aufbau

AKIRO besteht aus drei 3D-gedruckten Grundplatten, die übereinander sitzen:

| Ebene     | Bauteile                                                                          |
|-----------|-----------------------------------------------------------------------------------|
| 3 (oben)  | RPLIDAR A1M8 mit Haube                                                            |
| 2 (Mitte) | Raspberry Pi 4 oder 5, OpenRB-150, Halter für die Raspberry Pi AI Camera (IMX500) |
| 1 (unten) | Motoren mit Rädern, LiPo-Akku (2200 mAh), DC-DC-Wandler HW-851                    |

Die Druckteile (Grundplatten, Räder, Halter, Lidar-Haube) liegen als OpenSCAD-Quellen
und STL-Dateien in [3d_models](../3d_models/).

Lidar und AI Camera sind optional. Die Software unterstützt beide noch nicht, derzeit
wird eine normale Raspberry Pi Kamera verwendet.

## Motoren

Die beiden Dynamixel-Motoren müssen so eingestellt sein:

| Einstellung | Links | Rechts |
|-------------|-------|--------|
| ID          | 1     | 2      |
| Baudrate    | 57600 | 57600  |
| Protokoll   | 2.0   | 2.0    |

Weichen deine Motoren, Räder oder die Spurweite davon ab, passe die
[Parameter von `openrb_drive_bot`](architektur.md#openrb_drive_bot-paket-akiro_teleop) an.
