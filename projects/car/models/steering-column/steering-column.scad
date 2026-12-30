// Steering column, prints lying down. x = 0 is the middle of the pinion.
include <../../lib/common.scad>

module steering_column() {
    tip = 4;
    f = st_face / 2 + 0.15;
    b = swheel_s + swheel_h + 0.15;
    difference() {
        union() {
            hexbar(-f - 0.01, brg1_s[0] - 0.5, col_af);
            collar(st_face / 2 + 0.05, brg1_s[0] - face_gap, col_af, 4.8);
            journal(brg1_s[0] - 0.6, brg1_s[1] + 0.6, col_af, col_jr);
            collar(brg1_s[1] + face_gap, brg1_s[1] + 2.4, col_af, 4.8);
            hexbar(brg1_s[1] + 0.5, brg2_s[0] - 1.5, col_af);
            journal(brg2_s[0] - 1.6, brg2_s[1] + 0.3, col_af, col_jr);
            hexbar(brg2_s[1] + 0.2, b + 0.01, col_af);
            hooks(b, 0.55, tip, 0.8) shaft2d(col_af);
            rotate(180) hooks(f, 0.55, tip, 0.8) shaft2d(col_af);
        }
        hook_slot(b + tip, 13, 1.5);
        rotate(180) hook_slot(f + tip, 13, 1.5);
    }
}

translate([0, 0, col_af / 2]) steering_column();
