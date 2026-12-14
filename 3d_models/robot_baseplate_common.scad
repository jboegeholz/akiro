// Robot baseplate - shared parameters and modules (no geometry of its own).
// Used by robot_baseplate_level1.scad and robot_baseplate_level2.scad.
//
// Rectangular plate with rounded corners and M3 holes in each corner for
// 8 mm aluminium standoffs (female M3 thread). Two hole sets per corner; the
// standoffs alternate between the outer and inner set from level to level,
// so the counterbores swap sides:
//  - level 1: outer set head below, inner set head on top
//  - level 2: outer set head on top, inner set head below
//
// Coordinates: driving direction is +Y, rear edge is -Y, left is -X.

$fn = 128;

// =========================
// Parameters
// =========================
plate_width  = 160;   // X
plate_length = 180;   // Y
plate_thickness = 10; // Z
corner_radius = 20;

// Corner holes for M3 screws into the standoffs
corner_hole_diameter = 3.4;       // M3 clearance
corner_cb_diameter   = 6.5;       // counterbore for an ISO 4762 / DIN 912 head (5.5 mm)
corner_cb_depth      = 3.5;       // head height 3 mm + 0.5
corner_hole_edge_distance = 10;   // outer hole centre to rounded plate edge (standoff Ø8 -> 6 mm margin)
inner_hole_spacing = 15;          // inner hole centre to outer hole centre, along the long side (Y) towards the middle

// Motor mounting plates (dynamixel_mounting_plate.scad), left and right - level 1.
// The plate's 52.87 mm side runs along Y, its outer edge is flush with the
// long side of the baseplate. Screws M3x10 go in from below into captive nuts.
motor_plate_width  = 52.87;            // mounting plate size, along Y here
motor_plate_depth  = 34.5;             // along X here
motor_plate_center_from_rear = 65;     // rear edge of baseplate to mounting plate centre
motor_hole_x  = 13.5;                  // hole pattern in mounting plate coords (see dynamixel_mounting_plate.scad)
motor_hole_ys = [6.75, -7.25];
motor_hole_diameter = 3.4;             // M3 clearance
motor_cb_diameter   = 6.5;             // counterbore on the underside for the screw head
motor_cb_depth      = 4.5;             // so an M3x10 ends inside the nut without sticking out

// Battery tray (battery_holder.scad), centred in X, on the motor axis - level 1.
// M3x12 from the top through the tray tabs into captive nuts on the underside.
battery_center_y      = motor_plate_center_from_rear - plate_length / 2;   // on the motor axis
battery_hole_x        = 25.5;          // = mount_hole_x in battery_holder.scad
battery_hole_ys       = [-28, 28];     // = tab_ys in battery_holder.scad
battery_hole_diameter = 3.4;           // M3 clearance
// (nut pocket: same as the camera holder, see cam_nut_*)

// Ball caster under level 1: Pololu #952 (1/2" plastic ball), front centre.
// Caster height 13.5 mm (+1.6 / +3.2 mm with the included spacers). It sits in a
// pocket on the underside so the plate stays level: the plate underside is only
// wheel radius - axle height above the floor.
// 2 M2 screws from below into blind self-tapping holes in the pocket floor.
wheel_diameter        = 81;
servo_axle_above_plate = 22;           // axle above the top of level 1: mounting plate base 5 mm
                                       // + half the servo height 34/2 (Dynamixel XL430/XM430 form factor)
caster_height         = 13.5;          // floor to mounting face
caster_flange_length  = 20.3;          // X
caster_body_diameter  = 15.2;
caster_lobe_radius    = 2.8;
caster_pocket_clearance = 0.3;
caster_from_front     = 15;            // front edge of baseplate to caster centre
caster_hole_spacing   = 14.7;          // X
caster_hole_diameter  = 1.8;           // core hole for M2 self-tapping
caster_hole_depth     = 4.5;           // into the pocket floor -> M2x6

// RPLIDAR A1M8 on printed posts, centred on the plate - level 3.
// Dimensions from the Slamtec datasheet (Fig. 5-2), lidar frame: origin = rotation
// axis, +x towards the motor, z = 0 on the mounting face of the fixed platform.
// On the plate the motor points to the rear (-Y), the rotation axis is at (0, 0).
lidar_holes_local  = [[-28, 28], [-28, -28], [42, 20], [42, -20]];   // 4x M2.5 through holes
lidar_motor_x      = 45.5;             // motor axis
lidar_motor_diameter = 32;
lidar_below_mount  = 21;               // motor sticks out this far below the mounting face
lidar_parts_below_mount = 13.5;        // board and parts under the head
lidar_scan_above_mount  = 21;          // scan plane above the mounting face
lidar_top_above_mount   = 30;
lidar_head_diameter = 70;
lidar_base_x_range  = [-35.14, 61.6];  // outline of the fixed platform along x
lidar_base_width    = 70.36;
lidar_connector_x   = 26;              // connectors under the platform (motor axis - 19.5)

