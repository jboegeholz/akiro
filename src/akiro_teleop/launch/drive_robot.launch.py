from launch import LaunchDescription
from launch_ros.actions import Node
from ament_index_python.packages import get_package_share_directory
from launch.actions import IncludeLaunchDescription
from launch.launch_description_sources import PythonLaunchDescriptionSource
import os


def generate_launch_description():
    """Minimal setup to drive the robot with the gamepad."""
    teleop_dir = get_package_share_directory('akiro_teleop')

    return LaunchDescription([
        # Gamepad: joy, teleop_twist_joy, twist_mux
        IncludeLaunchDescription(PythonLaunchDescriptionSource(
            os.path.join(teleop_dir, 'launch', 'teleop_twist_joy.launch.py'))),
        # Motors
        Node(
            package='akiro_teleop',
            executable='openrb_drive_bot',
            output='screen',
        ),
    ])
