// Four open cylinders on two bulkheads. The bulkheads' half-round notches close
// the crankshaft's bearings from above. Prints upside down, deck on the bed.
include <../../lib/common.scad>

module engine_block() difference() {
    union() {
        translate([-bulk_out, -bank_hy, bank_z0]) cube([2 * bulk_out, 2 * bank_hy, bank_z1 - bank_z0]);
        for (u = [-bulk_out, bulk_in]) translate([u, 0, 0]) rotate([90, 0, 90])
            linear_extrude(bulk_out - bulk_in) difference() {
                e = foot_y + 4.6;
                polygon([[-e, rail_top + 0.1], [e, rail_top + 0.1], [e, foot_seat - 1.1 * (e - foot_y)],
                         [bank_hy, foot_seat + 1.1 * (foot_y - bank_hy)], [bank_hy, bank_z1], [-bank_hy, bank_z1],
                         [-bank_hy, foot_seat + 1.1 * (foot_y - bank_hy)], [-e, foot_seat - 1.1 * (e - foot_y)]]);
                translate([-rail_in - 0.2, 0]) square([2 * rail_in + 0.4, axle_z + 0.15]);
            }
    }
    for (u = cyl_u) translate([u, 0, bank_z0 - 1]) cylinder(r = cyl_r, h = 50);
    translate([0, 0, axle_z]) rotate([0, 90, 0]) cylinder(r = bore_r, h = 200, center = true);
    for (u = [-1, 1], s = [-1, 1]) translate([u * (bulk_in + bulk_out) / 2, s * foot_y, 0]) {
        cylinder(r = bolt_hole, h = 60);
        // level spot on the sloping foot for the bolt's hooks; the head is below
        translate([0, 0, foot_seat]) cylinder(r = 3.6, h = 5);
    }
    // cooling fins
    for (z = [bank_z0 + 5 : 3.5 : bank_z1 - 3], s = [-1, 1]) translate([0, s * bank_hy, z])
        rotate([45, 0, 0]) cube([2 * bulk_out - 6, 1.5, 1.5], center = true);
}

translate([0, 0, bank_z1]) rotate([180, 0, 0]) engine_block();
