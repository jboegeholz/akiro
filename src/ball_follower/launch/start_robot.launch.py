from launch import LaunchDescription
from launch_ros.actions import Node
from launch_ros.parameter_descriptions import ParameterValue
from ament_index_python.packages import get_package_share_directory
from launch.actions import IncludeLaunchDescription
from launch.launch_description_sources import PythonLaunchDescriptionSource
import os

def generate_launch_description():
    teleop_dir = get_package_share_directory('akiro_teleop')
    description_dir = get_package_share_directory('akiro_description')

    twist_joy_launch_path = os.path.join(teleop_dir, 'launch', 'teleop_twist_joy.launch.py')

    twist_joy_launch_description = IncludeLaunchDescription(PythonLaunchDescriptionSource(twist_joy_launch_path))

    with open(os.path.join(description_dir, 'urdf', 'akiro.urdf'), encoding='utf-8') as urdf_file:
        robot_description = urdf_file.read()

    ld = LaunchDescription()
    robot_state_publisher_node = Node(
            package='robot_state_publisher',
            executable='robot_state_publisher',
            output='screen',
            parameters=[{'robot_description': ParameterValue(robot_description, value_type=str)}]
         )
    process_image_node = Node(
            package='ball_follower',
            executable='process_image'
         )
    follow_ball_node = Node(
            package='ball_follower',
            executable='follow_ball'
         )
    camera_node = Node(
            package='v4l2_camera',
            executable='v4l2_camera_node',
            name='v4l2_camera_node',
            output='screen',
            parameters=[{
                'video_device': '/dev/video0',
                'time_per_frame': [1, 6],
                'pixel_format': 'YUYV',
                'image_size': [640, 480]
            }]
        )
    drive_bot_node = Node(
            package='akiro_teleop',
            executable='openrb_drive_bot',
         )

    #ld.add_action(process_image_node)
    #ld.add_action(follow_ball_node)
    #ld.add_action(camera_node)
    ld.add_action(robot_state_publisher_node)
    ld.add_action(drive_bot_node)
    ld.add_action(twist_joy_launch_description)

    return ld
