// Four open cylinders on two bulkheads. The bulkheads' half-round notches close
// the crankshaft's bearings from above. Prints upside down, deck on the bed.
include <../../lib/common.scad>

leg_e    = foot_y + 4.6;    // outer edge of the feet
leg_fat  = 4;               // the legs' outer slope stands this far above the bolts' seats
leg_in   = 25.5;            // the legs reach in to here, past the bulkheads (bulk_in)...
well_r   = 3.6;             // room for the bolts' hooks
leg_y    = 15;              // ...but keep this far out, clear of cranks and conrods
function leg_z(y) = foot_seat + leg_fat + 1.1 * (foot_y - y);

// Bulkhead and its two legs, seen along the crankshaft.
module bulkhead2d() difference() {
    polygon([[-leg_e, rail_top + 0.1], [leg_e, rail_top + 0.1], [leg_e, leg_z(leg_e)],
             [bank_hy, leg_z(bank_hy)], [bank_hy, bank_z1], [-bank_hy, bank_z1],
             [-bank_hy, leg_z(bank_hy)], [-leg_e, leg_z(leg_e)]]);
    translate([-rail_in - 0.2, 0]) square([2 * rail_in + 0.4, axle_z + 0.15]);
}

// The legs alone, for the part that widens them towards the middle of the engine.
// It carries most of the load: the bolts' wells leave little of the bulkheads there.
module legs2d() for (s = [-1, 1]) scale([s, 1])
    polygon([[leg_y, rail_top + 0.1], [leg_e, rail_top + 0.1], [leg_e, leg_z(leg_e)],
             [bank_hy - 1, leg_z(bank_hy - 1)], [bank_hy - 1, bank_z0 + 0.5], [bank_hy, bank_z0 + 0.5],
             [leg_y, bank_z0 - 4.5]]);

// Hole for an engine bolt, coming from below, and the well its hooks open in. The
// well is open upwards and outwards (+y), to reach the hooks. The seat they catch on
// prints in the air, so, as in the wheels, the hole closes in steps of straight
// strips held at both ends: across the well, then along it, then over the corners.
module bolt_well() {
    seat = bank_z1 - ceil((bank_z1 - foot_seat) / layer_h) * layer_h;   // on a whole layer
    strips = [[90], [0], [45, 135]];
    module well2d() translate([-well_r, -well_r]) square([2 * well_r, well_r + 10]);
    cylinder(r = bolt_hole, h = 60);
    translate([0, 0, seat]) linear_extrude(20) well2d();
    for (i = [0:len(strips) - 1])
        translate([0, 0, seat - (i + 1) * layer_h]) linear_extrude(layer_h + 0.01) intersection() {
            well2d();
            intersection_for (a = [for (j = [0:i]) each strips[j]])
                rotate(a) square([2 * bolt_hole, 40], center = true);
        }
}

module engine_block() difference() {
    union() {
        translate([-bulk_out, -bank_hy, bank_z0]) cube([2 * bulk_out, 2 * bank_hy, bank_z1 - bank_z0]);
        for (m = [0, 1]) mirror([m, 0, 0]) rotate([90, 0, 90]) {
            translate([0, 0, bulk_in]) linear_extrude(bulk_out - bulk_in) bulkhead2d();
            translate([0, 0, leg_in]) linear_extrude(bulk_out - leg_in - 1) legs2d();
        }
    }
    // the frame's bearings stand here
    for (m = [0, 1]) mirror([m, 0, 0]) translate([bulk_in - 0.3, -rail_in - 0.2, 0])
        cube([20, 2 * rail_in + 0.4, axle_z + 0.15]);
    for (u = cyl_u) translate([u, 0, bank_z0 - 1]) cylinder(r = cyl_r, h = 50);
    translate([0, 0, axle_z]) rotate([0, 90, 0]) cylinder(r = bore_r, h = 200, center = true);
    for (u = [-1, 1], s = [-1, 1]) translate([u * (bulk_in + bulk_out) / 2, s * foot_y, 0]) {
        scale([1, s, 1]) bolt_well();
    }
    // cooling fins
    for (z = [bank_z0 + 5 : 3.5 : bank_z1 - 3], s = [-1, 1]) translate([0, s * bank_hy, z])
        rotate([45, 0, 0]) cube([2 * bulk_out - 6, 1.5, 1.5], center = true);
}

translate([0, 0, bank_z1]) rotate([180, 0, 0]) engine_block();
