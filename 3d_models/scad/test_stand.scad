// Test stand: X-shaped stand that lifts the robot at the four corners of
// level 1, so that wheels and caster spin freely during tests.
// The robot just sits on it: four posts carry the plate corners, a lip around
// each corner keeps it from sliding off. Fits both ways round.
// Prints flat on the bed without supports.
// Plate dimensions: see robot_baseplate_common.scad

include <robot_baseplate_common.scad>

// =========================
// Parameters
// =========================
wheel_clearance = 15;      // free space between wheel and table

arm_width     = 16;
arm_thickness = 8;
hub_diameter  = 40;        // reinforcement where the arms cross

post_diameter = 20;        // under the corner screw, touches the plate outline
lip_clearance = 0.6;       // gap between plate corner and lip
lip_thickness = 3;
lip_height    = 5;         // above the plate underside (plate is 8 mm thick)
lip_angle     = 60;        // arc around the corner; keeps clear of the rear wheels
lip_chamfer   = 1.5;       // lead-in at the top inner edge

screw_relief_diameter = 9; // the corner screw heads must not carry the robot
screw_relief_depth    = 1.5;

gusset_length = 25;        // from the post along the arm
gusset_width  = 6;
gusset_below_top = 3;      // stays clear of the plate underside

// =========================
// Derived values
// =========================
post_height   = ground_clearance + wheel_clearance;   // table to plate underside
corner_center = [plate_width / 2 - corner_radius, plate_length / 2 - corner_radius];
lip_inner_r   = corner_radius + lip_clearance;
lip_outer_r   = lip_inner_r + lip_thickness;
arm_dir       = outer_hole / norm(outer_hole);

// =========================
// Modules
// =========================

// Pie slice around the corner's bisector
module corner_sector(r) {
    intersection() {
        circle(r = r);
        polygon([[0, 0],
                 2 * r * [cos(45 - lip_angle / 2), sin(45 - lip_angle / 2)],
                 2 * r * [cos(45 + lip_angle / 2), sin(45 + lip_angle / 2)]]);
    }
}

module arm() {
    linear_extrude(height = arm_thickness)
        hull() {
            circle(d = arm_width);
            translate(outer_hole) circle(d = arm_width);
        }
}

module gusset() {
    inner = outer_hole - (post_diameter / 2 + gusset_length) * arm_dir;
    hull() {
        translate(outer_hole) cylinder(d = gusset_width, h = post_height - gusset_below_top, $fn = 32);
        translate(inner) cylinder(d = gusset_width, h = arm_thickness, $fn = 32);
    }
}

module post() {
    difference() {
        union() {
            translate(outer_hole) cylinder(d = post_diameter, h = post_height);
            translate(corner_center) linear_extrude(height = post_height + lip_height) corner_sector(lip_outer_r);
        }
        // seat of the plate corner, with lead-in
        translate([corner_center[0], corner_center[1], post_height]) {
            cylinder(r = lip_inner_r, h = lip_height + eps);
            translate([0, 0, lip_height - lip_chamfer])
                cylinder(r1 = lip_inner_r, r2 = lip_inner_r + lip_chamfer + eps, h = lip_chamfer + eps);
        }
        // relief for the screw head
        translate([outer_hole[0], outer_hole[1], post_height - screw_relief_depth])
            cylinder(d = screw_relief_diameter, h = screw_relief_depth + eps);
    }
}

// =========================
// Model
// =========================
module test_stand() {
    cylinder(d = hub_diameter, h = arm_thickness);
    for (mx = [0, 1], my = [0, 1]) mirror([mx, 0, 0]) mirror([0, my, 0]) {
        arm();
        gusset();
        post();
    }
}

test_stand();

echo(str("Post height ", post_height, " mm, wheel clearance ", wheel_clearance, " mm"));
echo(str("Footprint ", 2 * (corner_center[0] + lip_outer_r * cos(45 - lip_angle / 2)), " x ",
         2 * (corner_center[1] + lip_outer_r * cos(45 - lip_angle / 2)), " mm"));
