// Marker holder, tapered version: narrow at the bottom, wide at the top, of
// upright twigs set close together, no two alike. Every twig has its own
// thickness, bends, knots and buds. At a few levels neighbours cross, each
// pair at its own height and with either twig in front; some pairs miss each
// other. A twisted rope is the foot and the rim.
//
// Prints standing, no supports: the rope only bridges the gaps between twigs.

use <../../lib/tube.scad>

/* [Cup] */
height = 100;         // total height, about
bottom_d = 58;        // clear width inside at the bottom
top_d = 80;           // clear width inside at the top
floor_t = 3;          // thickness of the floor

/* [Twigs] */
twigs = 36;           // must be even, and a multiple of rope_strands
twig_r_min = 1.8;     // radius of the thinnest twig
twig_r_max = 2.5;     // and of the thickest
levels = 3;           // crossings up each twig
depth = 1.2;          // swing outwards / inwards at a crossing. Keep it below
                      // twig_r_min, or thin twigs do not fuse where they cross

/* [Unevenness] */
miss = 0.18;          // share of the crossings where the twigs miss each
                      // other; a twig never misses twice in a row
level_jitter = 5.5;   // how far a crossing strays up or down
side_jitter = 0.2;    // how far twigs stray from even spacing, in spacings
bend = 0.75;          // size of a twig's own small bends
taper = 0.14;         // thicker at the butt, thinner at the tip
knots = 3;            // knots on a twig
knot_h = 0.6;         // height of the biggest knot
bud_h = 1.1;          // height of the biggest bud, a stub on the outside
seed = 7;             // another number gives another cup

/* [Rope foot and rim] */
rope_strands = 3;     // twigs in the rope
strand_r = 2.3;       // radius of one
rope_r = 1.8;         // distance of the strands from the rope's middle
strand_uneven = 0.1;  // how much a strand's thickness changes

/* [Quality] */
sides = 24;           // sides of a twig
step_z = 0.6;         // mesh step along a twig

// --------------------------------------------------------------- derived

assert(twigs % 2 == 0, "twigs must be even, or the crossings do not pair up");
assert(twigs % rope_strands == 0, "the rim's strands must dip onto the twigs");
assert(depth < twig_r_min, "thin twigs would not fuse at a crossing");

rope_half = rope_r + strand_r * (1 + strand_uneven);
foot_z = 2.4;                                   // middle of the foot rope
rim_z = height - rope_half;                     // middle of the rim rope
lo = foot_z + 2;                                // the twigs stray from here
hi = rim_z - rope_r - 1;                        // to here
// the wall's middle, from the clear widths; the rope reaches inwards most
function mid_r(z) = rope_half + (bottom_d + (top_d - bottom_d) * z / height) / 2;
function pitch(z) = 2 * PI * mid_r(z) / twigs;
step = 360 / twigs;

echo(mean_gap_bottom = pitch(foot_z) - twig_r_min - twig_r_max,
     mean_gap_top = pitch(rim_z) - twig_r_min - twig_r_max);

// ---------------------------------------------------------------- random

function rnd(n, s, a = 0, b = 1) = rands(a, b, n, seed * 100 + s);

pairs = twigs * levels;                         // more than needed, simpler
r_twig  = rnd(twigs, 1, twig_r_min, twig_r_max);
r_foot  = rnd(twigs, 2, -side_jitter, side_jitter);
r_rim   = rnd(twigs, 3, -side_jitter, side_jitter);
r_level = rnd(pairs, 4, -1, 1);
r_side  = rnd(pairs, 5, -side_jitter, side_jitter);
r_front = rnd(pairs, 6);
r_miss  = rnd(pairs, 7);
r_wave  = rnd(twigs * 8, 8, 0, 360);
r_freq  = rnd(twigs * 4, 9, 0.8, 1.3);
r_knot  = rnd(twigs * max(knots, 1), 10, 0.06, 0.94);
r_size  = rnd(twigs * max(knots, 1), 11, 0.3, 1);
r_bud   = rnd(twigs * 3, 12);

// ----------------------------------------------------------------- paths

// The twig on the left of the pair that twig k belongs to at level j.
function pair_of(k, j) = (k + j) % 2 == 0 ? k : (k + twigs - 1) % twigs;

// Does twig k miss its neighbour at level j? Never twice in a row: a twig
// held by nothing for most of its height sways and shifts while it prints.
function missed(k, j) = j < 0 ? false :
    let (first = pair_of(k, j))
    r_miss[first * levels + j] < miss
    && !missed(first, j - 1) && !missed((first + 1) % twigs, j - 1);

// Points a twig passes: [height, sideways in spacings, outwards].
// At level j twig k meets its right or its left neighbour, in turn.
function stop(k, j) =
    let (right = (k + j) % 2 == 0,
         q = pair_of(k, j) * levels + j,
         z = lo + (hi - lo) * (j + 0.5) / levels + level_jitter * r_level[q],
         front = (r_front[q] < 0.5) == right ? 1 : -1)
    missed(k, j)
        ? [z, (right ? 0.12 : -0.12) + r_side[q] / 2, front * depth / 2]
        : [z, (right ? 0.5 : -0.5) + r_side[q], front * depth];

