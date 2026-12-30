# Steuerung mit dem Gamepad
sudo apt install ros-lyrical-teleop-twist-joy
sudo apt install ros-lyrical-twist-mux
sudo apt install ros-lyrical-dynamixel-sdk
sudo usermod -aG dialout,input $USER
sudo chmod 666 /tty/ttyACM0


## Service einrichten





akiro.service nch /etc/systemd/system/akiro.service, <user> kopieren

sudo systemctl daemon-reload
sudo systemctl enable --now akiro
journalctl -u akiro -f