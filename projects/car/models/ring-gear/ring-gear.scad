// Large bevel gear on the rear axle. Its long hub reaches the far bearing, so the
// gear cannot slide along the axle. Prints on its back.
include <../../lib/gears.scad>

// Origin: where the two shafts' axes cross. The gear's back faces +z.
module ring_gear() {
    ri = bv_toe * bv_rr + 0.6;
    zc = ri * 0.66 + bv_sep;     // level with the tooth roots, where the rim meets them
    difference() {
        union() {
            intersection() {
                translate([0, 0, bv_sep]) bevel_teeth(bv_zr, bv_rr, bv_rp, 6, 14.5, 180 / bv_zr);
                difference() {
                    translate([0, 0, 5]) cylinder(r = ring_r, h = 20);
                    cylinder(r = ri, h = 60, center = true);
                }
            }
            translate([0, 0, 14.6]) cylinder(r = ring_r, h = ring_back - 14.6);
            translate([0, 0, zc]) cylinder(r = ri + 0.3, h = ring_back - zc);
            translate([0, 0, -rail_in + face_gap]) cylinder(r = 7.2, h = rail_in + zc);
        }
        linear_extrude(100, center = true) hex2d(shaft_seat, hex_gap);
        translate([0, 0, ring_back]) mirror([0, 0, 1]) bed_bevel(shaft_seat);
    }
}

translate([0, 0, ring_back]) rotate([180, 0, 0]) ring_gear();
