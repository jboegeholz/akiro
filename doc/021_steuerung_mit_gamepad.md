# Steuerung mit dem Gamepad

```bash
sudo apt install ros-lyrical-teleop-twist-joy
sudo apt install ros-lyrical-twist-mux
sudo apt install ros-lyrical-dynamixel-sdk
sudo usermod -aG dialout,input $USER

```

## Tastenbelegung

Gilt für das Logitech F710 mit Schalter auf **X** und ausgeschalteter Mode-LED:

| Bedienelement               | Funktion               | Index in `/joy` |
|-----------------------------|------------------------|-----------------|
| LB (gedrückt halten)        | Freigabe               | `buttons[4]`    |
| Start (gedrückt halten)     | Freigabe mit Turbo     | `buttons[7]`    |
| Linker Stick vor / zurück   | vorwärts / rückwärts   | `axes[1]`       |
| Linker Stick links / rechts | Drehung links / rechts | `axes[0]`       |

Der Roboter fährt nur, solange LB oder Start gedrückt ist. Beim Loslassen stoppt er.
Turbo fährt derzeit genauso schnell wie die normale Freigabe, weil alle
Skalierungen auf `1.0` stehen.

Leuchtet die Mode-LED, sind Steuerkreuz und linker Stick vertauscht. Der Roboter
reagiert dann auf das Steuerkreuz, und zwar immer mit vollem Ausschlag. Mit der
Mode-Taste schaltest du zurück.

Die Belegung steht in
[twist_joy_logitech.yaml](../src/akiro_teleop/config/twist_joy_logitech.yaml).
Welchen Index eine Taste hat, zeigt `ros2 topic echo /joy` (gezählt wird ab 0).

## 

```bash
source install/setup.bash
ros2 launch akiro_teleop drive_robot.launch.py
```

## Optional: Service einrichten

akiro.service nach /etc/systemd/system/akiro.service, <user> kopieren

sudo systemctl daemon-reload
sudo systemctl enable --now akiro
journalctl -u akiro -f