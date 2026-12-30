// Ladder frame, with the front axle beam, all bearings and the rack's guides
// growing out of it. Prints as it stands, flat underside on the bed.
include <../../lib/common.scad>

module box(x, y, z) translate([x[0], y[0], z[0]])
    cube([x[1] - x[0], y[1] - y[0], z[1] - z[0]]);

// Open-topped slot for a shaft along x, centred on the origin.
module u_slot(r, l, up = 40) {
    rotate([0, 90, 0]) cylinder(r = r, h = l, center = true);
    translate([-l / 2, -r, 0]) cube([l, 2 * r, up]);
}

module column_bearing(s, foot) difference() {
    union() {
        children();
        on_column() translate([s[0], -keeper_grip / 2, -14])
            cube([s[1] - s[0], keeper_grip, 14 + col_keep + keeper_hole + 2]);
    }
    on_column() {
        translate([(s[0] + s[1]) / 2, 0, 0]) u_slot(col_jr + run_gap, 30);
        translate([(s[0] + s[1]) / 2, 0, col_keep]) rotate([0, 0, 90]) teardrop(keeper_hole, 60);
    }
}

module rails() {
    for (s = [-1, 1]) scale([1, s, 1]) box([frame_x1, frame_x0], [rail_in, rail_out], [frame_z, rail_top]);
    box([4, frame_x0], [-rail_out, rail_out], [frame_z, rail_top]);
    box([frame_x1, frame_x1 + 6], [-rail_out, rail_out], [frame_z, rail_top]);
}

module front_beam() difference() {
    union() {
        rotate([90, 0, 90]) linear_extrude(2 * beam_hx, center = true) polygon([
            [-king_y, frame_z], [king_y, frame_z], [king_y, beam_top], [33, beam_top],
            [28, 37], [-28, 37], [-33, beam_top], [-king_y, beam_top]]);
        for (s = [-1, 1]) translate([0, s * king_y, frame_z]) cylinder(r = boss_r, h = beam_top - frame_z);
    }
    for (s = [-1, 1]) translate([0, s * king_y, 0]) cylinder(r = bolt_hole, h = 100);
}

// The rack slides on the floor between two cheeks.
module rack_guide(y) difference() {
    box([-26.5, 0], y, [frame_z, 39]);
    box([-arm_x - rack_w / 2 - 0.3, -arm_x + rack_w / 2 + 0.3], [-99, 99], [rack_z0 - 0.2, 99]);
}

module engine_seat(u) {
    box([eng_x + u[0], eng_x + u[1]], [-rail_in - 1, rail_in + 1], [frame_z, rail_top]);
    box([eng_x + u[0], eng_x + u[1]], [-rail_in, rail_in], [frame_z, axle_z]);
}

module axle_block() difference() {
    box([rear_x - ax_block_hx, rear_x + ax_block_hx], [rail_in, rail_out], [frame_z, ax_keep + keeper_hole + 2]);
    translate([rear_x, 0, axle_z]) rotate([0, 0, 90]) u_slot(bore_r, 100);
    translate([rear_x, (rail_in + rail_out) / 2, ax_keep]) teardrop(keeper_hole, 60);
}

module tail_bearing() {
    box(tail_x, [-rail_in - 1, rail_in + 1], [frame_z, rail_top]);
    difference() {
        box(tail_x, [-ax_block_hx, ax_block_hx], [frame_z, ax_keep + keeper_hole + 2]);
        translate([(tail_x[0] + tail_x[1]) / 2, 0, ax_keep]) rotate([0, 0, 90]) teardrop(keeper_hole, 60);
    }
}

module dash() {
    x = [-117, -110.2];
    box(x, [-rail_in - 1, rail_in + 1], [frame_z, rail_top]);
    intersection() {
        column_bearing(brg2_s) box(x, [6.5, col_y + keeper_grip / 2], [frame_z, 70]);
        box([x[0], -109.4], [6.5, 40], [frame_z, 120]);   // the engine block has to pass
    }
    // rib down to the left rail, clear of the flywheel
    translate([0, col_y + keeper_grip / 2, 0]) rotate([90, 0, 0]) linear_extrude(6)
        polygon([[x[0] + 1, frame_z], [x[0] + 1, 66], [x[0] - 2, 62], [-138, rail_top], [-138, frame_z]]);
}

module frame() difference() {
    union() {
        rails();
        front_beam();
        rack_guide([-guide_y, -6.5]);
        rack_guide([6.5, guide_y]);
        intersection() {
            column_bearing(brg1_s) box([-28.5, -20.4], [6.5, col_y + keeper_grip / 2], [frame_z, 42]);
            box([-28.5, -12], [6.5, 40], [rail_top, 120]);
        }
        engine_seat([bulk_in, bulk_out]);
        engine_seat([-bulk_out, -bulk_in]);
        dash();
        tail_bearing();
        for (s = [-1, 1]) scale([1, s, 1]) axle_block();
    }
    // the crankshaft drops into everything from above
    translate([-70, 0, axle_z]) u_slot(bore_r, 170);
    for (u = [-1, 1], s = [-1, 1])
        translate([eng_x + u * (bulk_in + bulk_out) / 2, s * foot_y, 0]) cylinder(r = bolt_hole, h = 60);
}

translate([-(frame_x0 + frame_x1) / 2, 0, -frame_z]) frame();
