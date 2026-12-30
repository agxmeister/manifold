// Vintage starting handle: pushes onto the front of the crankshaft and pulls off.
include <../../lib/common.scad>

module starting_handle() difference() {
    union() {
        cylinder(r = 8, h = handle_x[1] - handle_x[0]);
        linear_extrude(6) hull() { circle(r = 8); translate([handle_r, 0]) circle(r = 6.5); }
        translate([handle_r, 0, 0]) {
            cylinder(r = 5, h = 27);
            translate([0, 0, 6]) cylinder(r1 = 6.5, r2 = 5, h = 1.5);
            translate([0, 0, 27]) cylinder(r1 = 5, r2 = 3.5, h = 1.5);
        }
    }
    translate([0, 0, -1]) linear_extrude(40) hex2d(shaft_seat, grip_gap);
    bed_bevel(shaft_seat);
}

starting_handle();
