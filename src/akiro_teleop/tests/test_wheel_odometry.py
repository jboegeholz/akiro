import math

import pytest

from akiro_teleop.wheel_odometry import WheelOdometry, to_signed_32

RADIUS = 0.0435
BASE = 0.197
TICKS = 4096


@pytest.fixture
def odom():
    return WheelOdometry(RADIUS, BASE, TICKS)


def test_first_reading_sets_zero(odom):
    odom.update(1234, -567)
    assert (odom.x, odom.y, odom.theta) == (0.0, 0.0, 0.0)
    assert (odom.left_angle, odom.right_angle) == (0.0, 0.0)


def test_one_wheel_turn_straight(odom):
    odom.update(100, 200)
    odom.update(100 + TICKS, 200 + TICKS)
    assert odom.x == pytest.approx(2 * math.pi * RADIUS)
    assert odom.y == pytest.approx(0.0)
    assert odom.theta == pytest.approx(0.0)
    assert odom.left_angle == pytest.approx(2 * math.pi)


def test_turn_in_place_is_counterclockwise(odom):
    ticks = round(math.pi / 2 * BASE / 2 / RADIUS / (2 * math.pi) * TICKS)
    odom.update(0, 0)
    odom.update(-ticks, ticks)
    assert odom.theta == pytest.approx(math.pi / 2, abs=2e-3)
    assert odom.x == pytest.approx(0.0)


def test_full_circle_returns_to_start(odom):
    odom.update(0, 0)
    turn_radius = 0.5
    left = 2 * math.pi * (turn_radius - BASE / 2) / RADIUS / odom.rad_per_tick
    right = 2 * math.pi * (turn_radius + BASE / 2) / RADIUS / odom.rad_per_tick
    for i in range(1, 201):
        odom.update(round(left * i / 200), round(right * i / 200))
        if i == 100:
            assert odom.y == pytest.approx(2 * turn_radius, abs=2e-3)
    assert odom.x == pytest.approx(0.0, abs=2e-3)
    assert odom.y == pytest.approx(0.0, abs=2e-3)


def test_encoder_overflow(odom):
    odom.update(2**31 - 10, 2**31 - 10)
    odom.update(-2**31 + 10, -2**31 + 10)
    assert odom.left_angle == pytest.approx(20 * odom.rad_per_tick)


def test_to_signed_32():
    assert to_signed_32(0xFFFFFFFF) == -1
    assert to_signed_32(0x7FFFFFFF) == 2**31 - 1
