// Holder for the Raspberry Pi AI Camera (IMX500)
// L-bracket: base screwed onto a baseplate with 2 M3 screws, upright with
// 4 bosses for the camera board. Camera looks towards +Y (driving direction).
//
// Board outline and hole pattern of the AI Camera are identical to Camera
// Module 2/3: 25 x 24 mm, 4 holes Ø2.2 at 21 x 12.5 mm, 2 mm from the side
// and top edge. The flat cable leaves at the bottom edge of the board.

$fn = 48;

// =========================
// Parameters
// =========================
// Camera board
cam_board_width  = 25;
cam_board_height = 24;
cam_hole_spacing_x = 21;
cam_hole_spacing_z = 12.5;
cam_hole_inset   = 2;          // hole centre to side and top edge
cam_screw_hole_diameter = 1.8; // core hole for M2 screws, self-tapping
cam_boss_diameter = 4.5;
cam_boss_height   = 4;         // gap between board back side and upright (components, connector)

// Bracket
holder_width     = 46;         // X
base_depth       = 22;         // Y
base_thickness   = 4;
upright_thickness = 3;
cam_board_bottom = 12;         // board bottom edge above the base bottom (room for the cable bend)
upright_height   = cam_board_bottom + cam_board_height + 2;
tilt = 0;                      // degrees, > 0 = camera looks down

gusset_thickness = 3;

// Slot in the upright below the camera: flat cable (16 mm wide) to the rear
cable_slot_width  = 20;            // X
cable_slot_bottom = base_thickness; // flush with the top of the base
cable_slot_top    = 14;            // slightly above the board bottom edge, so the cable clears the base screw heads
cable_slot_radius = 2;

// Base mounting holes (M3, screw from the top)
base_hole_diameter = 3.4;      // M3 clearance
base_hole_spacing  = 20;       // X, must match cam_holder_hole_spacing in robot_baseplate_common.scad
base_hole_y        = -13;      // from the front edge of the base

// =========================
// Derived values
// =========================
eps = 0.01;
cam_top_z = cam_board_bottom + cam_board_height;
cam_holes = [for (sx = [-1, 1], z = [cam_top_z - cam_hole_inset,
                                     cam_top_z - cam_hole_inset - cam_hole_spacing_z])
                 [sx * cam_hole_spacing_x / 2, z]];

// =========================
// Model
// =========================
// Everything in the upright's frame (front face at y = 0) gets tilted
// around the front bottom edge of the base.
module tilted() {
    rotate([-tilt, 0, 0]) children();
}

module upright() {
    tilted() {
        translate([-holder_width / 2, -upright_thickness, 0])
            cube([holder_width, upright_thickness, upright_height]);
        for (h = cam_holes) translate([h[0], -eps, h[1]]) rotate([-90, 0, 0])
            cylinder(d = cam_boss_diameter, h = cam_boss_height + eps);
    }
}

module gussets() {
    for (sx = [-1, 1]) {
        x0 = sx > 0 ? holder_width / 2 - gusset_thickness : -holder_width / 2;
        hull() {
            translate([x0, -base_depth, 0]) cube([gusset_thickness, eps, base_thickness]);
            tilted() translate([x0, -upright_thickness, 0])
                cube([gusset_thickness, upright_thickness, upright_height * 0.75]);
        }
    }
}

module cable_slot() {
    r = cable_slot_radius;
    hull() for (x = [-1, 1] * (cable_slot_width / 2 - r), z = [cable_slot_bottom + r, cable_slot_top - r])
        translate([x, -upright_thickness - eps, z]) rotate([-90, 0, 0])
            cylinder(r = r, h = upright_thickness + 2 * eps);
}

difference() {
    union() {
        translate([-holder_width / 2, -base_depth, 0])
            cube([holder_width, base_depth, base_thickness]);
        upright();
        gussets();
    }

    // camera screw holes through bosses and upright
    tilted() for (h = cam_holes)
        translate([h[0], -upright_thickness - eps, h[1]]) rotate([-90, 0, 0])
            cylinder(d = cam_screw_hole_diameter, h = upright_thickness + cam_boss_height + 2 * eps);

    // flat cable slot
    tilted() cable_slot();

    // base mounting holes
    for (sx = [-1, 1])
        translate([sx * base_hole_spacing / 2, base_hole_y, -eps])
            cylinder(d = base_hole_diameter, h = base_thickness + 2 * eps);

    // keep the part above the print bed when tilted
    translate([-holder_width, -base_depth * 2, -50]) cube([holder_width * 2, base_depth * 4, 50]);
}

echo(str("Lens centre approx. ", cam_top_z - 9.5, " mm above the base bottom (untilted)"));
