// Rear axle: hexagonal, so it turns the wheels. Prints lying down.
include <../../lib/common.scad>

// Along +x here; +x is the car's left.
module rear_axle() {
    tip = 4.5;
    e = hub_out + 0.2;
    difference() {
        union() {
            hexbar(-e, e, shaft_af);
            collar(ring_back + 0.1, rail_in - face_gap, shaft_af, 7);
            for (a = [0, 180]) rotate(a) hooks(e, 0.7, tip) shaft2d(shaft_af);
        }
        for (a = [0, 180]) rotate(a) {
            hook_slot(e + tip, 26, 2);
            // round the corners where the axle runs in the frame
            difference() {
                along_x(rail_in, rail_out + 0.4) circle(r = 10);
                along_x(rail_in - 1, rail_out + 2) circle(r = shaft_jr, $fn = 96);
            }
        }
    }
}

translate([0, 0, shaft_af / 2]) rear_axle();
