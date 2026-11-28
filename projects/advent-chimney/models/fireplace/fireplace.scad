// fireplace — the ground floor, where the surprises land, printed whole.
//
// The geometry is in shape.scad. This file prints it in one piece, upright,
// as it stands. The funnel and the mantel's underside are 45°; the arch's
// crown may need support. For a printer with one filament, print
// hearth.scad, bricks.scad and mantel.scad instead: the same fireplace in
// three single-colour pieces.
//
// COLOUR. `accent = false` (the default) writes the fireplace as one solid,
// for the checks and a one-colour print. `accent = true` writes it as three
// top-level objects that together are exactly that solid: the bricks, the
// mantel (corbel and shelf, from `brick_h` to `fp_h`; the chimney stub on
// it is brick again) and the hearth (everything below `hearth_h`: the slab
// in front, the firebox floor and a plinth round the body). All three are
// horizontal bands, so a print costs three filament swaps. Export with
// --enable=lazy-union and convert with tools/multicolor-3mf.py (see README).

include <shape.scad>

/* [Colour] */
accent       = false;
base_color   = "firebrick";   // preview tint only; the slicer picks filaments
mantel_color = "saddlebrown";
hearth_color = "gray";

if (accent) {
    color(base_color)   difference()   { fireplace_body(); mantel_region(); hearth_region(); }
    color(mantel_color) intersection() { fireplace_body(); mantel_region(); }
    color(hearth_color) intersection() { fireplace_body(); hearth_region(); }
} else
    fireplace_body();