lidar_post_height   = 26;              // mounting face above the plate (motor bottom 5 mm, parts 12.5 mm above)
lidar_post_diameter = 7;
lidar_screw_hole_diameter = 2.2;       // core hole for M2.5, self-tapping
lidar_screw_hole_depth    = 10;        // -> M2.5x12 (platform ~2 mm)
lidar_cable_slot_size     = [16, 10];  // in the plate under the connectors, cable down to level 2

// Hood over the lidar (lidar_hood.scad): rounded rectangle around the platform,
// open window band at the scan plane, screwed sideways into blocks on the plate.
hood_gap          = 3;                 // lidar outline to hood inner wall
hood_wall         = 2;
hood_corner_radius = 10;
hood_screw_xs     = [-15, 35];         // lidar frame x of the side screws (2 per side)
hood_screw_z      = 5;                 // screw axis above the plate
hood_block_size   = [12, 8, 10];       // x, inwards from the wall, height
hood_block_clearance = 0.3;            // hood wall slides over the blocks
hood_screw_core_diameter = 3.4;        // M3 clearance in the block (nut trap)
hood_nut_width_af  = 5.5;
hood_nut_thickness = 2.4;
hood_nut_clearance = 0.3;

// Raspberry Pi 5 on printed domes, rear left - level 2.
// Long side along Y, SD card towards the rear, ports (USB/Ethernet) towards the front.
pi_board_size     = [56, 85];          // X, Y (board rotated: long side along Y)
pi_hole_pattern   = [49, 58];          // hole spacing X, Y
pi_hole_inset     = 3.5;               // hole centre to board edge (side and SD card end)
pi_from_rear      = 20;                // rear edge of baseplate to rear edge of the board (SD card end)
pi_from_left      = 19;                // left edge of baseplate to left edge of the board
                                       // (keeps 2 mm to the Ø8 standoff at the inner corner hole)
pi_dome_diameter  = 6;
pi_dome_height    = 6;                 // space under the board
pi_screw_hole_diameter = 2.8;          // M2.5 clearance, through dome and plate
pi_nut_width_af   = 5.0;               // M2.5 hex nut (ISO 4032) width across flats
pi_nut_clearance  = 0.3;               // added to the width across flats for FDM
pi_nut_pocket_depth = 4;               // pocket on the underside; nut 2 mm thick sits 2 mm deep,
                                       // so an M2.5x16 from the top grips fully and doesn't stick out

// Cable slot in the middle of the plate (X = 0), next to the Pi's USB-C power
// port, to pull the power cables down to level 1. Pi 5: USB-C sits on the long
// edge opposite the GPIO header, 11.2 mm from the SD card end -> here on the
// right long edge of the board, facing the middle of the plate.
pi_usbc_from_sd_end = 11.2;
pi_cable_slot_size  = [15, 30];        // X, Y - wide enough for a USB-A plug (~16 x 8) at an angle
pi_cable_slot_radius = 3;
pi_cable_slot_behind_usbc = 3;         // slot starts this far behind the USB-C port (clears the rear right dome)

// Pi AI Camera holder (pi_ai_camera_holder.scad), front centre - level 2.
// M3x12 from the top through the holder base into captive nuts on the underside.
cam_holder_front_from_edge = 0;        // front edge of baseplate to front face of the holder upright
                                       // 0 = flush; the camera (bosses + board ~15 mm) sticks out in front
cam_holder_hole_spacing = 20;          // = base_hole_spacing in pi_ai_camera_holder.scad
cam_holder_hole_y       = -13;         // = base_hole_y in pi_ai_camera_holder.scad
cam_holder_hole_diameter = 3.4;        // M3 clearance
cam_nut_width_af   = 5.5;              // M3 hex nut (ISO 4032)
cam_nut_clearance  = 0.3;
cam_nut_pocket_depth = 4.4;            // nut 2.4 mm sits 2 mm deep -> M3x12 grips fully, doesn't stick out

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

