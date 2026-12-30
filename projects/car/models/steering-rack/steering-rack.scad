// Steering rack. The teeth lean with the column. Prints on its flat underside.
include <../../lib/gears.scad>

// Origin: the car's middle, on the ground, above the rack's own centre line.
module steering_rack() {
    ty = [col_y - 15, col_y + 15];
    end_y = king_y + arm_out;
    module bar(y0, y1, w) translate([-w / 2, y0, rack_z0]) cube([w, y1 - y0, rack_z1 - rack_z0]);
    difference() {
        union() {
            bar(-rack_pad_y - 1, ty[0], rack_w);
            bar(ty[1], rack_pad_y + 1, rack_w);
            for (s = [-1, 1]) {
                hull() {
                    bar(s > 0 ? rack_pad_y : -end_y, s > 0 ? end_y : -rack_pad_y, rack_pad_w);
                    translate([0, s * end_y, rack_z0]) cylinder(r = rack_pad_w / 2, h = rack_z1 - rack_z0);
                }
            }
            intersection() {
                translate([-rack_w / 2, ty[0] - 0.01, rack_z0]) cube([rack_w, ty[1] - ty[0] + 0.02, 60]);
                // tooth lines run parallel to the column
                translate([0, col_y, pitch_z - st_sep]) rotate([0, 180 + col_tilt, 0]) rotate([180, 0, 0])
                    along_x(-30, 30) steering_rack2d(-15.1, 15.1, 20);
            }
        }
        for (s = [-1, 1]) translate([0, s * end_y, 0]) cylinder(r = bolt_hole, h = 100);
    }
}

translate([0, 0, -rack_z0]) steering_rack();
