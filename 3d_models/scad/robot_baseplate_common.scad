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
plate_thickness = 8;  // Z
corner_radius = 20;

// Corner holes for M3 screws into the standoffs
corner_hole_diameter = 3.4;       // M3 clearance
corner_cb_diameter   = 6.5;       // counterbore for an ISO 4762 / DIN 912 head (5.5 mm)
corner_cb_depth      = 3.5;       // head height 3 mm + 0.5 -> M3x10 into the standoffs
corner_hole_edge_distance = 10;   // outer hole centre to rounded plate edge (standoff Ø8 -> 6 mm margin)
inner_hole_spacing = 15;          // inner hole centre to outer hole centre, along the long side (Y) towards the middle

// Motor mounting plates (dynamixel_mounting_plate.scad), left and right - level 1.
// The plate's 52.87 mm side runs along Y, its outer edge is flush with the
// long side of the baseplate. Screws M3x8 go in from below into captive nuts.
motor_plate_width  = 52.87;            // mounting plate size, along Y here
motor_plate_depth  = 34.5;             // along X here
motor_plate_center_from_rear = 65;     // rear edge of baseplate to mounting plate centre
motor_hole_x  = 13.5;                  // hole pattern in mounting plate coords (see dynamixel_mounting_plate.scad)
motor_hole_ys = [6.75, -7.25];
motor_hole_diameter = 3.4;             // M3 clearance
motor_cb_diameter   = 6.5;             // counterbore on the underside for the screw head
motor_cb_depth      = 4.5;             // so an M3x8 ends inside the nut without sticking out

// Battery tray (battery_holder.scad), centred in X, on the motor axis - level 1.
// M3x10 from the top through the tray tabs into captive nuts on the underside.
battery_center_y      = motor_plate_center_from_rear - plate_length / 2;   // on the motor axis
battery_hole_x        = 25.5;          // = mount_hole_x in battery_holder.scad
battery_hole_ys       = [-28, 28];     // = tab_ys in battery_holder.scad
battery_hole_diameter = 3.4;           // M3 clearance
// (nut pocket: same as the camera holder, see cam_nut_*)

// Ball caster under level 1: Pololu #952 (1/2" plastic ball), front centre,
// screwed directly to the underside. Caster height 13.5 mm (+1.6 / +3.2 mm with
// the included spacers) sets the ground clearance; the wheel diameter follows
// from it (required_wheel_diameter, used by wheel.scad).
// 2x M2x10 from below through the caster flange into hex nuts in pockets on the top side.
servo_axle_above_plate = 22;           // axle above the top of level 1: mounting plate base 5 mm
                                       // + half the servo height 34/2 (Dynamixel XL430/XM430 form factor)
caster_height         = 13.5;          // floor to mounting face
caster_flange_length  = 20.3;          // X
caster_body_diameter  = 15.2;
caster_lobe_radius    = 2.8;
caster_from_front     = 15;            // front edge of baseplate to caster centre
caster_hole_spacing   = 14.7;          // X
caster_hole_diameter  = 2.4;           // M2 clearance
caster_nut_width_af   = 4.0;           // M2 hex nut (ISO 4032)
caster_nut_clearance  = 0.3;
caster_nut_pocket_depth = 2.5;         // from the top; the M2x10 ends inside the nut, nothing sticks out

// RPLIDAR A1M8 on its own metal feet, centred on the plate - level 3.
// Dimensions from the Slamtec datasheet (Fig. 5-2), lidar frame: origin = rotation
// axis, +x towards the motor, z = 0 on the mounting face of the fixed platform.
// On the plate the motor points to the rear (-Y), the rotation axis is at (0, 0).
lidar_holes_local  = [[-28, 28], [-28, -28], [42, 20], [42, -20]];   // 4x M2.5 through holes
lidar_motor_x      = 45.5;             // motor axis
lidar_motor_diameter = 32;
lidar_below_mount  = 21;               // motor sticks out this far below the mounting face
lidar_parts_below_mount = 13.5;        // board and parts under the head
lidar_scan_above_mount  = 21;          // scan plane above the mounting face
lidar_platform_thickness = 5.5;        // fixed platform: mounting face to its top
lidar_head_above_mount  = 10.5;        // rotating head starts here
lidar_top_above_mount   = 30;
lidar_head_diameter = 70;
lidar_base_x_range  = [-35.14, 61.6];  // outline of the fixed platform along x
lidar_base_width    = 70.36;
lidar_hole_boss_radius = 4;            // platform rim around the mounting holes
lidar_connector_x   = 26;              // connectors under the platform (motor axis - 19.5)

lidar_feet_height   = 25;              // mounting face above the plate = length of the metal feet
                                       // (must be > 21 mm, the motor hangs 21 mm below the mounting face)
