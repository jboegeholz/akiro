// Shroud for the RPLIDAR A1M8 on level 3 (robot_baseplate_level3.scad).
// Covers feet, motor, belt and electronics; the rotating head sticks out
// through a round opening in the top, so the scan is not blocked at all.
// Slipped over the lidar from the top: the top rests on the fixed platform and
// is clamped by the lidar's 4 screws (M2.5, through shroud and platform into
// the metal feet - about 2 mm longer than without the shroud).
//
// Print upside down (top on the bed), no supports needed.
//
// Coordinates: lidar frame (origin = rotation axis, +x = motor, z = 0 on the
// plate top). On the robot +x points to the rear.

include <robot_baseplate_common.scad>

$fn = 96;

// =========================
// Parameters
// =========================
shroud_gap        = 1.5;     // lidar outline to inner wall
shroud_wall       = 2;
shroud_top        = 2;       // thickness of the top resting on the platform
head_clearance    = 1;       // radial gap around the rotating head (holes at r = 39.6 are close)
screw_hole_diameter = 2.8;   // M2.5 clearance
screw_head_diameter = 5;     // shallow counterbore in the top
screw_head_depth    = 0;     // no counterbore: too close to the head opening, pan heads sit on top
bottom_gap        = 0.5;     // shroud ends this far above the plate (plate not perfectly flat)

// =========================
// Derived values
// =========================
eps = 0.01;
platform_top = lidar_feet_height + lidar_platform_thickness;   // above the plate top
shroud_height = platform_top + shroud_top;
assert(shroud_height < lidar_feet_height + lidar_head_above_mount,
       "shroud top would touch the rotating head");

// =========================
// Model
// =========================
// Outline of the lidar's fixed platform and motor (drop shape)
module lidar_outline() {
    hull() {
        circle(d = lidar_base_width);
        translate([lidar_motor_x, 0]) circle(r = lidar_base_x_range[1] - lidar_motor_x);
        for (h = lidar_holes_local) translate(h) circle(r = lidar_hole_boss_radius);
    }
}

module inner_outline() { offset(r = shroud_gap) lidar_outline(); }
module outer_outline() { offset(r = shroud_gap + shroud_wall) lidar_outline(); }

difference() {
    translate([0, 0, bottom_gap])
        linear_extrude(height = shroud_height - bottom_gap) outer_outline();

    // hollow inside up to the platform top
    translate([0, 0, -eps])
        linear_extrude(height = platform_top + eps) inner_outline();

    // opening for the rotating head
    translate([0, 0, platform_top - eps])
        cylinder(d = lidar_head_diameter + 2 * head_clearance, h = shroud_top + 2 * eps);

    // screw holes over the mounting holes
    for (h = lidar_holes_local) translate([h[0], h[1], platform_top - eps]) {
        cylinder(d = screw_hole_diameter, h = shroud_top + 2 * eps, $fn = 24);
        translate([0, 0, shroud_top - screw_head_depth])
            cylinder(d = screw_head_diameter, h = screw_head_depth + 2 * eps, $fn = 32);
    }
}

echo(str("Shroud height ", shroud_height, " mm above the plate, top rests on the platform at ", platform_top,
         " mm; rotating head starts at ", lidar_feet_height + lidar_head_above_mount, " mm"));
