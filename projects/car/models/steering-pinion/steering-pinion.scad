// Steering pinion, prints flat.
include <../../lib/gears.scad>

module steering_pinion() difference() {
    linear_extrude(st_face, center = true) steering_pinion2d();
    linear_extrude(60, center = true) rotate(30) hex2d(col_seat, hex_gap);
}

translate([0, 0, st_face / 2]) steering_pinion();
