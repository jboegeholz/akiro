// Robot baseplate, level 2: Raspberry Pi 5 on printed domes (rear left, SD card to the rear),
// finger notch under the SD card, cable slot in the middle next to the Pi's USB-C port, Pi AI Camera holder (front centre).
// Hanging under the rear: switch holder (right) and WAGO holder (left).
// Corner holes: outer set head on top, inner set head below.
// Parameters: see robot_baseplate_common.scad

include <robot_baseplate_common.scad>

difference() {
    union() {
        plate_body();
        pi_domes();
    }
    corner_holes(outer_head_on_top = true);
    pi_screw_holes();
    cam_holder_holes();
    pi_cable_slot();
    pi_sd_notch();
    switch_holder_holes();
    wago_holder_holes();
}

echo(str("Outer holes at X=±", outer_hole[0], " Y=±", outer_hole[1], " (head on top)"));
echo(str("Inner holes at X=±", inner_hole[0], " Y=±", inner_hole[1], " (head below)"));
echo(str("Pi holes: ", pi_holes));
echo(str("Camera holder holes: ", cam_holder_holes));
echo(str("Switch holder holes: ", switch_holder_holes));
echo(str("WAGO holder holes: ", wago_holder_holes));
echo(str("Cable slot centre: ", pi_cable_slot_center, " size: ", pi_cable_slot_size));
