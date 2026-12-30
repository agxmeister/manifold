// Vintage starting handle: slides onto the front of the crankshaft and pulls off.
// The hub is split opposite the arm. Its two sides are springs: they lean in a
// little, and the shaft spreads them. The hexagon itself is loose and only turns the
// shaft. The sides bend along the layers.
include <../../lib/common.scad>

press    = 0.2;     // how far the shaft spreads each side: more holds the handle tighter
side_t   = 1.2;     // the sides' thickness: more makes them stiffer
split_w  = 1.2;
root_t   = 3.5;     // wall round the shaft on the arm's side
hub_h    = handle_x[1] - handle_x[0];
hole_a   = shaft_seat / 2 + grip_gap;    // from the axis to the hole's flats
root_x   = hole_a * tan(30);             // the sides spring from here

module hole2d() hex2d(shaft_seat, grip_gap);

module root2d() intersection() {
    offset(r = root_t) hole2d();
    translate([root_x, -20]) square(40);
}

// A side's lean: a wedge on its last flat, thickest near the split.
module wedge2d() let (a = shaft_af / 2 - press)
    polygon([[hole_a + 0.3, -1.9], [hole_a, -1.9], [a, 0.8], [a, 1.3], [a + 0.2, 1.8], [hole_a + 0.3, 1.8]]);

module hub2d() difference() {
    union() {
        difference() {
            offset(r = -1) offset(delta = 1) {     // rounds the corners at the roots
                offset(r = side_t) hole2d();
                root2d();
            }
            hole2d();
        }
        for (m = [0, 1]) mirror([0, m]) rotate(150) wedge2d();
    }
    translate([-20, -split_w / 2]) square([20, split_w]);
}

module starting_handle() difference() {
    union() {
        linear_extrude(hub_h) hub2d();
        linear_extrude(6) difference() {
            hull() { root2d(); translate([handle_r, 0]) circle(r = 6.5); }
            hole2d();
        }
        translate([handle_r, 0, 0]) {
            cylinder(r = 5, h = 27);
            translate([0, 0, 6]) cylinder(r1 = 6.5, r2 = 5, h = 1.5);
            translate([0, 0, 27]) cylinder(r1 = 5, r2 = 3.5, h = 1.5);
        }
    }
    // wide mouth, to find the shaft and spread the sides
    translate([0, 0, -0.01]) linear_extrude(2, scale = 7.2 / 9.4) hex2d(9.4);
}

starting_handle();