// Pi board origin = rear left corner; SD card end at the rear, USB/Ethernet at the front.
// The holes sit at the SD card end.
pi_origin = [-plate_width / 2 + pi_from_left, -plate_length / 2 + pi_from_rear];
pi_holes = [for (i = [0, 1], j = [0, 1])
                pi_origin + [pi_hole_inset + i * pi_hole_pattern[0],
                             pi_hole_inset + j * pi_hole_pattern[1]]];

// Slot centre: left of the board, centred on the USB-C port
pi_usbc_y = pi_origin[1] + pi_usbc_from_sd_end;
pi_cable_slot_center = [0, pi_usbc_y - pi_cable_slot_behind_usbc + pi_cable_slot_size[1] / 2];

battery_holes = [for (sx = [-1, 1], y = battery_hole_ys) [sx * battery_hole_x, battery_center_y + y]];

caster_center = [0, plate_length / 2 - caster_from_front];
ground_clearance = wheel_diameter / 2 - (plate_thickness + servo_axle_above_plate);
caster_pocket_depth = caster_height - ground_clearance;
assert(caster_pocket_depth >= 0, "caster too short: use a spacer under the caster instead of a pocket");
assert(caster_pocket_depth <= plate_thickness - 3, "caster pocket too deep for the plate");
caster_holes = [for (sx = [-1, 1]) caster_center + [sx * caster_hole_spacing / 2, 0]];

// Lidar frame -> plate: rotate so +x (motor) points to -Y
function lidar_to_plate(p) = [p[1], -p[0]];
lidar_holes = [for (h = lidar_holes_local) lidar_to_plate(h)];
// Hood inner outline in the lidar frame (rounded rectangle)
hood_inner_x = [lidar_base_x_range[0] - hood_gap, lidar_base_x_range[1] + hood_gap];
hood_inner_y = lidar_base_width / 2 + hood_gap;
hood_outer_y = hood_inner_y + hood_wall;
hood_inner_height = lidar_post_height + lidar_top_above_mount + hood_gap;
lidar_scan_z = lidar_post_height + lidar_scan_above_mount;   // above the plate top

cam_holder_front_y = plate_length / 2 - cam_holder_front_from_edge;
cam_holder_holes = [for (sx = [-1, 1])
                        [sx * cam_holder_hole_spacing / 2, cam_holder_front_y + cam_holder_hole_y]];

// =========================
// Modules
// =========================
module rounded_rect(w, l, r) {
    offset(r = r) square([w - 2 * r, l - 2 * r], center = true);
}

module plate_body() {
    linear_extrude(height = plate_thickness)
        rounded_rect(plate_width, plate_length, corner_radius);
}

// counterbore_top = false: head on the underside, true: head on the top side
module corner_hole(counterbore_top = false) {
    translate([0, 0, -eps])
        cylinder(d = corner_hole_diameter, h = plate_thickness + 2 * eps);
    translate([0, 0, counterbore_top ? plate_thickness - corner_cb_depth : -eps])
        cylinder(d = corner_cb_diameter, h = corner_cb_depth + eps);
}

// All 8 corner holes; outer_head_on_top selects the counterbore sides
module corner_holes(outer_head_on_top = false) {
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * outer_hole[0], sy * outer_hole[1], 0]) corner_hole(counterbore_top = outer_head_on_top);
        translate([sx * inner_hole[0], sy * inner_hole[1], 0]) corner_hole(counterbore_top = !outer_head_on_top);
    }
}

module motor_holes() {
    for (mx = [0, 1]) mirror([mx, 0, 0])
        for (h = motor_holes) translate([h[0], h[1], 0]) {
            translate([0, 0, -eps])
                cylinder(d = motor_hole_diameter, h = plate_thickness + 2 * eps);
            translate([0, 0, -eps])
                cylinder(d = motor_cb_diameter, h = motor_cb_depth + eps);
        }
}

module pi_domes() {
    for (h = pi_holes) translate([h[0], h[1], plate_thickness - eps])
        cylinder(d = pi_dome_diameter, h = pi_dome_height + eps, $fn = 48);
}

module pi_screw_holes() {
    for (h = pi_holes)
        translate([h[0], h[1], -eps])
            cylinder(d = pi_screw_hole_diameter, h = plate_thickness + pi_dome_height + 2 * eps, $fn = 24);
    // hex nut pockets on the underside
    for (h = pi_holes)
        translate([h[0], h[1], -eps])
            cylinder(d = (pi_nut_width_af + pi_nut_clearance) / cos(30), h = pi_nut_pocket_depth + eps, $fn = 6);
}