lidar_screw_hole_diameter = 2.8;       // M2.5 clearance, screw from below into the feet
lidar_screw_cb_diameter   = 5;         // counterbore on the underside for the screw head
lidar_screw_cb_depth      = 2;
lidar_cable_slot_size     = [16, 10];  // in the plate under the connectors, cable down to level 2

// Lidar hood (lidar_hood.scad): two side tabs screwed to level 3, lidar frame.
// M3x10 from the top through the tabs into captive nuts on the underside.
hood_tab_x  = 10;                      // along the lidar axis, close to the middle of the hood
hood_hole_y = 45.5;                    // hole centre left/right of the lidar axis
// (nut pocket: same as the camera holder, see cam_nut_*)

// RPLIDAR USB adapter (STC-A0317-R03) under level 3, component side down, next to
// the lidar cable slot. Lidar connector to the rear, micro USB to the front.
// 4x M2x12 countersunk from below (board holes are countersunk) through board and
// standoff into hex nuts in pockets on the top side (same pocket as the caster).
// Dimensions measured from a photo with ruler (lidar-usb-pcb.jpg), about +-0.3 mm.
usb_board_size      = [20, 35];        // X, Y
usb_hole_pattern    = [14, 18.5];      // hole spacing X, Y
usb_hole_from_rear  = 11.2;            // lidar connector edge to the rear hole row
usb_board_center_x  = 20;
usb_board_rear_y    = -10;             // lidar connector edge; leaves room for the cable from the slot
usb_standoff_height = 3;
usb_standoff_diameter = 5.5;
usb_hole_diameter   = 2.6;             // M2 with extra play for the measuring tolerance

// Raspberry Pi 5 on printed domes, rear left - level 2.
// Long side along Y, SD card towards the rear, ports (USB/Ethernet) towards the front.
pi_board_size     = [56, 85];          // X, Y (board rotated: long side along Y)
pi_hole_pattern   = [49, 58];          // hole spacing X, Y
pi_hole_inset     = 3.5;               // hole centre to board edge (side and SD card end)
pi_from_rear      = 0;                 // rear edge of baseplate to rear edge of the board (SD card end)
                                       // 0 = flush, so the SD card sticks out behind the plate (about 2-3 mm)
                                       // and can be gripped; less leaves no wall behind the rear nut pockets
pi_from_left      = 19;                // left edge of baseplate to left edge of the board
                                       // (keeps 2 mm to the Ø8 standoff at the inner corner hole)
pi_dome_diameter  = 6;
pi_dome_height    = 6;                 // space under the board
pi_screw_hole_diameter = 2.8;          // M2.5 clearance, through dome and plate
pi_nut_width_af   = 5.0;               // M2.5 hex nut (ISO 4032) width across flats
pi_nut_clearance  = 0.3;               // added to the width across flats for FDM
pi_nut_pocket_depth = 4;               // pocket on the underside; nut 2 mm thick sits 2 mm deep,
                                       // so an M2.5x14 from the top grips fully and doesn't stick out

// Finger notch in the rear edge under the SD card, centred on the board,
// to grip the card from below as well.
pi_sd_notch_size   = [20, 12];         // X, Y (depth from the rear edge)
pi_sd_notch_radius = 5;                // inner corners

// Cable slot in the middle of the plate (X = 0), next to the Pi's USB-C power
// port, to pull the power cables down to level 1. Pi 5: USB-C sits on the long
// edge opposite the GPIO header, 11.2 mm from the SD card end -> here on the
// right long edge of the board, facing the middle of the plate.
pi_usbc_from_sd_end = 11.2;
pi_cable_slot_size  = [15, 30];        // X, Y - wide enough for a USB-A plug (~16 x 8) at an angle
pi_cable_slot_radius = 3;
pi_cable_slot_behind_usbc = 3;         // slot starts this far behind the USB-C port (clears the rear right dome)

// DC-DC converter HW-851 (4x USB-A out) on printed domes, between battery tray and caster - level 1.
// Long side along X: screw terminals to the right, USB to the left.
// Screws from the top into captive nuts on the underside: terminal end 2x M2x14, USB end 1x M2.5x14.
// Dimensions measured from a photo with ruler (dc-dc-converter.jpeg), about +-0.4 mm.
dcdc_board_size      = [48, 39];       // X, Y (USB sockets stick out another 7.6 mm on the left)
dcdc_board_right_x   = 40;             // terminal edge
dcdc_board_center_y  = 45;             // clear of the battery tray (front at 17.5) and the caster
dcdc_term_hole_from_edge = 2.3;        // terminal edge to the two holes next to it
dcdc_term_hole_spacing   = 34.3;       // Y
dcdc_usb_hole_distance   = 37.3;       // those holes to the single hole between the USB sockets, along X
dcdc_dome_height     = 6;              // space for the solder joints, like the Pi
dcdc_term_dome_diameter  = 5.5;
dcdc_term_hole_diameter  = 2.6;        // M2 with extra play for the measuring tolerance
dcdc_term_nut_pocket_depth = 4;        // M2 nut 1.6 mm, M2x14 ends inside the pocket
// (USB end: M2.5 hole, dome and nut pocket same as the Pi, see pi_*)

