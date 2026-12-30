// Free-running wheel, print two, outer face down.
include <../../lib/common.scad>
use <../../lib/wheel.scad>

module front_wheel() wheel(outer_y - front_in, outer_y - hub_out, outer_y - front_in, 9)
    circle(r = stub_jr + run_gap);

front_wheel();
