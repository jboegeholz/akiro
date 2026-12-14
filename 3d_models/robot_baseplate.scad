// Robot baseplate (rebuild of "robot_baseplate v2.3mf")
// Rectangular plate with large rounded corners and an M3 hole in each corner
// for mounting 8 mm aluminium standoffs (female M3 thread). Two hole sets so the
// plate can be used as a stack level:
//  - outer set: counterbore on the underside -> screw from below into a standoff on top
//  - inner set: counterbore on the top side  -> screw from above into a standoff below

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
corner_hole_edge_distance = 10;   // outer hole centre to rounded plate edge (standoff Ø8 -> 6 mm margin)
with_inner_holes  = true;
inner_hole_spacing = 15;          // inner hole centre to outer hole centre, along the long side (Y) towards the middle

// =========================
// Derived values
// =========================
eps = 0.01;
// Outer holes sit on the corner's bisector, concentric with the corner rounding
function corner_hole_pos(edge_distance) =
    let(o = (corner_radius - edge_distance) / sqrt(2))
    [plate_width / 2 - corner_radius + o, plate_length / 2 - corner_radius + o];

outer_hole = corner_hole_pos(corner_hole_edge_distance);
inner_hole = outer_hole - [0, inner_hole_spacing];   // shifted parallel to the long side

// =========================
// Model
// =========================
module rounded_rect(w, l, r) {
    offset(r = r) square([w - 2 * r, l - 2 * r], center = true);
}

// counterbore_top = false: head on the underside, true: head on the top side
module corner_hole(counterbore_top = false) {
    translate([0, 0, -eps])
        cylinder(d = corner_hole_diameter, h = plate_thickness + 2 * eps);
    translate([0, 0, counterbore_top ? plate_thickness - corner_cb_depth : -eps])
        cylinder(d = corner_cb_diameter, h = corner_cb_depth + eps);
}

difference() {
    linear_extrude(height = plate_thickness)
        rounded_rect(plate_width, plate_length, corner_radius);

    if (with_corner_holes)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * outer_hole[0], sy * outer_hole[1], 0]) corner_hole(counterbore_top = false);
            if (with_inner_holes)
                translate([sx * inner_hole[0], sy * inner_hole[1], 0]) corner_hole(counterbore_top = true);
        }
}

echo(str("Outer holes (head below) at X=±", outer_hole[0], " Y=±", outer_hole[1]));
echo(str("Inner holes (head on top) at X=±", inner_hole[0], " Y=±", inner_hole[1]));