// Pi AI Camera holder (pi_ai_camera_holder.scad), front centre - level 2.
// M3x10 from the top through the holder base into captive nuts on the underside.
cam_holder_front_from_edge = 0;        // front edge of baseplate to front face of the holder upright
                                       // 0 = flush; the camera (bosses + board ~15 mm) sticks out in front
cam_holder_hole_spacing = 20;          // = base_hole_spacing in pi_ai_camera_holder.scad
cam_holder_hole_y       = -13;         // = base_hole_y in pi_ai_camera_holder.scad
cam_holder_hole_diameter = 3.4;        // M3 clearance
cam_nut_width_af   = 5.5;              // M3 hex nut (ISO 4032)
cam_nut_clearance  = 0.3;
cam_nut_pocket_depth = 4.4;            // nut 2.4 mm sits 2 mm deep -> M3x10 grips fully, doesn't stick out

// Switch holder (switch_holder.scad) under the rear edge, right - level 2.
// Hangs upside down, the switch faces the rear. M3x10 from below through the
// holder base into captive nuts on the top side.
switch_holder_center_x     = 36;       // between cable slot and corner standoff
switch_holder_from_rear    = 0;        // rear edge of baseplate to front face of the holder, 0 = flush
switch_holder_hole_spacing = 32;       // = base_hole_spacing in switch_holder.scad
switch_holder_hole_y       = -12;      // = base_hole_y in switch_holder.scad

// WAGO holder (wago_221_holder.scad) under the plate, rear left - level 2.
// Hangs upside down in front of the SD card notch, spring arms to the rear, wires
// to the front. M3x10 (socket head) from below into captive nuts on the top side
// (under the Pi: insert the nuts before mounting the Pi).
wago_holder_center    = [-33, -58];    // X, Y
wago_holder_hole_xs   = [-10.1, 10.1]; // = screw_xs in wago_221_holder.scad (clamp_count = 2)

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

pi_sd_notch_x = pi_origin[0] + pi_board_size[0] / 2;

// Slot centre: left of the board, centred on the USB-C port
pi_usbc_y = pi_origin[1] + pi_usbc_from_sd_end;
pi_cable_slot_center = [0, pi_usbc_y - pi_cable_slot_behind_usbc + pi_cable_slot_size[1] / 2];

dcdc_term_x = dcdc_board_right_x - dcdc_term_hole_from_edge;
dcdc_term_holes = [for (sy = [-1, 1]) [dcdc_term_x, dcdc_board_center_y + sy * dcdc_term_hole_spacing / 2]];
dcdc_usb_hole = [dcdc_term_x - dcdc_usb_hole_distance, dcdc_board_center_y];

battery_holes = [for (sx = [-1, 1], y = battery_hole_ys) [sx * battery_hole_x, battery_center_y + y]];

caster_center = [0, plate_length / 2 - caster_from_front];
ground_clearance = caster_height;
required_wheel_diameter = 2 * (ground_clearance + plate_thickness + servo_axle_above_plate);
caster_holes = [for (sx = [-1, 1]) caster_center + [sx * caster_hole_spacing / 2, 0]];

// Lidar frame -> plate: rotate so +x (motor) points to -Y
function lidar_to_plate(p) = [p[1], -p[0]];
lidar_holes = [for (h = lidar_holes_local) lidar_to_plate(h)];
hood_holes = [for (sy = [-1, 1]) lidar_to_plate([hood_tab_x, sy * hood_hole_y])];
usb_holes = [for (sx = [-1, 1], j = [0, 1])
                 [usb_board_center_x + sx * usb_hole_pattern[0] / 2,
                  usb_board_rear_y + usb_hole_from_rear + j * usb_hole_pattern[1]]];
lidar_scan_z = lidar_feet_height + lidar_scan_above_mount;   // above the plate top

cam_holder_front_y = plate_length / 2 - cam_holder_front_from_edge;
cam_holder_holes = [for (sx = [-1, 1])
                        [sx * cam_holder_hole_spacing / 2, cam_holder_front_y + cam_holder_hole_y]];

switch_holder_holes = [for (sx = [-1, 1])
                           [switch_holder_center_x + sx * switch_holder_hole_spacing / 2,
                            -plate_length / 2 + switch_holder_from_rear - switch_holder_hole_y]];
wago_holder_holes = [for (x = wago_holder_hole_xs) wago_holder_center + [x, 0]];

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

