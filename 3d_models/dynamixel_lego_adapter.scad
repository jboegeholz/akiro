// Dynamixel -> LEGO Technic axle adapter (rebuild of "dynamixel_lego_adapter v4.stl")
// Disc screwed onto the servo horn, with a hub that takes a LEGO cross axle.

$fn = 128;

// =========================
// Parameters
// =========================
disc_diameter  = 21;
disc_thickness = 5;

horn_recess_diameter = 8;   // recess on the bottom for the horn hub
horn_recess_depth    = 2;

screw_circle_radius = 8;    // 4 screws on this radius, 90° apart
screw_hole_diameter = 2.1;  // M2 clearance
screw_head_diameter = 4;    // counterbore on the top side
screw_head_depth    = 1.5;

hub_diameter = 11;
hub_height   = 7;           // above the disc

axle_cross_size  = 5.0;     // LEGO axle 4.8 + clearance
axle_cross_width = 2.0;     // LEGO axle arm 1.8 + clearance
axle_depth       = 6;       // from the top of the hub

// =========================
// Model
// =========================
eps = 0.01;
total_height = disc_thickness + hub_height;

difference() {
    union() {
        cylinder(d = disc_diameter, h = disc_thickness);
        cylinder(d = hub_diameter, h = total_height);
    }

    // horn hub recess
    translate([0, 0, -eps])
        cylinder(d = horn_recess_diameter, h = horn_recess_depth + eps);

    // screw holes with counterbore from the top
    for (a = [0 : 90 : 270]) rotate([0, 0, a]) translate([screw_circle_radius, 0, 0]) {
        translate([0, 0, -eps]) cylinder(d = screw_hole_diameter, h = disc_thickness + 2 * eps);
        translate([0, 0, disc_thickness - screw_head_depth])
            cylinder(d = screw_head_diameter, h = screw_head_depth + eps);
    }

    // LEGO cross axle socket
    translate([0, 0, total_height - axle_depth + axle_depth / 2 + eps / 2]) {
        cube([axle_cross_size, axle_cross_width, axle_depth + eps], center = true);
        cube([axle_cross_width, axle_cross_size, axle_depth + eps], center = true);
    }
}
