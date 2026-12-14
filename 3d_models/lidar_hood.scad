// Hood over the RPLIDAR A1M8 on level 3 (robot_baseplate_level3.scad).
// Slipped over the lidar from the top and screwed sideways (4x M3) into the
// blocks on the plate.
//
// The laser needs a free band around the scan plane, so the hood is open
// there and only 4 thin pillars at the corners cross it (each blocks ~4° of
// the scan; filter those angles in ROS, e.g. laser_filters/AngularBounds).
//
// Two parts, so both print without supports:
//   part = "skirt" -> lower part with the side screws, print upright
//   part = "cap"   -> roof, upper ring and pillars, print roof down
// Glue the pillar ends into the sockets on the skirt corners.
//   part = "both"  -> preview, assembled
//
// Coordinates: lidar frame (origin = rotation axis, +x = motor, z = 0 on the
// plate top). On the robot +x points to the rear.

include <robot_baseplate_common.scad>

part = "both";   // "skirt" | "cap" | "both"

$fn = 64;

// =========================
// Parameters
// =========================
window_half_height = 6;      // free band = scan plane ± this (laser beam ~6 mm high)
pillar_size        = 3;      // square pillar cross-section
socket_depth       = 3;      // pillar end glued into the skirt
socket_clearance   = 0.2;
boss_diameter      = 8;      // corner boss on the skirt for the socket
screw_head_diameter = 6;     // shallow counterbore on the outside
screw_head_depth    = 0.8;

// =========================
// Derived values
// =========================
eps = 0.01;
window_bottom = lidar_scan_z - window_half_height;
window_top    = lidar_scan_z + window_half_height;
hood_height   = hood_inner_height + hood_wall;
r = hood_corner_radius;

corner_centers = [for (sx = [-1, 1], sy = [-1, 1])
                      [sx < 0 ? hood_inner_x[0] + r : hood_inner_x[1] - r, sy * (hood_inner_y - r)]];
corner_dirs = [for (sx = [-1, 1], sy = [-1, 1]) [sx, sy] / sqrt(2)];
pillar_pos  = [for (i = [0 : 3]) corner_centers[i] + corner_dirs[i] * (r + hood_wall / 2)];

// =========================
// Model
// =========================
module inner_outline() {
    translate([hood_inner_x[0], -hood_inner_y])
        offset(r = r) offset(delta = -r)
            square([hood_inner_x[1] - hood_inner_x[0], 2 * hood_inner_y]);
}

module outer_outline() {
    offset(r = hood_wall) inner_outline();
}

module shell(z0, z1) {
    translate([0, 0, z0]) linear_extrude(height = z1 - z0)
        difference() { outer_outline(); inner_outline(); }
}

module pillar_socket(extra = 0) {
    rotate([0, 0, 45])
        cube([pillar_size + extra, pillar_size + extra, 2 * socket_depth], center = true);
}

module skirt() {
    difference() {
        union() {
            shell(0, window_bottom);
            // corner bosses carrying the pillar sockets
            intersection() {
                linear_extrude(height = window_bottom) outer_outline();
                for (p = pillar_pos)
                    translate([p[0], p[1], window_bottom - socket_depth - 3])
                        cylinder(d = boss_diameter, h = socket_depth + 3);
            }
        }
        // sockets
        for (p = pillar_pos) translate([p[0], p[1], window_bottom]) pillar_socket(socket_clearance);
        // side screws
        for (x = hood_screw_xs, sy = [-1, 1])
            translate([x, sy * hood_outer_y, hood_screw_z]) rotate([90, 0, 0]) {
                cylinder(d = hood_screw_core_diameter, h = 3 * hood_wall, center = true, $fn = 24);
                cylinder(d = screw_head_diameter, h = 2 * screw_head_depth, center = true, $fn = 32);
            }
    }
}

module cap() {
    // upper ring and roof
    shell(window_top, hood_inner_height);
    translate([0, 0, hood_inner_height]) linear_extrude(height = hood_wall) outer_outline();
    // pillars through the window, ends go into the skirt sockets
    for (p = pillar_pos) translate([p[0], p[1], 0])
        rotate([0, 0, 45]) translate([-pillar_size / 2, -pillar_size / 2, window_bottom - socket_depth])
            cube([pillar_size, pillar_size, window_top - window_bottom + socket_depth + eps]);
}

if (part == "skirt") skirt();
else if (part == "cap") translate([0, 0, hood_height]) rotate([180, 0, 0]) cap();   // roof down for printing
else {
    color("orange") skirt();
    color("gold") cap();
}

echo(str("Hood: outer ", hood_inner_x[1] - hood_inner_x[0] + 2 * hood_wall, " x ", 2 * hood_outer_y,
         " x ", hood_height, " mm, window z ", window_bottom, "..", window_top));
