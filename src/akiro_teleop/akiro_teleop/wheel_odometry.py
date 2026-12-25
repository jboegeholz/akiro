import math


def to_signed_32(value: int) -> int:
    """Interpret the lower 32 bits as a two's complement number."""
    return ((value + 0x80000000) & 0xFFFFFFFF) - 0x80000000


class WheelOdometry:
    """Differential drive odometry from absolute wheel encoder ticks (no ROS dependencies)."""

    def __init__(self, wheel_radius: float, wheel_base: float, ticks_per_rev: int):
        self.wheel_radius = wheel_radius
        self.wheel_base = wheel_base
        self.rad_per_tick = 2.0 * math.pi / ticks_per_rev

        self.x = 0.0
        self.y = 0.0
        self.theta = 0.0
        # Wheel angles since start in rad, positive = forward
        self.left_angle = 0.0
        self.right_angle = 0.0

        self._last_ticks = None

    def update(self, left_ticks: int, right_ticks: int):
        """Integrate new encoder readings (positive = forward). The first call sets the zero."""
        if self._last_ticks is None:
            self._last_ticks = (left_ticks, right_ticks)
            return

        # Differences modulo 2^32, so an encoder overflow causes no jump
        d_left = to_signed_32(left_ticks - self._last_ticks[0]) * self.rad_per_tick
        d_right = to_signed_32(right_ticks - self._last_ticks[1]) * self.rad_per_tick
        self._last_ticks = (left_ticks, right_ticks)

        self.left_angle += d_left
        self.right_angle += d_right

        distance, d_theta = self.body_motion(d_left, d_right)
        heading = self.theta + d_theta / 2.0
        self.x += distance * math.cos(heading)
        self.y += distance * math.sin(heading)
        theta = self.theta + d_theta
        self.theta = math.atan2(math.sin(theta), math.cos(theta))

    def body_motion(self, left: float, right: float):
        """Wheel angles (or rates) -> forward distance and rotation (or speeds) of the robot."""
        left_m = left * self.wheel_radius
        right_m = right * self.wheel_radius
        return (left_m + right_m) / 2.0, (right_m - left_m) / self.wheel_base
