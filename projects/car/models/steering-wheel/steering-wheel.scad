// Steering wheel, prints flat, driver's side down.
include <../../lib/common.scad>

module steering_wheel() difference() {
    union() {
        rotate_extrude() translate([swheel_r - 2.6, 2.6]) rotate(22.5) circle(r = 2.6 / cos(22.5), $fn = 8);
        for (a = [90, 210, 330]) rotate(a) translate([0, -2.75, 0]) cube([swheel_r - 2.6, 5.5, 3.6]);
        cylinder(r = 6.5, h = swheel_h);
    }
    translate([0, 0, -1]) linear_extrude(40) rotate(30) hex2d(col_seat, hex_gap);
}

steering_wheel();
