# Setup 
## SD-Karte flashen
### Etcher installieren
https://etcher.io/

### ROS2 Lyrical
https://creatronix.de/so-installierst-du-ros-2-auf-dem-raspberry-pi-ball-chaser-mit-ros2/

### apt Dependencies
Install all apt dependecies from [apt-requirements.txt](apt-requirements.txt)

## Python Dependencies
Install all python dependencies via 

    pip install -r pip-requirements.txt

## Build
    
    colcon build
    source install/setup.bash

## Start nodes via launchfile

    ros2 run ball_tracker start_robot.launch.py

## Trouble Shooting
### Check camera status

    v4l2-ctl --list-devices