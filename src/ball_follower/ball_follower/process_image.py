import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Image
from cv_bridge import CvBridge, CvBridgeError
import cv2
from geometry_msgs.msg import Point

from ball_follower.blob_detector import BlobDetector


class ImageSubscriber(Node):
    def __init__(self):
        super().__init__('process_image')

        self.subscription = self.create_subscription(
            Image,
            '/image_raw',
            self.listener_callback,
            10)
        self.get_logger().info('<< Subscribed to /image_raw')
        self.bridge = CvBridge()
        self.blob_detector = BlobDetector()

        self.publisher = self.create_publisher(Point, '/ball_keypoint', 10)
        self.debug_publisher = self.create_publisher(Image, '/ball_debug_image', 1)

    def listener_callback(self, msg):
        try:
            image = self.bridge.imgmsg_to_cv2(msg, "bgr8")
            self.get_logger().info('Receive image data...')
        except CvBridgeError:
            self.get_logger().error("CvBridgeError!")
            return

        keypoints, working_image = self.blob_detector.detect_blob(image)
        if keypoints:
            self.get_logger().info(f"Got keypoint: x: {keypoints[0].pt[0]} y: {keypoints[0].pt[1]} size: {keypoints[0].size}")
            # determine biggest keypoint
            biggest_keypoint = keypoints[0]
            for keypoint in keypoints:
                if keypoint.size > biggest_keypoint.size:
                    biggest_keypoint = keypoint
            normalized_keypoint = Point(x=biggest_keypoint.pt[0] / image.shape[1], y=biggest_keypoint.pt[1] / image.shape[0], z=biggest_keypoint.size)
            self.publisher.publish(normalized_keypoint)

        if self.debug_publisher.get_subscription_count() > 0:
            annotated = cv2.drawKeypoints(
                working_image, keypoints, None, (0, 0, 255),
                cv2.DRAW_MATCHES_FLAGS_DRAW_RICH_KEYPOINTS,
            )
            try:
                debug_msg = self.bridge.cv2_to_imgmsg(annotated, encoding='bgr8')
            except CvBridgeError as exc:
                self.get_logger().error(f'Could not convert debug image: {exc}')
                return
            debug_msg.header = msg.header
            self.debug_publisher.publish(debug_msg)


def main(args=None):
    rclpy.init(args=args)

    image_subscriber = ImageSubscriber()
    rclpy.spin(image_subscriber)

    image_subscriber.destroy_node()
    rclpy.shutdown()


if __name__ == '__main__':
    main()
