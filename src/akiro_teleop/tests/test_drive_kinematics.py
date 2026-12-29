import math

import pytest

from akiro_teleop.drive_kinematics import limit_and_invert, twist_to_rpm
from akiro_teleop.wheel_odometry import WheelOdometry


# With a 5 cm wheel radius and a 20 cm track, turning the robot 180 degrees
# in place takes one revolution of each wheel in opposite directions.
SPEED_MPS = 0.1 * math.pi  # One wheel revolution per second.


@pytest.mark.parametrize(
    "linear_x, angular_z, expected_rpm",
    [
        pytest.param(0.0, 0.0, (0, 0), id="stop"),
        pytest.param(SPEED_MPS, 0.0, (60, 60), id="forward"),
        pytest.param(-SPEED_MPS, 0.0, (-60, -60), id="reverse"),
        pytest.param(0.0, math.pi, (-60, 60), id="turn-left-in-place"),
        pytest.param(0.0, -math.pi, (60, -60), id="turn-right-in-place"),
        pytest.param(SPEED_MPS, math.pi / 2, (30, 90), id="left-arc"),
        pytest.param(SPEED_MPS, -math.pi / 2, (90, 30), id="right-arc"),
    ],
)
def test_twist_to_rpm(linear_x, angular_z, expected_rpm):
    rpm = twist_to_rpm(
        linear_x, angular_z, wheel_radius_m=0.05, wheel_base_m=0.20, angular_gain=1.0
    )
    assert rpm == pytest.approx(expected_rpm)


def test_angular_gain_scales_only_the_turn():
    odom = WheelOdometry(0.0435, 0.197, 4096)
    left, right = twist_to_rpm(
        0.2, -0.5, wheel_radius_m=odom.wheel_radius, wheel_base_m=odom.wheel_base, angular_gain=2.0
    )
    rpm_to_rad_s = 2 * math.pi / 60
    motion = odom.body_motion(left * rpm_to_rad_s, right * rpm_to_rad_s)
    assert motion == pytest.approx((0.2, -1.0))


@pytest.mark.parametrize(
    "rpm, invert, expected",
    [
        (0, True, 0),
        (35, False, 35),
        (-35, False, -35),
        (35, True, -35),
        (-35, True, 35),
        (100, False, 80),
        (-100, False, -80),
        (100, True, -80),
        (-100, True, 80),
    ],
)
def test_limit_and_invert(rpm, invert, expected):
    assert limit_and_invert(rpm, max_rpm=80, invert=invert) == expected
