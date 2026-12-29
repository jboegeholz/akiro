// Holder for a Marquardt series 1800 rocker switch (snap-in, bezel 21 x 15 mm).
// L-bracket: base screwed onto a baseplate with 2 M3 screws, upright with the
// panel cutout. The switch snaps in from the front and faces +Y; the
// terminals point to the rear (-Y), open to the top and rear for the cables.
//
// Switch dimensions and cutout from the Marquardt data sheet (1801.2106).
// The cutout length depends on the panel thickness:
//   0.75-1.25 mm: 19.2 | 1.25-2 mm: 19.4 | 2-3 mm: 19.8   (height always 12.9)
//
// M3x10 from the top into captive nuts on the underside of the baseplate
// (m3_nut_hole() in robot_baseplate_common.scad), or from below into captive
// nuts on the top side when hanging under level 2 (m3_nut_hole_top()).
// Print lying on the front face (upright on the bed): no supports needed and
// the cutout gets accurate.

$fn = 48;

// =========================
// Parameters
// =========================
// Switch
switch_bezel  = [21, 15];      // X, Z
switch_body   = [18.6, 13];    // X, Z, behind the panel (without the spring clips)
switch_body_depth     = 11.7;  // behind the bezel
switch_terminal_depth = 15.2;  // behind the bezel, to the tip of the terminals

// Panel cutout
panel_thickness  = 2.5;        // = thickness of the upright, 2-3 mm for this cutout
cutout_size      = [19.8, 12.9];
cutout_clearance = [0, 0.2];   // total, added for FDM; X stays nominal so the clips hold
cutout_chamfer   = 0.3;        // front edge, against elephant foot; hidden by the bezel

// Bracket
holder_width    = 46;          // X
base_depth      = 22;          // Y
base_thickness  = 4;
switch_center_z = 13;          // above the base bottom
upright_height  = 24;
gusset_thickness = 3;
corner_radius   = 2;           // upper corners of the upright

// Base mounting holes, left and right of the switch so the screws stay accessible
base_hole_diameter = 3.4;      // M3 clearance
base_hole_spacing  = 32;       // X
base_hole_y        = -12;      // from the front face

show_switch = false;           // dummy switch for checking the fit, not for export

// =========================
// Derived values
// =========================
eps = 0.01;
cutout = cutout_size + cutout_clearance;

// =========================
// Model
// =========================
module upright() {
    r = corner_radius;
    rotate([90, 0, 0]) linear_extrude(height = panel_thickness) hull() {
        translate([-holder_width / 2, 0]) square([holder_width, eps]);
        for (sx = [-1, 1]) translate([sx * (holder_width / 2 - r), upright_height - r]) circle(r = r);
    }
}

module gussets() {
    for (sx = [-1, 1])
        translate([sx * (holder_width - gusset_thickness) / 2 - gusset_thickness / 2, 0, 0]) hull() {
            translate([0, -base_depth, 0]) cube([gusset_thickness, eps, base_thickness]);
            translate([0, -panel_thickness, 0])
                cube([gusset_thickness, eps, upright_height - corner_radius]);
        }
}

module switch_cutout() {
    c = cutout_chamfer;
    translate([0, 0, switch_center_z]) {
        translate([-cutout[0] / 2, -panel_thickness - eps, -cutout[1] / 2])
            cube([cutout[0], panel_thickness + 2 * eps, cutout[1]]);
        hull() {
            translate([-cutout[0] / 2, -c, -cutout[1] / 2]) cube([cutout[0], eps, cutout[1]]);
            translate([-cutout[0] / 2 - c, 0, -cutout[1] / 2 - c])
                cube([cutout[0] + 2 * c, eps, cutout[1] + 2 * c]);
        }
    }
}

module switch_dummy() {
    translate([0, 0, switch_center_z]) {
        translate([-switch_bezel[0] / 2, eps, -switch_bezel[1] / 2])
            cube([switch_bezel[0], 2, switch_bezel[1]]);
        translate([-switch_body[0] / 2, -switch_body_depth, -switch_body[1] / 2])
            cube([switch_body[0], switch_body_depth + 2 * eps, switch_body[1]]);
        for (x = [-7.5, 0]) translate([x - 0.4, -switch_terminal_depth, -2.4])
            cube([0.8, switch_terminal_depth, 4.8]);
    }
}

module holder() {
    difference() {
        union() {
            translate([-holder_width / 2, -base_depth, 0])
                cube([holder_width, base_depth, base_thickness]);
            upright();
            gussets();
        }
        switch_cutout();
        for (sx = [-1, 1])
            translate([sx * base_hole_spacing / 2, base_hole_y, -eps])
                cylinder(d = base_hole_diameter, h = base_thickness + 2 * eps);
    }
}

holder();
if (show_switch) color("dimgray") switch_dummy();

echo(str("Mounting holes at X=±", base_hole_spacing / 2, " Y=", base_hole_y, " (relative to the front face centre)"));
