# Zusammenbau des Chassis
![akiro_beschriftet.jpg](../img/akiro_beschriftet.jpg)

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


## Bill of Material

| Artikel                | Anzahl | Stückpreis | Gesamtpreis |
|------------------------|--------|------------|-------------|
| Raspberry Pi 4B  4GB   | 1      | 100        | 100         |
| RPLIDAR A1             | 1      | 100        | 100         |
| Kamera                 | 1      | 30         | 30          |
| SD-Karte   32GB        | 1      | 12         | 12          |
| Robotis OpenRB 150     | 1      | 45         | 45          |
| Dynamixel XL430-W250-T | 2      | 36         | 72         |
| DC-DC Power Module     | 1      | 5          | 5           |
| URGENEX 11,2V 2200mAh  | 1      | 20          | 20          |
| Gamepad F710           | 1      | 35         | 35          |
| Akku                   | 1      | 30         | 30          |
| Schrauben-Sortiment    | 1      | 10         | 10          |
| mini breadboard        | 1      | 5          | 5           |