// shelf — a wooden shelf that holds the tall chimney to the wall.
//
// A live-edge slab with a cut-out the chimney stands in: the slab runs
// across the chimney's front and back along both its sides to the wall.
// Stick its back, the two faces either side of the chimney, to the wall
// with double-sided tape. A rail stands on the slab along each of those
// faces, so the taped face is `rail_h` tall, taller than the slab is thick.
// (The rails are beside the chimney, clear of the gates, so they can be any
// height.) The chimney stands loose in the cut-out (`gap` at
// the front and each side), so it can't lean forward or sideways, but
// nothing is fixed to it.
//
// The shelf goes on the bricks BETWEEN two gate bands: `shelf_t` has to be
// lower than the bricks left free between them. It doesn't touch the gates,
// so they pull out as before. Once the gates above a shelf are out, the
// sections lift straight up through it.
//
// It is wood like the fireplace's mantel: the front is a live edge wandering
// in by up to live_a, grain lines are cut in the top, bending round knots
// with a dimple at each heart, and V grain grooves with 45° roofs run along
// the front and both ends. `-D seed=N` gives each shelf its own grain.
//
// Prints lying down, top up, as it sits on the wall, the rails standing.

include <../../lib/chimney.scad>

/* [Shelf] */
shelf_t = 7;        // slab thickness, up the chimney
front   = 19;       // how far the slab reaches in front of the cut-out (half
                    //   of what the mantel does in front of the chimney, 38)
rail_h  = 24;       // height of the taped faces, from the slab's underside
rail_t  = shelf_t;  // thickness of the rails that make them: as thick as
                    //   the slab (3 printed too easy to break off it)
side    = 19;       // how far it reaches out at each side: the taped width
gap     = 0.5;      // cut-out to the bricks, at the front and each side
tape_t  = 0;        // sets the shelf's back this far in front of the wall
                    //   plane, for thick tape. Never more than the tape
                    //   really is, or the shelf presses on the chimney.

/* [Wood] */
wood    = true;     // a live-edge wooden slab; false: a plain one
seed    = 1;        // this shelf's grain and knots
live_a  = 1.5;      // how far the live front edge wanders in
grain_w = 0.8;      // width of a grain line on the top
grain_d = 0.4;      // depth of every grain groove
grain_p = 4;        // top grain lines' spacing, front to back (a knot
                    //   squeezes neighbours to 0.4 x this, centre to centre)
// grain lines along the front and both ends, above the underside
grain_z = [1.8, 4.3];
rail_p  = 2.5;      // grain lines' spacing up the rails' fronts
knot_r  = [3, 2.6, 3.2];    // knots: in the front, the left and the right run
edge_clear = 1.2;   // top grain kept this far off the cut-out

// the bricks left free between two gate bands (gate.scad: band_h = 16)
gate_band_h = 16;
free_h = ch_h - gate_band_h;
assert(shelf_t <= free_h - 2, "shelf too thick to sit between two gate bands");
assert(min(grain_z) - 0.5 - grain_d >= 0.8, "edge grain too near the bed");
assert(max(grain_z) + 0.5 + grain_d <= shelf_t - 1.2, "edge grain too near the top");
assert(live_a < front / 4, "live edge eats the front");
assert(tape_t >= 0);
assert(rail_h >= shelf_t && rail_t - grain_d >= 1.2);

cx = ch_w / 2 + gap;                // the cut-out's sides, at x = ±cx
mx = cx + side;                     // the slab's ends, at x = ±mx
y0 = -gap - front;                  // its straight front
yb = ch_d - tape_t;                 // its back, the taped faces

rnd = rands(0, 1, 12, seed * 13 + 5);
ph  = rnd[0] * 360;

// ---- Wood ----------------------------------------------------------------

// how far the live edge sits in from the straight front, at x
function live(x) = !wood ? 0 :
    live_a * (0.5 + 0.3 * sin(x * 360 / 53 + ph) + 0.2 * sin(x * 360 / 23 + 2 * ph));
function front_y(x) = y0 + live(x);

// top grain lines' y before they wave, kept clear of the front and the back
grain_y = [for (y = [y0 + live_a + 2.5 : grain_p : yb - rail_t - 2.5]) y];

// A knot sits midway between two grain lines, the nearest pair to `y`.
function between(y) = grain_y[0] + (floor((y - grain_y[0]) / grain_p) + 0.5) * grain_p;
knots = [
    [(rnd[1] < 0.5 ? -1 : 1) * (12 + rnd[2] * 40), between(y0 + front / 2), knot_r[0]],
    [-(cx + side / 2 + (rnd[3] - 0.5) * 6), between(8 + rnd[4] * (yb - 24)), knot_r[1]],
    [  cx + side / 2 + (rnd[5] - 0.5) * 6,  between(8 + rnd[6] * (yb - 24)), knot_r[2]]];

