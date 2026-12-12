// clay-molds — CUTTER: an open wall in the mould's outline with a flat
// pressing flange. Prints flange-down, cutting edge up; flip it over to use
// (palm on the flange, edge into the clay).
//
//   openscad -D 'shape="star"' -o ../../exports/cutter-cutter-star.stl cutter.scad

shape = "heart";   // heart | star | flower | snowflake

include <../../lib/molds.scad>

steps = 4;   // the base wall thins to the edge wall in this many 0.2 mm stairs
fill  = 4;   // BELOW the cutting zone, outside gaps narrower than 2*fill
             // between walls are filled solid, so slots between neighbouring
             // walls are only edge_len deep. The cutting zone itself is never
             // filled: a filled top there would press clay instead of cutting.

// The wall's outer boundary: the outline grown by w, optionally with narrow
// outside gaps closed.
module outer(w, closed) {
    if (closed) offset(r = -fill) offset(r = fill + w) outline(shape);
    else offset(r = w) outline(shape);
}

module wall(w, z0, z1, closed = false) {
    translate([0, 0, z0]) linear_extrude(z1 - z0)
        difference() { outer(w, closed); outline(shape); }
}

module cutter() {
    // flange on the bed
    linear_extrude(flange_t) difference() {
        offset(r = base_wall + flange_w) outline(shape);
        outline(shape);
    }
    // thick lower wall, a short staircase, then the thin cutting edge
    z_step = cutter_h - edge_len;
    wall(base_wall, 0, z_step, closed = true);
    for (i = [1:steps])
        wall(base_wall - (base_wall - edge_wall) * i / steps,
             z_step + 0.2 * (i - 1) - 0.01, z_step + 0.2 * i);
    wall(edge_wall, z_step + 0.2 * steps - 0.01, cutter_h);
}

cutter();
