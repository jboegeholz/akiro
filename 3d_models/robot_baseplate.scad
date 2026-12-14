// Robot baseplate (rebuild of "robot_baseplate v2.3mf")
// Rectangular plate with large rounded corners, no holes.

$fn = 128;

// =========================
// Parameters
// =========================
plate_width  = 160;   // X
plate_length = 180;   // Y
plate_thickness = 10; // Z
corner_radius = 35;

// =========================
// Model
// =========================
module rounded_rect(w, l, r) {
    offset(r = r) square([w - 2 * r, l - 2 * r], center = true);
}

linear_extrude(height = plate_thickness)
    rounded_rect(plate_width, plate_length, corner_radius);
