// snowflake — the cloud's snowflakes, printed apart to press into the
// pockets of the cloud with `split = true` (see shape.scad, Loose
// snowflakes). Each lies on its flat back, its curved front up.
//
// `flake = 0` (the default) writes all four in one row, in their order
// across the cloud's front, left to right as you look at it. They differ
// in size and curve, so each fits only its own pocket: keep them in that
// order. `flake = 1` .. `4` writes just that one.

include <shape.scad>

flake = 0;

assert(flake >= 0 && flake <= len(flakes), "flake is 0 (all) or 1 .. len(flakes)");

if (flake == 0) for (i = [0 : len(flakes) - 1]) flake_part(i);
else flake_part(flake - 1);
