// Bearing keeper, print five. Lies across a bearing, over its shaft.
include <../../lib/common.scad>
module keeper() clip_pin(keeper_r, keeper_grip, 3.4, 2.2, 1.3, 0.5, 12, 3.5);
translate([0, 0, keeper_r * 0.82]) keeper();
