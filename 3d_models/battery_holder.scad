// Battery tray for the URGENEX 2200 mAh LiPo (80 x 36 x 28 mm), level 1.
// Battery lies flat, long side along Y, cables to the rear (-Y): the rear
// wall is open. Held down by one hook-and-loop strap through slots in the side
// walls. Screwed to the baseplate with 4 M3 screws through side tabs into
// captive nuts on the underside of the baseplate.

$fn = 48;

// =========================
// Parameters
// =========================
battery_size = [36, 80, 28];   // X, Y, Z
clearance    = 0.5;            // per side

floor_thickness = 2;
wall_thickness  = 2;
wall_height     = 12;          // above the floor
corner_radius   = 2;

// Strap slots in the side walls, at floor level
strap_width  = 22;             // for 20 mm hook-and-loop strap
strap_height = 3;
strap_ys     = [0];           // slot centres along Y (one strap in the middle, clear of the tabs)

// Mounting tabs (left and right)
tab_thickness = 4;
tab_width     = 10;            // X, outside the wall
tab_length    = 12;            // Y
tab_ys        = [-28, 28];     // tab centres along Y
tab_radius    = 3;             // rounding of the outer tab corners
mount_hole_diameter = 3.4;     // M3 clearance

// Gussets on both sides of each tab, from the wall down to the tab
gusset_thickness = 2;
gusset_height    = 10;         // at the wall, above the tab

// =========================
// Derived values
// =========================
eps = 0.01;
inner = [battery_size[0] + 2 * clearance, battery_size[1] + 2 * clearance];
outer = inner + 2 * [wall_thickness, wall_thickness];
height = floor_thickness + wall_height;
mount_hole_x = outer[0] / 2 + tab_width / 2;

// =========================
// Model
// =========================
module rounded_rect(size, r) {
    offset(r = r) square(size - 2 * [r, r], center = true);
}

difference() {
    union() {
        // tray
        linear_extrude(height = height) rounded_rect(outer, corner_radius);
        // tabs
        for (sx = [-1, 1], y = tab_ys)
            mirror([sx < 0 ? 1 : 0, 0, 0])
                translate([outer[0] / 2 - wall_thickness, y - tab_length / 2, 0])
                    linear_extrude(height = tab_thickness)
                        offset(r = tab_radius) offset(delta = -tab_radius)
                            square([wall_thickness + tab_width, tab_length]);
        // gussets
        for (sx = [-1, 1], y = tab_ys, sy = [-1, 1])
            mirror([sx < 0 ? 1 : 0, 0, 0])
                translate([0, y + sy * (tab_length - gusset_thickness) / 2 - gusset_thickness / 2, 0])
                    hull() {
                        translate([outer[0] / 2 - eps, 0, 0])
                            cube([eps, gusset_thickness, tab_thickness + gusset_height]);
                        translate([outer[0] / 2 + tab_width - tab_radius, 0, 0])
                            cube([eps, gusset_thickness, tab_thickness]);
                    }
    }

    // battery pocket
    translate([0, 0, floor_thickness])
        linear_extrude(height = height) rounded_rect(inner, 1);

    // open rear wall for the cables
    translate([-inner[0] / 2, -outer[1] / 2 - eps, floor_thickness])
        cube([inner[0], wall_thickness + 2 * eps, height]);

    // strap slots through both side walls
    for (y = strap_ys)
        translate([0, y, floor_thickness + strap_height / 2])
            cube([outer[0] + 2 * eps, strap_width, strap_height], center = true);

    // mounting holes
    for (sx = [-1, 1], y = tab_ys)
        translate([sx * mount_hole_x, y, -eps])
            cylinder(d = mount_hole_diameter, h = tab_thickness + 2 * eps);
}

echo(str("Mounting holes at X=±", mount_hole_x, " Y=", tab_ys, " (relative to the tray centre)"));
