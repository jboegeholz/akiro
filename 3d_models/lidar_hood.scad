// Shroud for the RPLIDAR A1M8 on level 3 (robot_baseplate_level3.scad).
// Covers feet, motor, belt and electronics; the rotating head sticks out
// through a round opening in the top, so the scan is not blocked at all.
// Slipped over the lidar from the top. Stands on the plate and does not touch
// the lidar, so nothing can rub on the belt. Held by two side tabs like the
// battery tray: M3x10 from the top into captive nuts under the plate.
//
// Print upside down (top on the bed), no supports needed: the 45 degree gussets
// carry the tabs.
//
// Coordinates: lidar frame (origin = rotation axis, +x = motor, z = 0 on the
// plate top). On the robot +x points to the rear.

include <robot_baseplate_common.scad>

$fn = 96;

// =========================
// Parameters
// =========================
shroud_gap        = 3;       // lidar outline to inner wall (room for the belt)
shroud_wall       = 2;
shroud_top        = 2;       // thickness of the top
drive_wheel_above_platform = 5;   // measured: drive wheel sticks out this far above the platform
top_clearance     = 2;       // drive wheel to underside of the top
head_opening_diameter = 73.5;   // opening for the rotating head

// Mounting tabs left and right (position: hood_tab_x, hood_hole_y in robot_baseplate_common.scad)
tab_thickness = 4;
tab_length    = 14;          // along x
tab_edge      = 5.5;         // hole centre to outer tab edge
tab_radius    = 1.5;         // rounding of the outer tab corners
tab_hole_diameter = 3.4;     // M3 clearance
gusset_thickness  = 2;       // on both sides of each tab

// =========================
// Derived values
// =========================
platform_top = lidar_feet_height + lidar_platform_thickness;   // above the plate top
top_underside = platform_top + drive_wheel_above_platform + top_clearance;
shroud_height = top_underside + shroud_top;
tab_y0 = lidar_base_width / 2 + 1;       // tabs start inside the wall, the hollow trims them
tab_y1 = hood_hole_y + tab_edge;
assert(head_opening_diameter > lidar_head_diameter, "opening too small for the rotating head");
assert(shroud_height + 5 < lidar_scan_z, "shroud top too close to the scan plane");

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

// Tab on the +y side with two 45 degree gussets
module tab() {
    translate([hood_tab_x - tab_length / 2, 0, 0]) {
        linear_extrude(height = tab_thickness)
            offset(r = tab_radius) offset(delta = -tab_radius)
                translate([0, tab_y0]) square([tab_length, tab_y1 - tab_y0]);
        for (x = [0, tab_length - gusset_thickness]) hull() {
            translate([x, tab_y0, 0])
                cube([gusset_thickness, eps, tab_thickness + tab_y1 - tab_radius - tab_y0]);
            translate([x, tab_y1 - tab_radius - eps, 0])
                cube([gusset_thickness, eps, tab_thickness]);
        }
    }
}

difference() {
    union() {
        linear_extrude(height = shroud_height) outer_outline();
        for (my = [0, 1]) mirror([0, my, 0]) tab();
    }

    // hollow inside up to the underside of the top
    translate([0, 0, -eps])
        linear_extrude(height = top_underside + eps) inner_outline();

    // opening for the rotating head
    translate([0, 0, top_underside - eps])
        cylinder(d = head_opening_diameter, h = shroud_top + 2 * eps);

    // screw holes in the tabs
    for (sy = [-1, 1]) translate([hood_tab_x, sy * hood_hole_y, -eps])
        cylinder(d = tab_hole_diameter, h = tab_thickness + 2 * eps, $fn = 24);
}

echo(str("Shroud height ", shroud_height, " mm above the plate, underside of the top at ", top_underside,
         " mm, drive wheel up to ", platform_top + drive_wheel_above_platform, " mm, scan plane at ", lidar_scan_z, " mm"));
