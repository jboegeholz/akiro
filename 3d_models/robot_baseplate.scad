// Robot baseplate (rebuild of "robot_baseplate v2.3mf")
// Rectangular plate with large rounded corners and an M3 hole in each corner
// for mounting 8 mm aluminium standoffs (female M3 thread). The screw goes in
// from below, its head sits in a counterbore on the underside.

$fn = 128;

// =========================
// Parameters
// =========================
plate_width  = 160;   // X
plate_length = 180;   // Y
plate_thickness = 10; // Z
corner_radius = 35;

// Corner holes for M3 screws into the standoffs
with_corner_holes = true;
corner_hole_diameter = 3.4;       // M3 clearance
corner_cb_diameter   = 6.5;       // counterbore for an ISO 4762 / DIN 912 head (5.5 mm)
corner_cb_depth      = 3.5;       // head height 3 mm + 0.5
corner_hole_edge_distance = 10;   // hole centre to rounded plate edge (standoff Ø8 -> 6 mm margin)

// =========================
// Derived values
// =========================
eps = 0.01;
// Hole sits on the corner's bisector, concentric with the corner rounding
corner_hole_offset = (corner_radius - corner_hole_edge_distance) / sqrt(2);
corner_hole_x = plate_width  / 2 - corner_radius + corner_hole_offset;
corner_hole_y = plate_length / 2 - corner_radius + corner_hole_offset;

// =========================
// Model
// =========================
module rounded_rect(w, l, r) {
    offset(r = r) square([w - 2 * r, l - 2 * r], center = true);
}

module corner_hole() {
    translate([0, 0, -eps])
        cylinder(d = corner_hole_diameter, h = plate_thickness + 2 * eps);
    translate([0, 0, -eps])
        cylinder(d = corner_cb_diameter, h = corner_cb_depth + eps);
}

difference() {
    linear_extrude(height = plate_thickness)
        rounded_rect(plate_width, plate_length, corner_radius);

    if (with_corner_holes)
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * corner_hole_x, sy * corner_hole_y, 0]) corner_hole();
}

echo(str("Corner holes at X=±", corner_hole_x, " Y=±", corner_hole_y));
