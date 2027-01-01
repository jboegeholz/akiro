# AKIRO – ROS 2 Robot Project

AKIRO is an open source learning platform for mobile robotics, inspired by the
TurtleBot3 Burger. It is 3D-printed, built from off-the-shelf parts and runs
ROS 2 Lyrical on a Raspberry Pi.

![akiro_beschriftet.jpg](img/akiro_beschriftet.jpg)

## Status

| Feature                       | State       |
|-------------------------------|-------------|
| Driving with a gamepad        | working     |
| Wheel odometry and TF         | working     |
| Ball following with a camera  | in progress |
| Line following   | planned |
| Obstacle detection   | planned |
| Lidar                         | planned     |

Known problems and ideas are tracked in the
[issues](https://github.com/jboegeholz/akiro/issues).

## Hardware

- Raspberry Pi 4 or 5
- ROBOTIS OpenRB-150 motor controller
- 2 × Dynamixel XL430-W250-T
- Raspberry Pi Camera
- Logitech F710 gamepad
- LiPo battery (2200 mAh) and DC-DC converter
- 3D-printed chassis, see [3d_models](3d_models/)
- Optional: RPLIDAR A1, Raspberry Pi AI Camera (not yet supported in software)

## Quick start

You need an assembled robot and a Raspberry Pi with Ubuntu 26.04 and
ROS 2 Lyrical, see [Raspberry Pi setup](doc/010_setup_raspberry_pi.md).

## Documentation

The documentation is in German.

- [Chassis](doc/000_chassis_overview.md)
- [Raspberry Pi setup](doc/010_setup_raspberry_pi.md)
- [Architecture](doc/architektur.md)
- [3D models](3d_models/README.md)

Background articles are published on [creatronix.de](https://creatronix.de) (German).

## Repository structure

| Path                    | Content                            |
|-------------------------|------------------------------------|
| `src/akiro_teleop`      | motor control, odometry, gamepad   |
| `src/akiro_description` | URDF and meshes                    |
| `src/ball_follower`     | ball detection and following       |
| `src/system_monitor`    | CPU and RAM monitoring (C++)       |
| `src/akiro_interfaces`  | custom messages                    |
| `src/my_first_package`  | example package for learning ROS 2 |
| `3d_models`             | OpenSCAD sources and STL files     |
| `test_opencv`           | OpenCV experiments                 |
| `doc`                   | build and setup guides             |

## License

- Source code: [MIT](LICENSE), unless a package states otherwise
- 3D models in `3d_models/`: [CC BY-NC-SA 4.0](3d_models/LICENSE), non-commercial
  use only, see [3d_models/README.md](3d_models/README.md) for details
