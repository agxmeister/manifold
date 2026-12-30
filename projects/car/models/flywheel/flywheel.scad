// Flywheel with a ribbed rim for a thumb. Prints flat.
include <../../lib/common.scad>

module flywheel() difference() {
    h = fly_x[1] - fly_x[0];
    cylinder(r = fly_r, h = h);
    translate([0, 0, -1]) linear_extrude(h + 2) hex2d(shaft_seat, hex_gap);
    bed_bevel(shaft_seat);
    for (a = [0:15:359]) rotate(a) translate([fly_r + 0.6, 0, -1]) cylinder(r = 1.8, h = h + 2, $fn = 24);
    for (a = [30:60:359]) rotate(a) translate([10.8, 0, -1]) cylinder(r = 3, h = h + 2);
}

flywheel();
