// The wheel both axles use. z = 0 is the outer face, which prints on the bed.
include <common.scad>

module wheel(w, hub_z0, hub_z1, hub_r) {
    difference() {
        union() {
            difference() {
                union() {
                    cylinder(r1 = wheel_r - 1, r2 = wheel_r, h = 1);
                    translate([0, 0, 1]) cylinder(r = wheel_r, h = w - 2);
                    translate([0, 0, w - 1]) cylinder(r1 = wheel_r, r2 = wheel_r - 1, h = 1);
                }
                translate([0, 0, -1]) cylinder(r = wheel_r - 7, h = w + 2);
                // tread: slanted grooves meeting in a V
                for (m = [0, 1]) translate([0, 0, m * w]) mirror([0, 0, m])
                    linear_extrude(w / 2 + 0.01, twist = -8, slices = 16)
                        for (a = [0:15:359]) rotate(a) translate([wheel_r - 1.2, -0.9]) square([3, 1.8]);
            }
            for (a = [0:72:359]) rotate(a) translate([0, -3.5, 0]) cube([wheel_r - 5, 7, 8]);
            cylinder(r = hub_r, h = hub_z1);
        }
        // Pocket for the axle's hooks. Its roof is a ledge only 1-2 mm wide; it
        // has to stay flat, the hooks catch on it.
        translate([0, 0, -1]) cylinder(r = 6.8, h = hub_z0 + 1);
        translate([0, 0, -1]) linear_extrude(200) children();
    }
}
