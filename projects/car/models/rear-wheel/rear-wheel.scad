// Driven wheel, print two, outer face down.
include <../../lib/common.scad>
use <../../lib/wheel.scad>

// The first two pairs of the hexagon's sides are the ones the hooks rest on.
module rear_wheel() wheel(outer_y - rear_in, outer_y - rail_out - 0.4, 8.5,
                          shaft_seat + 2 * hex_gap, [[30], [150]])
    hex2d(shaft_seat, hex_gap);

rear_wheel();
