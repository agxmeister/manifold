// The whole car put together, for previews and collision checks. Not for printing.
//   openscad -D steer=7 -D crank=40 lib/assembly.scad
include <common.scad>
use <../models/frame/frame.scad>
use <../models/engine-block/engine-block.scad>
use <../models/crankshaft/crankshaft.scad>
use <../models/conrod/conrod.scad>
use <../models/piston/piston.scad>
use <../models/flywheel/flywheel.scad>
use <../models/starting-handle/starting-handle.scad>
use <../models/bevel-pinion/bevel-pinion.scad>
use <../models/ring-gear/ring-gear.scad>
use <../models/rear-axle/rear-axle.scad>
use <../models/rear-wheel/rear-wheel-shape.scad>
use <../models/front-wheel/front-wheel-shape.scad>
use <../models/knuckle/knuckle-shape.scad>
use <../models/steering-rack/steering-rack.scad>
use <../models/steering-pinion/steering-pinion.scad>
use <../models/steering-column/steering-column.scad>
use <../models/steering-wheel/steering-wheel.scad>
use <../models/pins/kingpin.scad>
use <../models/pins/bolt.scad>
use <../models/pins/keeper.scad>

steer = 0;     // rack position, -7.5..7.5; positive steers right
crank = 0;     // engine angle, deg
part  = "";    // show one group only
other = "";    // with `part`: show only where the two groups overlap

// Rear of the wheel swings outboard by this angle on side s.
function knuckle_a(s) = atan((arm_out + s * steer) / arm_x) - atan(arm_out / arm_x);

module at_knuckle(s) scale([1, s, 1]) translate([0, king_y, 0]) rotate(-knuckle_a(s)) children();
module on_crank() translate([0, 0, axle_z]) rotate([crank, 0, 0]) children();
module on_axle() translate([rear_x, 0, axle_z]) rotate([0, -crank / 2, 0]) children();
module on_col() on_column() rotate([-steer / st_pr * 180 / PI, 0, 0]) children();

module group(n) {
    if (n == "frame") frame();
    if (n == "block") translate([eng_x, 0, 0]) engine_block();
    if (n == "crankshaft") on_crank() crankshaft();
    if (n == "flywheel") on_crank() translate([fly_x[0], 0, 0]) rotate([90, 0, 90]) flywheel();
    if (n == "handle") on_crank() translate([handle_x[0], 0, 0]) rotate([90, 0, 90]) starting_handle();
    if (n == "pinion") translate([rear_x, 0, 0]) on_crank() rotate([0, 90, 0]) bevel_pinion();
    if (n == "ring") on_axle() rotate([-90, 0, 0]) ring_gear();
    if (n == "axle") on_axle() rotate([0, 0, 90]) rear_axle();
    // crank throws lie along y, so a piston is at the top at crank = 90
    if (n == "rods" || n == "pistons") for (i = [0:3]) {
        a  = crank - 90;
        py = -cyl_s[i] * throw * sin(a);
        pz = piston_z(a, cyl_s[i]);
        cz = axle_z + cyl_s[i] * throw * cos(a);
        translate([eng_x + cyl_u[i], 0, 0])
            if (n == "pistons") translate([0, 0, pz]) piston();
            else translate([0, py, cz]) rotate([atan2(py, pz - cz), 0, 0]) rotate([90, 0, 90]) conrod();
    }
    if (n == "rearwheels") for (s = [-1, 1]) scale([1, s, 1]) translate([rear_x, outer_y, axle_z])
        rotate([0, -crank / 2, 0]) rotate([90, 0, 0]) rear_wheel();
    if (n == "frontwheels") for (s = [-1, 1]) at_knuckle(s)
        translate([0, outer_y + front_out - king_y, axle_z]) rotate([90, 0, 0]) front_wheel();
    if (n == "knuckles") for (s = [-1, 1]) at_knuckle(s) knuckle();
    if (n == "rack") translate([-arm_x, steer, 0]) steering_rack();
    if (n == "stpinion") on_col() rotate([0, 90, 0]) steering_pinion();
    if (n == "column") on_col() steering_column();
    if (n == "swheel") on_col() translate([swheel_s + swheel_h, 0, 0]) rotate([0, -90, 0]) steering_wheel();
    if (n == "kingpins") for (s = [-1, 1]) at_knuckle(s) translate([0, 0, lug_top1]) rotate([0, 90, 0]) kingpin();
    if (n == "tiebolts") for (s = [-1, 1]) translate([-arm_x, s * (king_y + arm_out) + steer, lug_top1])
        rotate([0, 90, 0]) bolt();
    if (n == "engbolts") for (u = [-1, 1], s = [-1, 1])
        translate([eng_x + u * (bulk_in + bulk_out) / 2, s * foot_y, frame_z]) rotate([0, -90, 0]) bolt();
    if (n == "keepers") {
        g = keeper_grip / 2;
        for (s = [-1, 1]) translate([rear_x - g, s * (rail_in + rail_out) / 2, ax_keep]) keeper();
        translate([(tail_x[0] + tail_x[1]) / 2, -g, ax_keep]) rotate(90) keeper();
        for (b = [brg1_s, brg2_s]) on_column() translate([(b[0] + b[1]) / 2, -g, col_keep]) rotate(90) keeper();
    }
}

colours = [["frame", "SlateGray"], ["block", "Firebrick"], ["crankshaft", "Goldenrod"],
    ["flywheel", "DimGray"], ["handle", "Goldenrod"], ["pinion", "Orange"], ["ring", "Orange"],
    ["axle", "Silver"], ["rods", "Silver"], ["pistons", "Gainsboro"], ["rearwheels", "#333333"],
    ["frontwheels", "#333333"], ["knuckles", "SteelBlue"], ["rack", "Orange"], ["stpinion", "Goldenrod"],
    ["column", "Silver"], ["swheel", "Sienna"], ["kingpins", "Gold"], ["tiebolts", "Gold"],
    ["engbolts", "Gold"], ["keepers", "Gold"]];

if (part != "" && other != "") intersection() { group(part); group(other); }
else for (c = colours) if (part == "" || part == c[0]) color(c[1]) group(c[0]);