function stops(k) = concat([[lo, r_foot[k], 0]],
                           [for (j = [0 : levels - 1]) stop(k, j)],
                           [[hi, r_rim[k], 0]]);

// smooth way from stop to stop
function along(s, z) = z <= lo ? s[0] : z >= hi ? s[len(s) - 1] :
    let (i = max([for (n = [0 : len(s) - 2]) if (z >= s[n][0]) n]),
         t = (1 - cos(180 * (z - s[i][0]) / (s[i + 1][0] - s[i][0]))) / 2)
    s[i] + (s[i + 1] - s[i]) * t;

// a twig's own bends, w = 0 sideways, 1 outwards
function bends(k, w, t) = sin(180 * t) * (
      0.6 * sin(360 * 2.2 * r_freq[k * 4 + w] * t + r_wave[k * 8 + w])
    + 0.4 * sin(360 * 4.5 * r_freq[k * 4 + 2 + w] * t + r_wave[k * 8 + 2 + w]));

// middle line of twig k at height z: [angle, radius, the twig's own radius]
function middle(k, s, z) =
    let (t = max(0, min(1, (z - lo) / (hi - lo))),
         up = k % 2 == 0 ? 1 : -1,              // which end is the butt
         p = along(s, z))
    [(k + p[1]) * step + bend * bends(k, 0, t) / mid_r(z) * 180 / PI,
     mid_r(z) + p[2] + 0.4 * bend * bends(k, 1, t),
     r_twig[k] * (1 + up * taper * (1 - 2 * t)
         + 0.06 * sin(900 * t + r_wave[k * 8 + 4]))
     + (knots == 0 ? 0 : max([for (q = [0 : knots - 1])
         knot_h * r_size[k * knots + q]
         * exp(-pow((z - lo - r_knot[k * knots + q] * (hi - lo)) / 1.5, 2))]))];

module twig(k) {
    n = round(rim_z / step_z);
    s = stops(k);
    bud_z = lo + (0.12 + 0.76 * r_bud[k * 3]) * (hi - lo);
    bud_a = 140 * (r_bud[k * 3 + 1] - 0.5);     // looks outwards, more or less
    bud = bud_h * max(0, 1.5 * r_bud[k * 3 + 2] - 0.5);   // a third have none
    tube([for (i = [0 : n])
        let (z = i * rim_z / n,
             t = max(0, min(1, (z - lo) / (hi - lo))),
             m = middle(k, s, z), a = m[0], r = m[1], w = m[2],
             b_z = bud * exp(-pow((z - bud_z) / 1.6, 2)))
        [for (j = [0 : sides - 1]) let (b = j * 360 / sides,
             // uneven all round, turning slowly along the twig
             v = w * (1 + 0.07 * sin(2 * b + r_wave[k * 8 + 5] + 300 * t)
                        + 0.04 * sin(3 * b + r_wave[k * 8 + 6] - 500 * t))
                 + b_z * exp((cos(b - bud_a) - 1) * 5))
            [r * cos(a) + v * cos(a + b), r * sin(a) + v * sin(a + b), z]]], false);
}

module rope(zc, salt) {
    n = twigs * 12;
    turns = twigs / rope_strands;
    ph = rnd(rope_strands * 2, salt, 0, 360);
    for (s = [0 : rope_strands - 1])
        tube([for (i = [0 : n - 1])
            let (a = i * 360 / n,
                 p = turns * a + 270 + s * 360 / rope_strands,
                 r = mid_r(zc) + rope_r * cos(p), z = zc + rope_r * sin(p),
                 v = strand_r * (1 + strand_uneven * (0.6 * sin(5 * a + ph[2 * s])
                                              + 0.4 * sin(13 * a + ph[2 * s + 1]))))
            [for (j = [0 : sides - 1]) let (b = -j * 360 / sides,
                 q = r + v * cos(b))
                [q * cos(a), q * sin(a), z + v * sin(b)]]], true);
}

// The room the rim may fill: narrow where it lands on the twigs, wider
// upwards, so the rope does not hang out past the twigs in the air.
module rim_room() {
    tall = 2 * rope_half + 1;
    translate([0, 0, rim_z - rope_half])
        rotate_extrude($fn = twigs * 12)
            translate([mid_r(rim_z), 0])
                polygon([[-1.6, 0], [1.6, 0], [1.6 + tall, tall], [-1.6 - tall, tall]]);
}

// -------------------------------------------------------------- assembly

color("peru") union() {
    intersection() {
        rope(foot_z, 20);
        cylinder(r = top_d, h = height);
    }
    intersection() {
        rope(rim_z, 21);
        rim_room();
    }
    for (k = [0 : twigs - 1]) twig(k);
    cylinder(r = mid_r(0), h = floor_t, $fn = 180);
}
