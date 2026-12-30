// Right rear wheel, outer face on the bed.
include <../../lib/common.scad>   // for $fn, which use does not carry over
use <rear-wheel-shape.scad>
mirror([1, 0, 0]) rear_wheel();
