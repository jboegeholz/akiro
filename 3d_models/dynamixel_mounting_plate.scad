// Dynamixel mounting plate (rebuild of "dynamixel_mounting_plate.3mf", v10)
// Base plate screwed to the chassis with 4 M3 screws from below into captive
// hex nuts (nut pockets on the top side, so screws can be fitted with the servo mounted),
// two side walls and four lugs with horizontal screw holes for the servo.

$fn = 64;

// =========================
// Parameters
// =========================
plate_width  = 52.87;   // X, outside of the side walls
plate_length = 34.5;    // Y
base_thickness = 5;

// Mounting holes in the base: screw from below, M3 hex nut (ISO 4032) in a pocket on top
base_hole_diameter = 3.2;          // M3 clearance
nut_width_af  = 5.5;               // M3 nut width across flats
nut_thickness = 2.4;
nut_clearance = 0.3;               // added to the width across flats for FDM
nut_pocket_depth = nut_thickness + 0.2;   // nut sits slightly below the surface
base_hole_x  = 13.5;               // +/- X
base_hole_ys = [6.75, -7.25];      // Y positions (as in the original)

// Side walls
wall_height    = 6;                // above the base
wall_thickness = 3;
inner_width    = 35;               // free space between the lugs (servo width)

// Lugs at the four corners
lug_thickness     = 3;             // in Y
lug_round_radius  = 3;             // rounding of the upper inner edge
lug_hole_diameter = 3;             // horizontal hole (along Y)
lug_cs_diameter   = 5.5;           // 45° countersink on the outside
lug_cs_depth      = 1.25;

// =========================
// Derived values
// =========================
eps = 0.01;
total_height = base_thickness + wall_height;
lug_inner_x  = inner_width / 2;
lug_hole_x   = lug_inner_x + lug_round_radius;   // concentric with the rounding
lug_hole_z   = total_height - lug_round_radius;

// =========================
// Model
// =========================

// Lug in the XZ plane, extruded along Y (y = 0 .. lug_thickness)
module lug_profile() {
    hull() {
        translate([lug_inner_x, base_thickness - eps]) square([plate_width / 2 - lug_inner_x, lug_hole_z - base_thickness + eps]);
        translate([lug_hole_x, lug_hole_z]) circle(r = lug_round_radius);
        translate([lug_hole_x, base_thickness - eps]) square([plate_width / 2 - lug_hole_x, total_height - base_thickness + eps]);
    }
}

module lug() {
    rotate([90, 0, 0]) mirror([0, 0, 1])
        linear_extrude(height = lug_thickness) lug_profile();
}

// Hole through the lug, countersink at the outer face (y = plate_length/2)
module lug_hole() {
    translate([lug_hole_x, plate_length / 2 + eps, lug_hole_z]) rotate([90, 0, 0]) {
        cylinder(d = lug_hole_diameter, h = lug_thickness + 2 * eps);
        cylinder(d1 = lug_cs_diameter, d2 = lug_hole_diameter, h = (lug_cs_diameter - lug_hole_diameter) / 2);
    }
}

difference() {
    union() {
        // base
        translate([-plate_width / 2, -plate_length / 2, 0])
            cube([plate_width, plate_length, base_thickness]);

        // side walls
        for (sx = [-1, 1]) mirror([sx < 0 ? 1 : 0, 0, 0])
            translate([plate_width / 2 - wall_thickness, -plate_length / 2, 0])
                cube([wall_thickness, plate_length, total_height]);

        // lugs
        for (sx = [0, 1], sy = [0, 1]) mirror([sx, 0, 0]) mirror([0, sy, 0])
            translate([0, plate_length / 2 - lug_thickness, 0]) lug();
    }

    // base mounting holes with hex nut pocket from the top
    for (x = [-base_hole_x, base_hole_x], y = base_hole_ys) translate([x, y, 0]) {
        translate([0, 0, -eps]) cylinder(d = base_hole_diameter, h = base_thickness + 2 * eps);
        translate([0, 0, base_thickness - nut_pocket_depth])
            cylinder(d = (nut_width_af + nut_clearance) / cos(30), h = nut_pocket_depth + eps, $fn = 6);
    }

    // lug holes
    for (sx = [0, 1], sy = [0, 1]) mirror([sx, 0, 0]) mirror([0, sy, 0]) lug_hole();
}
