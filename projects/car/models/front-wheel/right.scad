// Right front wheel, outer face on the bed.
include <../../lib/common.scad>   // for $fn, which use does not carry over
use <front-wheel-shape.scad>
mirror([1, 0, 0]) front_wheel();
