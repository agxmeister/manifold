// Crankshaft and propeller shaft in one: starting-handle end, four throws,
// flywheel seat, bevel pinion seat. All throws lie in one plane, so it prints
// lying down without support.
include <../../lib/common.scad>

module crankshaft() {
    tip   = 4.5;
    hook_x = -(rear_x + bv_rr * bv_toe) + 0.15;        // measured backwards
    module web(u0, u1, y0, y1) translate([eng_x + u0, y0, -shaft_af / 2]) cube([u1 - u0, y1 - y0, shaft_af]);
    hp = crankpin_l / 2;
    w  = 4.3;
    difference() {
        union() {
            // straight parts
            hexbar(7, crank_x0 - 1.5, shaft_af);
            hull() {    // narrows to find the handle's hole
                hexbar(crank_x0 - 1.6, crank_x0 - 0.7, shaft_af);
                along_x(crank_x0 - 0.01, crank_x0) scale(0.82) shaft2d(shaft_af);
            }
            journal(-7, 7, shaft_af, shaft_jr);
            hexbar(-27, -7, shaft_af);
            journal(eng_x + bulk_in - 1, -27, shaft_af, shaft_jr);
            journal(-111, eng_x - bulk_in + 1, shaft_af, shaft_jr);
            collar(-116.9, -111, shaft_af, 5.8);
            hexbar(tail_x[1] + 0.3, -116.9, shaft_af);
            journal(tail_x[0] - 0.3, tail_x[1] + 0.3, shaft_af, shaft_jr);
            hexbar(-hook_x - 0.01, tail_x[0] - 0.3, shaft_af);
            rotate([0, 0, 180]) hooks(hook_x, 0.55, tip) shaft2d(shaft_af);
            // throws
            for (i = [0:3]) translate([0, cyl_s[i] * throw, 0])
                journal(eng_x + cyl_u[i] - hp - 0.5, eng_x + cyl_u[i] + hp + 0.5, shaft_af, shaft_jr);
            for (m = [0, 1]) translate([m * 2 * eng_x, 0, 0]) mirror([m, 0, 0]) {
                web(24 + hp, bulk_in - face_gap, -w, throw + w);
                web(8 + hp, 24 - hp, -throw - w, throw + w);
            }
            web(-8 + hp, 8 - hp, -throw - w - 1, -throw + w + 1);
        }
        rotate([0, 0, 180]) hook_slot(hook_x + tip, 17, 2);
    }
}

translate([0, 0, shaft_af / 2]) crankshaft();
