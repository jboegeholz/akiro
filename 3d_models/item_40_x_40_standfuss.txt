// Stand foot for 40x40 ITEM profile (2 slots per side)
// Designed as a simple, robust socket base for vertical standing.
// Export in OpenSCAD: F6 -> File -> Export -> Export as STL

$fn = 64;

// =========================
// Parameters
// =========================
profile_nominal = 40.0;      // nominal profile size
clearance = 0.15;            // side clearance for FDM printing
socket_depth = 27;           // insertion depth of the profile into the foot
base_thickness = 5;         // material below the socket
wall_thickness = 8;          // wall thickness around the socket
foot_width = 84;             // overall width / depth of the foot
foot_height = base_thickness + socket_depth;
side_chamfer = 6;            // chamfer / rounded edge on the vertical outer sides

// Screw hole positions
hole_edge_offset = 14;

// Top through holes for wood pan head / round head screws
with_top_mounting_holes = true;
top_hole_diameter = 5.5;     // clearance for 5 mm screw
top_cb_diameter = 10.5;      // counterbore diameter for screw head
top_cb_depth = 4.0;          // counterbore depth

// Optional side clamping screws
with_clamp_screws = false;
clamp_hole_diameter = 4.8;   // for M5 clearance / pilot hole
clamp_hole_z = base_thickness + socket_depth * 0.55;

// =========================
// Derived values
// =========================
profile_socket = profile_nominal + 2 * clearance;

// =========================
// Model
// =========================
module chamfered_block(x, y, z, chamfer) {
    hull() {
        // bottom
        translate([chamfer, chamfer, 0]) cylinder(h = 0.01, r = chamfer);
        translate([x - chamfer, chamfer, 0]) cylinder(h = 0.01, r = chamfer);
        translate([chamfer, y - chamfer, 0]) cylinder(h = 0.01, r = chamfer);
        translate([x - chamfer, y - chamfer, 0]) cylinder(h = 0.01, r = chamfer);

        // top
        translate([chamfer, chamfer, z - 0.01]) cylinder(h = 0.01, r = chamfer);
        translate([x - chamfer, chamfer, z - 0.01]) cylinder(h = 0.01, r = chamfer);
        translate([chamfer, y - chamfer, z - 0.01]) cylinder(h = 0.01, r = chamfer);
        translate([x - chamfer, y - chamfer, z - 0.01]) cylinder(h = 0.01, r = chamfer);
    }
}

module stand_foot() {
    difference() {
        // Main body with chamfered / rounded outer sides
        chamfered_block(foot_width, foot_width, foot_height, side_chamfer);

        // Central socket for the profile
        translate([
            (foot_width - profile_socket) / 2,
            (foot_width - profile_socket) / 2,
            base_thickness
        ])
        cube([profile_socket, profile_socket, socket_depth + 0.2], center = false);

        // Top mounting holes in the 4 corners
        if (with_top_mounting_holes) {
            for (x = [hole_edge_offset, foot_width - hole_edge_offset])
            for (y = [hole_edge_offset, foot_width - hole_edge_offset]) {
                // Through hole from top to bottom
                translate([x, y, -0.1])
                cylinder(h = foot_height + 0.2, d = top_hole_diameter);

                // Counterbore for top-mounted pan head / round head screws
                translate([x, y, foot_height - top_cb_depth + 0.01])
                cylinder(h = top_cb_depth + 0.2, d = top_cb_diameter);
            }
        }

        // Optional side clamping screws
        if (with_clamp_screws) {
            // X direction
            translate([-0.1, foot_width / 2, clamp_hole_z])
            rotate([0, 90, 0])
            cylinder(h = foot_width + 0.2, d = clamp_hole_diameter);

            // Y direction
            translate([foot_width / 2, -0.1, clamp_hole_z])
            rotate([-90, 0, 0])
            cylinder(h = foot_width + 0.2, d = clamp_hole_diameter);
        }
    }
}

stand_foot();