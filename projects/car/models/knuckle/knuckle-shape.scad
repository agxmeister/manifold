// Steering knuckle: a fork around the frame's boss, the wheel's stub axle and the
// steering arm. This is the LEFT one; the right one is its mirror image.
include <../../lib/common.scad>

knuckle_front = stub_af / 2;    // this face lies on the bed

// Stub's section. Under 45 degrees the bottom is cut straight: a round one would
// droop there and rub in the wheel. Mirrored, because the stub's +z side is the
// one that lies on the bed.
module stub2d() mirror([0, 1]) intersection() {
    sect2d(stub_af, stub_r);
    let (h = -stub_af / 2, w = sqrt(stub_r * stub_r - h * h))
        polygon([[-w, h], [w, h], [w + 20, h + 20], [-w - 20, h + 20]]);
}

// Origin on the kingpin's axis at ground level.
module knuckle() {
    tip = 4.5;
    in  = front_in + front_out - king_y;            // collar's face
    e   = hub_out + front_out - king_y + stub_play;  // hooks
    y1  = spine_y1 - king_y;
    a   = atan(arm_out / arm_x);
    r_in  = norm([arm_x, max(0, arm_out - rack_s)]) - 0.4;
    r_out = norm([arm_x, arm_out + rack_s]) + 0.4;
    difference() {
        union() {
            for (z = [lug_bot0, lug_top0]) translate([-7, -6.3, z]) cube([7 + knuckle_front, 6.3 + y1, lug_t]);
            translate([-7, spine_y0 - king_y, lug_bot0]) cube([7 + knuckle_front, y1 - spine_y0 + king_y, king_grip]);
            translate([0, 0, lug_top0]) linear_extrude(lug_t) rotate(90 + 90 - a) {
                translate([0, -5]) square([r_out, 10]);
                translate([r_out, 0]) circle(r = 5.2);
            }
            // stub: lies on the bed with its flat, corners sideways
            translate([0, 0, axle_z]) rotate([0, 0, 90]) rotate([90, 0, 0]) {
                collar(y1 - 0.5, in, stub_af, 7.5);
                along_x(y1 - 1, e + 0.01) stub2d();
                hooks(e, 0.8, tip) stub2d();
            }
        }
        translate([0, 0, axle_z]) rotate([0, 0, 90]) rotate([90, 0, 0]) hook_slot(e + tip, e + tip - in, 2.2);
        // kingpin
        translate([0, 0, axle_z]) rotate([0, 0, 180]) rotate([0, -90, 0]) teardrop(bolt_hole, 100);
        // slot for the tie bolt
        translate([0, 0, lug_top0 - 1]) linear_extrude(lug_t + 2) rotate(180 - a) hull()
            for (r = [r_in, r_out]) translate([r, 0]) circle(r = bolt_hole);
    }
}

module knuckle_print() translate([0, 0, knuckle_front]) rotate([0, 90, 0]) translate([0, 0, 0]) knuckle();
