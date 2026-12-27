# LIDAR-Setup

## Zugriff auf das USB-Device erlauben

    sudo chmod 777 /dev/ttyUSB0

## Slamtec Repo klonen

```bash
    cd ~/akiro/src
    git clone -b ros2 https://github.com/Slamtec/rplidar_ros.git
    cd ~/akiro/
    colcon build --symlink-install
```

## Beispiel-Launch-Datei zum Testen

```bash
    ros2 launch rplidar_ros view_rplidar_a1_launch.py
```

