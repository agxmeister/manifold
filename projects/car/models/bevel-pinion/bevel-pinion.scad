// Small bevel gear at the end of the crankshaft. Prints narrow end down.
include <../../lib/gears.scad>

// Origin: where the two shafts' axes cross. The gear's own axis is +z.
module bevel_pinion() {
    toe = bv_rr * bv_toe;
    difference() {
        union() {
            intersection() {
                bevel_teeth(bv_zp, bv_rp, bv_rr, toe, bv_rr, 0);
                cylinder(r = bv_rp + 0.9 * bv_m, h = 60);    // no needle-sharp tips
            }
            translate([0, 0, bv_rr - 0.01]) cylinder(r = 8.3, h = tail_x[0] - face_gap - rear_x - bv_rr);
        }
        translate([0, 0, toe - 1]) linear_extrude(40) rotate(30) hex2d(shaft_seat, hex_gap);
    }
}

translate([0, 0, -bv_rr * bv_toe]) bevel_pinion();
