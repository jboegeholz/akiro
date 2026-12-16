// Robot baseplate, level 1 (bottom): motor mounting plates, battery tray,
// DC-DC converter HW-851 on printed domes in front of it, ball caster
// underneath (front centre).
// Corner holes: outer set head below, inner set head on top.
// Parameters: see robot_baseplate_common.scad

include <robot_baseplate_common.scad>

difference() {
    union() {
        plate_body();
        dcdc_domes();
    }
    corner_holes(outer_head_on_top = false);
    motor_holes();
    battery_holes();
    caster_holes();
    dcdc_holes();
}

echo(str("Outer holes at X=±", outer_hole[0], " Y=±", outer_hole[1], " (head below)"));
echo(str("Inner holes at X=±", inner_hole[0], " Y=±", inner_hole[1], " (head on top)"));
echo(str("Motor holes (right side, mirrored left): ", motor_holes));
echo(str("DC-DC holes: terminal end ", dcdc_term_holes, ", USB end ", dcdc_usb_hole));
echo(str("Battery holes: ", battery_holes));
echo(str("Caster holes: ", caster_holes, ", ground clearance ", ground_clearance, " mm -> wheel diameter ", required_wheel_diameter, " mm"));
