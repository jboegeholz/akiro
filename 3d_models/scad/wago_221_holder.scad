// Holder for WAGO 221-413 lever connectors (3-conductor), side by side.
// Own design, based only on the dimensions in the WAGO data sheet.
//
// Each connector is held by a spring arm in the rear wall (-Y). The arm lies
// along X, is fixed at one end and separated from the floor by a slit, so it
// bends outwards within the print layers (strong) and needs no support.
// Insert: put the wire side against the front stop (+Y), press the rear down
// until the arm snaps over it. Release: pull the free end of the arm outwards.
// Keep about 2 mm free behind the holder for the arm to move.
// The wires leave towards +Y over the front stop.
//
// Screwed down with one M3 countersunk screw per pocket (two if there is only
// one pocket) through the floor under the connector. M3x8 / M3x10 countersunk
// (ISO 10642) from the top into captive nuts on the underside of the baseplate,
// or M3x10 from below into captive nuts on the top side when hanging under level 2.
//
// Coordinates: wire direction is Y, the pockets are lined up along X.

$fn = 48;

// =========================
// Parameters
// =========================
clamp_count = 2;
clamp_size  = [18.8, 18.6, 8.4];   // WAGO 221-413 data sheet: width (X), depth (Y, wire direction), height
clearance   = 0.1;                 // per side, snug fit

floor_thickness   = 3;             // room for the countersunk head
wall_thickness    = 1.6;           // side walls and front stop
divider_thickness = 1.2;           // between two pockets
side_wall_height  = 6;             // above the floor; the levers stay free
front_stop_height = 1.2;           // above the floor; low, the wire openings start just above
corner_radius     = 1.5;

// Spring arm with latch nose
arm_thickness  = 1.6;              // thinner = softer
arm_gap        = 0.6;              // slit around the arm
arm_root       = 1.5;              // the arm stays joined to the floor over this length
nose_reach     = 1.5;              // overlap over the rear edge of the connector
nose_width     = 8;                // along X, at the free end of the arm
nose_play      = 0.2;              // above the connector
nose_chamfer   = 0.3;              // underside, against the wall
nose_tip       = 0.4;              // vertical face at the tip
nose_ramp      = 2.2;              // height of the lead-in slope

// Screws under the connector
screw_hole_diameter   = 3.4;       // M3 clearance
countersink_diameter  = 6.6;       // ISO 10642 M3 head Ø6 + play, 90°
screw_offset_single   = 5;         // ±X from the pocket centre when clamp_count == 1

// =========================
// Derived values
// =========================
eps = 0.01;
pocket = [clamp_size[0] + 2 * clearance, clamp_size[1] + 2 * clearance];
outer = [clamp_count * pocket[0] + (clamp_count - 1) * divider_thickness + 2 * wall_thickness,
         pocket[1] + wall_thickness + arm_thickness];
pocket_pitch = pocket[0] + divider_thickness;
function pocket_x(i) = (i - (clamp_count - 1) / 2) * pocket_pitch;
screw_xs = clamp_count == 1 ? [-screw_offset_single, screw_offset_single]
                            : [for (i = [0 : clamp_count - 1]) pocket_x(i)];
rear_y     = -pocket[1] / 2;       // inner face of the arms
nose_z     = floor_thickness + clamp_size[2] + nose_play;
arm_height = nose_z + nose_tip + nose_ramp;

// =========================
// Model
// =========================
module countersunk_hole() {
    cs_depth = (countersink_diameter - screw_hole_diameter) / 2;   // 90° cone
    translate([0, 0, -eps])
        cylinder(d = screw_hole_diameter, h = floor_thickness + 2 * eps);
    translate([0, 0, floor_thickness - cs_depth])
        cylinder(d1 = screw_hole_diameter, d2 = countersink_diameter, h = cs_depth + eps);
}

// The following modules work on one pocket centred at X = 0, arm fixed at -X.

// Slit under the rear edge of the connector and at the free end of the arm
module arm_slit() {
    x0 = -pocket[0] / 2 + arm_root;
    x1 = pocket[0] / 2;
    translate([x0, rear_y, -eps]) cube([x1 - x0, arm_gap, arm_height + 1]);
    translate([x1 - arm_gap, rear_y - arm_thickness - 1, -eps])
        cube([arm_gap, arm_thickness + 1 + arm_gap, arm_height + 1]);
}

module nose() {
    translate([pocket[0] / 2 - arm_gap - nose_width, rear_y, 0])
        rotate([90, 0, 90]) linear_extrude(height = nose_width)
            polygon([[-eps, nose_z - nose_chamfer], [0, nose_z - nose_chamfer],
                     [nose_chamfer, nose_z], [nose_reach, nose_z],
                     [nose_reach, nose_z + nose_tip], [0, arm_height], [-eps, arm_height]]);
}

// Place children at every pocket; arms are fixed at the outer side walls
module each_pocket() {
    for (i = [0 : clamp_count - 1])
        translate([pocket_x(i), 0, 0])
            mirror([clamp_count > 1 && i >= clamp_count / 2 ? 1 : 0, 0, 0]) children();
}

module front_stop() {
    y = pocket[1] / 2;
    translate([-outer[0] / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(height = outer[0])
        polygon([[y, 0], [y + wall_thickness, 0], [y + wall_thickness, floor_thickness],
                 [y + wall_thickness / 2, floor_thickness + front_stop_height],
                 [y, floor_thickness + front_stop_height]]);
}

module body() {
    // floor
    translate([-outer[0] / 2, rear_y - eps, 0]) cube([outer[0], pocket[1] + 2 * eps, floor_thickness]);
    // side walls
    for (sx = [-1, 1])
        translate([sx * (outer[0] - wall_thickness) / 2 - wall_thickness / 2, rear_y - eps, 0])
            cube([wall_thickness, pocket[1] + eps, floor_thickness + side_wall_height]);
    // dividers
    if (clamp_count > 1)
        for (i = [0 : clamp_count - 2])
            translate([pocket_x(i) + pocket[0] / 2, rear_y - eps, 0])
                cube([divider_thickness, pocket[1] + eps, floor_thickness + side_wall_height]);
    // rear wall, cut into arms by the slits
    translate([-outer[0] / 2, rear_y - arm_thickness, 0]) cube([outer[0], arm_thickness, arm_height]);
    front_stop();
}

difference() {
    union() {
        intersection() {
            body();
            linear_extrude(height = 50)
                translate([0, (wall_thickness - arm_thickness) / 2])
                    offset(r = corner_radius)
                        square(outer - 2 * [corner_radius, corner_radius], center = true);
        }
    }
    each_pocket() arm_slit();
    // posts between the arms: no higher than the dividers
    if (clamp_count > 1)
        for (i = [0 : clamp_count - 2])
            if (2 * i + 2 == clamp_count)
                translate([pocket_x(i) + pocket[0] / 2 - arm_gap, rear_y - arm_thickness - 1,
                           floor_thickness + side_wall_height])
                    cube([divider_thickness + 2 * arm_gap, arm_thickness + 1 + eps, arm_height]);
    for (x = screw_xs) translate([x, 0, 0]) countersunk_hole();
}
each_pocket() nose();

echo(str("Outer size ", outer[0], " x ", outer[1], " x ", arm_height, " mm"));
echo(str("Screw holes at X=", screw_xs, " Y=0 (relative to the pocket centre)"));
