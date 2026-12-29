import math


def twist_to_rpm(
    linear_x: float,
    angular_z: float,
    *,
    wheel_radius_m: float,
    wheel_base_m: float,
    angular_gain: float,
):
    """Convert forward (m/s) and yaw (rad/s) speeds to left and right RPM, positive forward."""
    turn_mps = angular_z * angular_gain * (wheel_base_m / 2.0)
    circumference = 2.0 * math.pi * wheel_radius_m
    left_rpm = (linear_x - turn_mps) / circumference * 60.0
    right_rpm = (linear_x + turn_mps) / circumference * 60.0
    return left_rpm, right_rpm


def limit_and_invert(rpm: float, *, max_rpm: float, invert: bool) -> float:
    """Apply the motor's mounting direction and symmetric speed limit."""
    if invert:
        rpm = -rpm
    return max(min(rpm, max_rpm), -max_rpm)
