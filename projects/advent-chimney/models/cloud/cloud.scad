// cloud — the snow cloud that closes the chimney's top.
//
// The geometry is in shape.scad. Prints on its flat underside, plug and
// skirt on the bed.
//
// SNOWFLAKES. With `accent = false` and `split = false` (the default) the
// cloud is one solid, for the checks and a one-colour print, no snowflakes.
//
// `accent = true` writes it as two top-level objects that together are
// exactly that solid: the cloud, and snowflakes inlaid flush in its front,
// `flake_d` deep. The flakes share layers with the cloud, so every layer they
// span costs a filament swap; keep them low and in one row to keep that
// short. Export with --enable=lazy-union and convert with
// tools/multicolor-3mf.py (see README).
//
// `split = true` is for a printer with one filament: the cloud gets a pocket
// for each snowflake, and the snowflakes print apart (snowflake.scad), in
// another filament, and press in.

include <shape.scad>

/* [Colour] */
accent       = false;
split        = false;
base_color   = "white";         // preview tint only; the slicer picks filaments
accent_color = "deepskyblue";

assert(!(accent && split), "accent and split are two ways to make the snowflakes: pick one");

if (accent) {
    color(base_color)   difference()   { cloud(); flake_region(); }
    color(accent_color) flake_region();
} else if (split)
    difference() { cloud(); flake_pockets(); }
else
    cloud();
