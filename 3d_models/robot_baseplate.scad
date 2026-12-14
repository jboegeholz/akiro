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
corner_radius = 20;

// Corner holes for M3 screws into the standoffs
with_corner_holes = true;
corner_hole_diameter = 3.4;       // M3 clearance
corner_cb_diameter   = 6.5;       // counterbore for an ISO 4762 / DIN 912 head (5.5 mm)
corner_cb_depth      = 3.5;       // head height 3 mm + 0.5
corner_hole_edge_distance = 10;   // outer hole centre to rounded plate edge (standoff Ø8 -> 6 mm margin)
with_inner_holes  = true;
inner_hole_spacing = 15;          // inner hole centre to outer hole centre, along the long side (Y) towards the middle

// Motor mounting plates (dynamixel_mounting_plate.scad), left and right.
// Rear edge of the baseplate is -Y. The plate's 52.87 mm side runs along Y,
// its outer edge is flush with the long side of the baseplate.
// Screws M3x10 go in from below into captive nuts in the mounting plate.
with_motor_holes = true;
motor_plate_width  = 52.87;            // mounting plate size, along Y here
motor_plate_depth  = 34.5;             // along X here
motor_plate_center_from_rear = 65;     // rear edge of baseplate to mounting plate centre
motor_hole_x  = 13.5;                  // hole pattern in mounting plate coords (see dynamixel_mounting_plate.scad)
motor_hole_ys = [6.75, -7.25];
motor_hole_diameter = 3.4;             // M3 clearance
motor_cb_diameter   = 6.5;             // counterbore on the underside for the screw head
motor_cb_depth      = 4.5;             // so an M3x10 ends inside the nut without sticking out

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

// Centre of the right mounting plate; the left one is mirrored in X
motor_plate_center = [plate_width / 2 - motor_plate_depth / 2,
                      -plate_length / 2 + motor_plate_center_from_rear];
// Mounting plate rotated by 90°: its local (x, y) becomes (-y, x).
// The 6.75 mm row of the hole pattern points towards the middle of the robot.
motor_holes = [for (x = [-motor_hole_x, motor_hole_x], y = motor_hole_ys)
                   motor_plate_center + [-y, x]];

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

module motor_hole() {
    translate([0, 0, -eps])
        cylinder(d = motor_hole_diameter, h = plate_thickness + 2 * eps);
    translate([0, 0, -eps])
        cylinder(d = motor_cb_diameter, h = motor_cb_depth + eps);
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

    if (with_motor_holes)
        for (mx = [0, 1]) mirror([mx, 0, 0])
            for (h = motor_holes) translate([h[0], h[1], 0]) motor_hole();
}

echo(str("Outer holes (head below) at X=±", outer_hole[0], " Y=±", outer_hole[1]));
echo(str("Inner holes (head on top) at X=±", inner_hole[0], " Y=±", inner_hole[1]));
echo(str("Motor holes (right side, mirrored left): ", motor_holes));