module dcdc_domes() {
    for (h = dcdc_term_holes) translate([h[0], h[1], plate_thickness - eps])
        cylinder(d = dcdc_term_dome_diameter, h = dcdc_dome_height + eps, $fn = 48);
    translate([dcdc_usb_hole[0], dcdc_usb_hole[1], plate_thickness - eps])
        cylinder(d = pi_dome_diameter, h = dcdc_dome_height + eps, $fn = 48);
}

module dcdc_holes() {
    h_total = plate_thickness + dcdc_dome_height + 2 * eps;
    for (h = dcdc_term_holes) translate([h[0], h[1], -eps]) {
        cylinder(d = dcdc_term_hole_diameter, h = h_total, $fn = 24);
        cylinder(d = (caster_nut_width_af + caster_nut_clearance) / cos(30), h = dcdc_term_nut_pocket_depth + eps, $fn = 6);
    }
    translate([dcdc_usb_hole[0], dcdc_usb_hole[1], -eps]) {
        cylinder(d = pi_screw_hole_diameter, h = h_total, $fn = 24);
        cylinder(d = (pi_nut_width_af + pi_nut_clearance) / cos(30), h = pi_nut_pocket_depth + eps, $fn = 6);
    }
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

// Open towards the rear: the rounded square extends beyond the plate edge
module pi_sd_notch() {
    r = pi_sd_notch_radius;
    translate([pi_sd_notch_x, -plate_length / 2 + pi_sd_notch_size[1], -eps])
        linear_extrude(height = plate_thickness + 2 * eps)
            offset(r = r)
                translate([-pi_sd_notch_size[0] / 2 + r, -2 * pi_sd_notch_size[1] + r])
                    square([pi_sd_notch_size[0] - 2 * r, 2 * pi_sd_notch_size[1] - 2 * r]);
}

// M3 through hole with a hex nut pocket on the underside (camera holder, battery tray)
module m3_nut_hole(d = 3.4) {
    translate([0, 0, -eps])
        cylinder(d = d, h = plate_thickness + 2 * eps, $fn = 24);
    translate([0, 0, -eps])
        cylinder(d = (cam_nut_width_af + cam_nut_clearance) / cos(30), h = cam_nut_pocket_depth + eps, $fn = 6);
}

// Same with the nut pocket on the top side, for parts hanging under the plate
module m3_nut_hole_top() {
    translate([0, 0, plate_thickness]) mirror([0, 0, 1]) m3_nut_hole();
}

module switch_holder_holes() {
    for (h = switch_holder_holes) translate([h[0], h[1], 0]) m3_nut_hole_top();
}

module wago_holder_holes() {
    for (h = wago_holder_holes) translate([h[0], h[1], 0]) m3_nut_hole_top();
}

module battery_holes() {
    for (h = battery_holes) translate([h[0], h[1], 0]) m3_nut_hole(battery_hole_diameter);
}

module caster_holes() {
    for (h = caster_holes) translate([h[0], h[1], 0]) {
        translate([0, 0, -eps])
            cylinder(d = caster_hole_diameter, h = plate_thickness + 2 * eps, $fn = 24);
        translate([0, 0, plate_thickness - caster_nut_pocket_depth])
            cylinder(d = (caster_nut_width_af + caster_nut_clearance) / cos(30), h = caster_nut_pocket_depth + eps, $fn = 6);
    }
}

// ---- Level 3: lidar ----
module lidar_holes() {
    for (h = lidar_holes) translate([h[0], h[1], -eps]) {
        cylinder(d = lidar_screw_hole_diameter, h = plate_thickness + 2 * eps, $fn = 24);
        cylinder(d = lidar_screw_cb_diameter, h = lidar_screw_cb_depth + eps, $fn = 32);
    }
}

module hood_holes() {
    for (h = hood_holes) translate([h[0], h[1], 0]) m3_nut_hole();
}

module usb_standoffs() {
    for (h = usb_holes) translate([h[0], h[1], -usb_standoff_height])
        cylinder(d = usb_standoff_diameter, h = usb_standoff_height + eps, $fn = 48);
}

module usb_holes() {
    for (h = usb_holes) translate([h[0], h[1], 0]) {
        translate([0, 0, -usb_standoff_height - eps])
            cylinder(d = usb_hole_diameter, h = usb_standoff_height + plate_thickness + 2 * eps, $fn = 24);
        translate([0, 0, plate_thickness - caster_nut_pocket_depth])
            cylinder(d = (caster_nut_width_af + caster_nut_clearance) / cos(30), h = caster_nut_pocket_depth + eps, $fn = 6);
    }
}

module lidar_cable_slot() {
    c = lidar_to_plate([lidar_connector_x, 0]);
    translate([c[0], c[1], -eps])
        linear_extrude(height = plate_thickness + 2 * eps)
            offset(r = 2) square([lidar_cable_slot_size[1] - 4, lidar_cable_slot_size[0] - 4], center = true);
}