// How far the knots push a grain line of nominal y aside, at x: most at the
// knot, less further along and for lines that pass further off.
function knot_push(yn, x) =
    let(p = [for (k = knots)
        let(dy = yn - k[1], s = dy >= 0 ? 1 : -1)
        s * 1.4 * k[2] * exp(-pow((x - k[0]) / (3 * k[2]), 2))
                       * exp(-pow(dy / (2 * k[2]), 2))])
    p * [for (k = knots) 1];
function grain_line(yn, x) =
    yn + 0.8 * sin(x * 360 / 97 + ph + yn * 2) + 0.5 * sin(x * 360 / 41 + yn * 1.5)
       + knot_push(yn, x);

xs = [for (i = [0 : ceil(2 * mx) + 2]) -mx - 1 + i * (2 * mx + 2) / (ceil(2 * mx) + 2)];
xi = [for (x = xs) if (abs(x) < mx - 1) x];     // stations inside the ends

// The slab's outline grown by -o: live front, straight ends and back.
module outline(o = 0)
    polygon(concat([[mx - o, yb - o], [-mx + o, yb - o]],
                   [for (x = o == 0 ? xs : xi) [max(-mx, min(mx, x)), front_y(x) + o]]));

// The cut-out the chimney stands in, open at the back, grown by o.
module cutout(o = 0)
    translate([-cx - o, -gap - o]) square([2 * (cx + o), yb + gap + o + 1]);

// The grain on the top, in plan: the lines and the knots' hearts, kept off
// the edges and the cut-out.
module top_grain_2d() difference() {
    intersection() {
        union() {
            for (yn = grain_y)
                polygon(concat(
                    [for (x = xs) [x, grain_line(yn, x) + grain_w / 2]],
                    [for (j = [len(xs) - 1 : -1 : 0]) [xs[j], grain_line(yn, xs[j]) - grain_w / 2]]));
            for (k = knots) translate([k[0], k[1]]) scale([1.6, 1]) circle(k[2] * 0.45);
        }
        outline(1);
        // and off the rails
        translate([-mx, y0 - 1]) square([2 * mx, yb - rail_t - 1 - y0 + 1]);
    }
    cutout(edge_clear);
}

// A grain line at height zg on the live front, as a V groove: its apex
// grain_d in from the face, both sides at 45°.
module front_groove(zg)
    sweep([for (x = xs) let(yf = front_y(x), z = front_z(zg, x))
        [[x, yf - 1, z + grain_d + 1], [x, yf - 1, z - grain_d - 1], [x, yf + grain_d, z]]]);

// The same on an end of the slab, `sx` = -1 or 1, running front to back.
// It starts at the height the front line turns the corner at, so the two
// meet there and leave no sliver between them.
function front_z(zg, x) = zg + 0.5 * sin(x * 360 / 61 + ph + zg * 50);
function end_wave(zg, sx, y) = 0.5 * sin(y * 360 / 47 + zg * 80 + sx * 90 + ph);
module end_groove(zg, sx) {
    ys = [for (y = [y0 - 1 : 1 : yb + 1]) y];
    yc = front_y(sx * mx);
    sweep([for (y = ys)
        let(z = front_z(zg, sx * mx) + (y <= yc ? 0 : end_wave(zg, sx, y) - end_wave(zg, sx, yc)))
        [[sx * (mx + 1), y, z + sx * (grain_d + 1)], [sx * (mx + 1), y, z - sx * (grain_d + 1)],
         [sx * (mx - grain_d), y, z]]]);
}

// Grain lines up a rail's front, above the slab: V grooves like the edges'.
rail_z = [for (z = [shelf_t + 2.3 : rail_p : rail_h - 1.7]) z];
module rail_grain(sx) {
    rx = [for (x = [cx - 1 : 1 : mx + 1]) sx > 0 ? x : x - mx - cx];
    yr = yb - rail_t;
    for (zg = rail_z)
        sweep([for (x = rx) let(z = zg + 0.5 * sin(x * 360 / 61 + ph + zg * 50 + sx * 40))
            [[x, yr - 1, z + grain_d + 1], [x, yr - 1, z - grain_d - 1], [x, yr + grain_d, z]]]);
}

// A rail, standing on the slab against the wall beside the cut-out.
module rail(sx)
    difference() {
        translate([sx > 0 ? cx : -mx, yb - rail_t, 0]) cube([side, rail_t, rail_h]);
        if (wood) rail_grain(sx);
    }

module wood_grain() {
    translate([0, 0, shelf_t - grain_d]) linear_extrude(grain_d + 1) top_grain_2d();
    for (zg = grain_z) {
        front_groove(zg);
        for (sx = [-1, 1]) end_groove(zg, sx);
    }
}

// In the chimney's frame: front face of the bricks at y = 0, the wall at
// y = ch_d, the shelf's underside at z = 0.
module shelf() {
    difference() {
        linear_extrude(shelf_t) difference() {
            outline();
            cutout();
        }
        if (wood) wood_grain();
    }
    if (rail_h > shelf_t) for (sx = [-1, 1]) rail(sx);
}

shelf();
