// Engine bolt and tie bolt, print six (four for the engine, two for the rack).
include <../../lib/common.scad>
module bolt() clip_pin(bolt_r, bolt_grip, bolt_head_r, 2.5, 1.8, 0.65, 14, 4);
translate([0, 0, bolt_r * 0.82]) bolt();
