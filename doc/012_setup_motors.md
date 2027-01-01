# Zugriff auf den Motorcontroller

Das OpenRB-150 ist per USB angeschlossen und erscheint als `/dev/ttyACM0`. Damit du ohne
`sudo` darauf zugreifen kannst, muss dein User in der Gruppe `dialout` sein:

```bash
sudo usermod -aG dialout $USER
```

Melde dich danach ab und wieder an.


## Motoren

Die beiden Dynamixel-Motoren müssen so eingestellt sein:

| Einstellung | Links | Rechts |
|-------------|-------|--------|
| ID          | 1     | 2      |
| Baudrate    | 57600 | 57600  |
| Protokoll   | 2.0   | 2.0    |

Weichen deine Motoren, Räder oder die Spurweite davon ab, passe die
[Parameter von `openrb_drive_bot`](architektur.md#openrb_drive_bot-paket-akiro_teleop) an.


