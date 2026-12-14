// Spacer (rebuild of "spacer v3")
// Round standoff with a blind M4 tapping hole at each end.

$fn = 96;

// =========================
// Parameters
// =========================
spacer_diameter = 12;
spacer_length   = 65;

hole_diameter = 3.5;        // core hole for M4 thread (self-tapping)
hole_depth    = 6;          // depth from each end incl. chamfer

// bottom end (print bed side): shallow 45° countersink
bottom_chamfer_diameter = 5.5;
bottom_chamfer_depth    = 2.414;
// top end: 45° chamfer
top_chamfer_diameter = 5.5;
top_chamfer_depth    = 1.0;

// =========================
// Model
// =========================
eps = 0.01;

difference() {
    cylinder(d = spacer_diameter, h = spacer_length);

    // bottom hole
    translate([0, 0, -eps]) {
        cylinder(d = hole_diameter, h = hole_depth + eps);
        cylinder(d1 = bottom_chamfer_diameter, d2 = hole_diameter, h = bottom_chamfer_depth + eps);
    }

    // top hole
    translate([0, 0, spacer_length - hole_depth]) {
        cylinder(d = hole_diameter, h = hole_depth + eps);
        translate([0, 0, hole_depth - top_chamfer_depth])
            cylinder(d1 = hole_diameter, d2 = top_chamfer_diameter, h = top_chamfer_depth + eps);
    }
}
