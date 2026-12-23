// Holder for WAGO 221-413 lever connectors (3-conductor), side by side.
// The connectors sit in pockets with a snug fit; the wires leave towards
// +Y and -Y through low end walls. Screwed down with one M3 countersunk screw
// per pocket (two if there is only one pocket) through the floor under the
// connector: the screw heads sit flush in the floor and are hidden by the
// connector, so there are no side tabs. M3x8 / M3x10 countersunk (ISO 10642)
// from the top into captive nuts on the underside of the baseplate.
//
// Coordinates: wire direction is Y, the pockets are lined up along X.

$fn = 48;

// =========================
// Parameters
// =========================
clamp_count = 2;
clamp_size  = [18.7, 20.2, 8.1];   // WAGO 221-413: width (X, across the levers), length (Y, wire direction), height
clearance   = 0.2;                 // per side, snug fit - check against your connectors

floor_thickness  = 3;              // room for the countersunk head
wall_thickness   = 1.6;            // outer walls
divider_thickness = 1.2;           // between two pockets
side_wall_height = 6;              // above the floor, along the wire direction; the levers stay free
end_wall_height  = 2.5;            // above the floor, at the wire ends; low so the levers can open
corner_radius    = 1.5;

// Screws under the connector
screw_hole_diameter   = 3.4;       // M3 clearance
countersink_diameter  = 6.6;       // ISO 10642 M3 head Ø6 + play, 90°
screw_offset_single   = 5;         // ±Y from the pocket centre when clamp_count == 1

// =========================
// Derived values
// =========================
eps = 0.01;
pocket = [clamp_size[0] + 2 * clearance, clamp_size[1] + 2 * clearance];
outer = [clamp_count * pocket[0] + (clamp_count - 1) * divider_thickness + 2 * wall_thickness,
         pocket[1] + 2 * wall_thickness];
pocket_pitch = pocket[0] + divider_thickness;
function pocket_x(i) = (i - (clamp_count - 1) / 2) * pocket_pitch;
screw_ys = clamp_count == 1 ? [-screw_offset_single, screw_offset_single] : [0];

// =========================
// Model
// =========================
module rounded_rect(size, r) {
    offset(r = r) square(size - 2 * [r, r], center = true);
}

module countersunk_hole() {
    cs_depth = (countersink_diameter - screw_hole_diameter) / 2;   // 90° cone
    translate([0, 0, -eps])
        cylinder(d = screw_hole_diameter, h = floor_thickness + 2 * eps);
    translate([0, 0, floor_thickness - cs_depth])
        cylinder(d1 = screw_hole_diameter, d2 = countersink_diameter, h = cs_depth + eps);
}

difference() {
    linear_extrude(height = floor_thickness + side_wall_height)
        rounded_rect(outer, corner_radius);

    // pockets
    for (i = [0 : clamp_count - 1])
        translate([pocket_x(i) - pocket[0] / 2, -pocket[1] / 2, floor_thickness])
            cube([pocket[0], pocket[1], side_wall_height + eps]);

    // low end walls at the wire exits (front and rear, full length)
    for (sy = [-1, 1])
        translate([-outer[0] / 2 - eps,
                   sy > 0 ? pocket[1] / 2 - eps : -outer[1] / 2 - eps,
                   floor_thickness + end_wall_height])
            cube([outer[0] + 2 * eps, wall_thickness + 2 * eps, side_wall_height]);

    // screws under the connectors
    for (i = [0 : clamp_count - 1], y = screw_ys)
        translate([pocket_x(i), y, 0]) countersunk_hole();
}

echo(str("Outer size ", outer[0], " x ", outer[1], " x ", floor_thickness + side_wall_height, " mm"));
echo(str("Screw holes at X=", [for (i = [0 : clamp_count - 1]) pocket_x(i)], " Y=", screw_ys,
         " (relative to the holder centre)"));