module cam_holder_holes() {
    for (h = cam_holder_holes) translate([h[0], h[1], 0]) {
        translate([0, 0, -eps])
            cylinder(d = cam_holder_hole_diameter, h = plate_thickness + 2 * eps, $fn = 24);
        translate([0, 0, -eps])
            cylinder(d = (cam_nut_width_af + cam_nut_clearance) / cos(30), h = cam_nut_pocket_depth + eps, $fn = 6);
    }
}

module pi_cable_slot() {
    translate([pi_cable_slot_center[0], pi_cable_slot_center[1], -eps])
        linear_extrude(height = plate_thickness + 2 * eps)
            offset(r = pi_cable_slot_radius)
                square(pi_cable_slot_size - 2 * [pi_cable_slot_radius, pi_cable_slot_radius], center = true);
}

// M3 through hole with a hex nut pocket on the underside (camera holder, battery tray)
module m3_nut_hole(d = 3.4) {
    translate([0, 0, -eps])
        cylinder(d = d, h = plate_thickness + 2 * eps, $fn = 24);
    translate([0, 0, -eps])
        cylinder(d = (cam_nut_width_af + cam_nut_clearance) / cos(30), h = cam_nut_pocket_depth + eps, $fn = 6);
}

module battery_holes() {
    for (h = battery_holes) translate([h[0], h[1], 0]) m3_nut_hole(battery_hole_diameter);
}

module caster_holes() {
    // pocket for the caster flange/body
    translate([caster_center[0], caster_center[1], -eps])
        linear_extrude(height = caster_pocket_depth + eps)
            offset(delta = caster_pocket_clearance) hull() {
                circle(d = caster_body_diameter, $fn = 64);
                for (sx = [-1, 1])
                    translate([sx * (caster_flange_length / 2 - caster_lobe_radius), 0])
                        circle(r = caster_lobe_radius, $fn = 32);
            }
    for (h = caster_holes) translate([h[0], h[1], caster_pocket_depth - eps])
        cylinder(d = caster_hole_diameter, h = caster_hole_depth + eps, $fn = 24);
}

// ---- Level 3: lidar ----
module lidar_posts() {
    for (h = lidar_holes) translate([h[0], h[1], plate_thickness - eps])
        cylinder(d = lidar_post_diameter, h = lidar_post_height + eps, $fn = 32);
}

module lidar_post_holes() {
    for (h = lidar_holes)
        translate([h[0], h[1], plate_thickness + lidar_post_height - lidar_screw_hole_depth])
            cylinder(d = lidar_screw_hole_diameter, h = lidar_screw_hole_depth + eps, $fn = 24);
}

module lidar_cable_slot() {
    c = lidar_to_plate([lidar_connector_x, 0]);
    translate([c[0], c[1], -eps])
        linear_extrude(height = plate_thickness + 2 * eps)
            offset(r = 2) square([lidar_cable_slot_size[1] - 4, lidar_cable_slot_size[0] - 4], center = true);
}

// Blocks for the side screws of the hood; the hood wall slides over them.
// Each block has a horizontal M3 hole and a nut trap open to the top.
module hood_blocks() {
    for (x = hood_screw_xs, sy = [-1, 1]) {
        p = lidar_to_plate([x, sy * (hood_inner_y - hood_block_clearance - hood_block_size[1] / 2)]);
        translate([p[0], p[1], plate_thickness - eps]) difference() {
            translate([-hood_block_size[1] / 2, -hood_block_size[0] / 2, 0])
                cube([hood_block_size[1], hood_block_size[0], hood_block_size[2] + eps]);
            // screw along plate X (= lidar y)
            translate([0, 0, hood_screw_z]) rotate([0, 90, 0])
                cylinder(d = hood_screw_core_diameter, h = hood_block_size[1] + 2, center = true, $fn = 24);
            // nut trap from the top
            translate([0, 0, hood_screw_z]) rotate([0, 90, 0]) rotate([0, 0, 30])
                linear_extrude(height = hood_nut_thickness + hood_nut_clearance, center = true)
                    circle(d = (hood_nut_width_af + hood_nut_clearance) / cos(30), $fn = 6);
            translate([-(hood_nut_thickness + hood_nut_clearance) / 2, -(hood_nut_width_af + hood_nut_clearance) / 2, hood_screw_z])
                cube([hood_nut_thickness + hood_nut_clearance, hood_nut_width_af + hood_nut_clearance, hood_block_size[2]]);
        }
    }
}
