// Drive wheel Ø81 mm: PLA rim + TPU tyre with a chunky off-road tread.
// The rim is screwed directly onto the Dynamixel horn (4x M2 on Ø16, as in
// dynamixel_lego_adapter.scad).
//
// Export the two parts separately:
//   part = "rim"   -> PLA
//   part = "tire"  -> TPU (95A), stretched over the rim flange
//   part = "spacer" -> PLA, washer between horn and rim
//   part = "both"  -> preview only
// Mounting: M2x10 through rim hub (3.5 mm under the head) and spacer (2.5 mm)
// into the horn's threads. Print the rim with the web on the bed.

include <robot_baseplate_common.scad>   // for required_wheel_diameter

part = "both";   // "rim" | "tire" | "spacer" | "both"

$fn = 128;

// =========================
// Parameters
// =========================
wheel_diameter = required_wheel_diameter;   // over the tread, follows from caster height and plate thickness
wheel_width    = 32;

// Tyre (TPU)
tire_wall      = 4;       // carcass thickness under the tread
tread_height   = 3.5;     // lug height
lug_count      = 18;      // per side
lug_length     = 13;      // axial length of one lug
lug_width      = 6;       // circumferential width
lug_angle      = 25;      // chevron angle

// Rim (PLA)
rim_seat_diameter = wheel_diameter - 2 * (tread_height + tire_wall);   // tyre bore
rim_flange_height = 1.5;  // flanges keep the tyre from walking off
rim_flange_width  = 1.5;
rim_wall          = 3;    // radial thickness of the rim ring
key_count         = 8;    // anti-slip keys between tyre and rim
key_size          = [1.2, 3];   // radial depth, circumferential width
key_clearance     = 0.2;

web_thickness  = 4;       // disc between rim and hub (on the servo side)
lightening_holes = 6;
lightening_hole_diameter = 14;

// Hub: Dynamixel horn interface
horn_recess_diameter = 8.3;     // horn hub
horn_recess_depth    = 2;
horn_screw_radius    = 8;       // 4 screws on Ø16
horn_screw_diameter  = 2.2;     // M2 clearance
horn_screw_head_diameter = 4.2; // counterbore on the outside
hub_diameter   = 24;
hub_thickness  = 6;
// Spacer washer between horn and rim (separate part, so the rim prints flat
// on its web without supports): gap between wheel and baseplate edge, the
// horn face is roughly flush with the plate edge.
spacer_thickness = 2.5;
spacer_diameter  = 20;
center_hole_diameter = 3.5;     // access to the horn centre screw

// =========================
// Derived values
// =========================
eps = 0.01;
tire_inner_d = rim_seat_diameter;
tire_body_d  = wheel_diameter - 2 * tread_height;
seat_width   = wheel_width - 2 * rim_flange_width;

// =========================
// Tyre
// =========================
module tire() {
    difference() {
        union() {
            // carcass
            translate([0, 0, rim_flange_width])
                cylinder(d = tire_body_d, h = seat_width);
            // tread lugs: two staggered rows, mirrored angle -> chevron
            intersection() {
                translate([0, 0, rim_flange_width]) cylinder(d = wheel_diameter, h = seat_width);
                for (side = [0, 1], i = [0 : lug_count - 1])
                    rotate([0, 0, (i + side / 2) * 360 / lug_count])
                        translate([tire_body_d / 2 - 1 + (tread_height + 1) / 2, 0,
                                   side == 0 ? rim_flange_width + lug_length / 2 + 0.5
                                             : wheel_width - rim_flange_width - lug_length / 2 - 0.5])
                            rotate([side == 0 ? lug_angle : -lug_angle, 0, 0])
                                cube([tread_height + 1, lug_width, lug_length], center = true);
            }
        }
        // bore
        translate([0, 0, -eps]) cylinder(d = tire_inner_d, h = wheel_width + 2 * eps);
    }
    // keys on the inside of the tyre
    for (i = [0 : key_count - 1]) rotate([0, 0, i * 360 / key_count])
        translate([tire_inner_d / 2 - key_size[0] / 2 + eps, 0, rim_flange_width + seat_width / 2])
            cube([key_size[0] + 2 * eps, key_size[1], seat_width], center = true);
}

// =========================
// Rim
// =========================
module rim() {
    difference() {
        union() {
            // ring with flanges
            cylinder(d = rim_seat_diameter + 2 * rim_flange_height, h = rim_flange_width);
            cylinder(d = rim_seat_diameter, h = wheel_width);
            translate([0, 0, wheel_width - rim_flange_width])
                cylinder(d = rim_seat_diameter + 2 * rim_flange_height, h = rim_flange_width);
        }
        // hollow ring
        translate([0, 0, -eps])
            cylinder(d = rim_seat_diameter - 2 * rim_wall, h = wheel_width + 2 * eps);
        // grooves for the tyre keys
        for (i = [0 : key_count - 1]) rotate([0, 0, i * 360 / key_count])
            translate([rim_seat_diameter / 2 - (key_size[0] + key_clearance) / 2 + eps, 0,
                       rim_flange_width + seat_width / 2])
                cube([key_size[0] + key_clearance + 2 * eps, key_size[1] + 2 * key_clearance,
                      seat_width + 2 * eps], center = true);
    }

    // web + hub on the servo side (z = 0)
    difference() {
        union() {
            cylinder(d = rim_seat_diameter - rim_wall, h = web_thickness);
            cylinder(d = hub_diameter, h = hub_thickness);
        }
        // lightening holes
        for (i = [0 : lightening_holes - 1]) rotate([0, 0, i * 360 / lightening_holes + 30])
            translate([(hub_diameter / 2 + (rim_seat_diameter - 2 * rim_wall) / 2) / 2, 0, -eps])
                cylinder(d = lightening_hole_diameter, h = web_thickness + 2 * eps);
        // horn recess (servo side)
        translate([0, 0, -eps]) cylinder(d = horn_recess_diameter, h = horn_recess_depth + eps);
        // centre hole
        translate([0, 0, -eps]) cylinder(d = center_hole_diameter, h = hub_thickness + 2 * eps);
        // horn screws, heads on the outside
        for (a = [45 : 90 : 315]) rotate([0, 0, a]) translate([horn_screw_radius, 0, 0]) {
            translate([0, 0, -eps])
                cylinder(d = horn_screw_diameter, h = hub_thickness + 2 * eps, $fn = 24);
            translate([0, 0, horn_recess_depth + 1.5])
                cylinder(d = horn_screw_head_diameter, h = hub_thickness, $fn = 24);
        }
    }
}

// =========================
// Spacer washer (PLA)
// =========================
module spacer() {
    difference() {
        cylinder(d = spacer_diameter, h = spacer_thickness);
        translate([0, 0, -eps]) cylinder(d = horn_recess_diameter, h = spacer_thickness + 2 * eps);
        for (a = [45 : 90 : 315]) rotate([0, 0, a]) translate([horn_screw_radius, 0, -eps])
            cylinder(d = horn_screw_diameter, h = spacer_thickness + 2 * eps, $fn = 24);
    }
}

// =========================
// Output
// =========================
if (part == "rim") rim();
else if (part == "tire") tire();
else if (part == "spacer") spacer();
else {
    color("orange") rim();
    color("dimgray") tire();
    color("white") translate([0, 0, -spacer_thickness - 0.5]) spacer();
}

echo(str("Rim seat Ø", rim_seat_diameter, ", tyre carcass Ø", tire_body_d, ", over tread Ø", wheel_diameter));
