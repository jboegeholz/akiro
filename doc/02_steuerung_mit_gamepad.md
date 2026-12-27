# Steuerung mit dem Gamepad

## Service einrichten

sudo usermod -aG dialout,input $USER

akiro.service nch /etc/systemd/system/akiro.service, <user> kopieren

sudo systemctl daemon-reload
sudo systemctl enable --now akiro
journalctl -u akiro -f