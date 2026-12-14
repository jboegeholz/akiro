// Robot baseplate, level 2: Raspberry Pi 5 on printed domes (rear left),
// Pi AI Camera holder (front centre).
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
}

echo(str("Outer holes at X=±", outer_hole[0], " Y=±", outer_hole[1], " (head on top)"));
echo(str("Inner holes at X=±", inner_hole[0], " Y=±", inner_hole[1], " (head below)"));
echo(str("Pi holes: ", pi_holes));
echo(str("Camera holder holes: ", cam_holder_holes));
