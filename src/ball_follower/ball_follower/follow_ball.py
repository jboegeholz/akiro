# converts detected blob keypoints to drive commands
import rclpy
from rclpy.node import Node
from geometry_msgs.msg import Point, Vector3
from geometry_msgs.msg import TwistStamped


class FollowBall(Node):
    def __init__(self):
        super().__init__('follow_ball')

        self.subscription = self.create_subscription(
            Point,
            '/ball_keypoint',
            self.listener_callback,
            10)
        self.get_logger().info('<< Subscribed to /ball_keypoint')

        self.publisher = self.create_publisher(TwistStamped, '/cmd_vel', 10)

    def listener_callback(self, msg):
        x = msg.x
        y = msg.y
        size = msg.z
        self.get_logger().info(f"Received keypoint: x: {x} y: {y} size: {size}")
        # convert keypoint to drive command

        cmd = TwistStamped()
        cmd.header.stamp = self.get_clock().now().to_msg()
        cmd.header.frame_id = 'base_footprint'
        cmd.twist.linear = Vector3(x=linear_x)
        cmd.twist.angular = Vector3(z=angular_z)
        self.publisher.publish(cmd)

def main(args=None):
    rclpy.init(args=args)

    follow_ball = FollowBall()
    rclpy.spin(follow_ball)
    follow_ball.destroy_node()
    rclpy.shutdown()