// Driven wheel, print two, outer face down.
include <../../lib/common.scad>
use <../../lib/wheel.scad>

module rear_wheel() wheel(outer_y - rear_in, outer_y - hub_out, outer_y - rail_out - 0.4, 8.5)
    hex2d(shaft_seat, hex_gap);

rear_wheel();
