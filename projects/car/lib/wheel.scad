// The wheel both axles use. z = 0 is the outer face, which prints on the bed.
// children() is the bore's 2D outline.
//
// The axle's hooks catch on the ledge around the bore, which starts in the air, over
// their pocket. A ring cannot print there, but straight strips held at both ends
// can. So the bore closes in steps: strips[i] lists the directions in which layer i
// adds a pair of strips, bore_w apart. The layer after the last has the bore whole.
include <common.scad>

module wheel(w, hub_z1, hub_r, bore_w, strips) {
    difference() {
        union() {
            difference() {
                union() {
                    cylinder(r1 = wheel_r - 1, r2 = wheel_r, h = 1);
                    translate([0, 0, 1]) cylinder(r = wheel_r, h = w - 2);
                    translate([0, 0, w - 1]) cylinder(r1 = wheel_r, r2 = wheel_r - 1, h = 1);
                }
                translate([0, 0, -1]) cylinder(r = wheel_r - 7, h = w + 2);
                // tread: slanted grooves meeting in a V, which points forward at the top of
                // a left wheel
                for (m = [0, 1]) translate([0, 0, m * w]) mirror([0, 0, m])
                    linear_extrude(w / 2 + 0.01, twist = 8, slices = 16)
                        for (a = [0:15:359]) rotate(a) translate([wheel_r - 1.2, -0.9]) square([3, 1.8]);
            }
            for (a = [0:72:359]) rotate(a) translate([0, -3.5, 0]) cube([wheel_r - 5, 7, 8]);
            cylinder(r = hub_r, h = hub_z1);
        }
        translate([0, 0, -1]) cylinder(r = pocket_r, h = hub_ledge + 1);
        for (i = [0:len(strips) - 1])
            translate([0, 0, hub_ledge + i * layer_h - 0.01]) linear_extrude(layer_h + 0.01)
                intersection() {
                    circle(r = pocket_r);
                    intersection_for (a = [for (j = [0:i]) each strips[j]])
                        rotate(a) square([bore_w, 4 * pocket_r], center = true);
                }
        translate([0, 0, -1]) linear_extrude(200) children();
    }
}
