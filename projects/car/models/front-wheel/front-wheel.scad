// Free-running wheel, print two, outer face down.
include <../../lib/common.scad>
use <../../lib/wheel.scad>

front_bore = stub_jr + run_gap;

// Four strips in the first layer: the gaps between them are narrower than the
// hooks, so the hooks do not drop into them as the wheel turns.
module front_wheel() wheel(outer_y - front_in, outer_y - front_in, 9,
                           2 * front_bore, [[0, 90], [45, 135]])
    circle(r = front_bore);

front_wheel();
