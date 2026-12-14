// Robot baseplate, level 3 (top): RPLIDAR A1M8 on printed posts, centred,
// motor to the rear. Blocks for the side screws of the hood (lidar_hood.scad),
// cable slot under the lidar connectors down to level 2.
// Corner holes like level 1: inner set head on top (standoffs from level 2).
// Parameters: see robot_baseplate_common.scad

include <robot_baseplate_common.scad>

difference() {
    union() {
        plate_body();
        lidar_posts();
        hood_blocks();
    }
    corner_holes(outer_head_on_top = false);
    lidar_post_holes();
    lidar_cable_slot();
}

echo(str("Lidar holes: ", lidar_holes, ", scan plane ", lidar_scan_z, " mm above the plate top"));
