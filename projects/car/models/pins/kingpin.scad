// Kingpin, print two, lying down.
include <../../lib/common.scad>
module kingpin() clip_pin(bolt_r, king_grip, bolt_head_r, 2.5, 1.8, 0.65, 14, 4);
translate([0, 0, bolt_r * 0.82]) kingpin();
