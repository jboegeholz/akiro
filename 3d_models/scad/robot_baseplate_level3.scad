// Robot baseplate, level 3 (top): RPLIDAR A1M8 on its own metal feet, centred,
// motor to the rear. Cable slot under the lidar connectors down to level 2.
// The hood (lidar_hood.scad) is screwed on with two side tabs (M3x10, captive
// nuts on the underside).
// The lidar's USB adapter hangs on standoffs under the plate (M2x12 countersunk).
// Print upside down (top on the bed), so the standoffs need no supports.
// Corner holes like level 1: inner set head on top (standoffs from level 2).
// Parameters: see robot_baseplate_common.scad

include <robot_baseplate_common.scad>

difference() {
    union() {
        plate_body();
        usb_standoffs();
    }
    corner_holes(outer_head_on_top = false);
    lidar_holes();
    lidar_cable_slot();
    hood_holes();
    usb_holes();
}

echo(str("USB adapter holes: ", usb_holes));
echo(str("Hood holes: ", hood_holes));
echo(str("Lidar holes: ", lidar_holes, ", scan plane ", lidar_scan_z, " mm above the plate top"));
