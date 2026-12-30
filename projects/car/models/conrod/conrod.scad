// Connecting rod: an open eye that clicks onto the crankpin from above, and a
// closed one for the wrist pin. Print four, lying flat.
include <../../lib/common.scad>

module conrod2d() {
    big = shaft_jr + 0.2;
    m   = shaft_af / 2 - 0.35;    // half the mouth: it clicks over the crankpin's flats
    difference() {
        union() {
            circle(r = big + 2.1);
            translate([0, rod_l]) circle(r = 3.4);
            polygon([[-3.2, 3], [3.2, 3], [2.4, rod_l], [-2.4, rod_l]]);
        }
        circle(r = big);
        translate([-m, -20]) square([2 * m, 20]);
        polygon([[-m, -4], [m, -4], [6.2, -7.5], [-6.2, -7.5]]);
        translate([0, rod_l]) circle(d = wrist_d + 0.45, $fn = 32);
    }
}
module conrod() linear_extrude(rod_t, center = true) conrod2d();

translate([0, 0, rod_t / 2]) conrod();
