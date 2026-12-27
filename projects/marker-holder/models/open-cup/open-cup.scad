// Marker holder, open version: only upright twigs, with empty space between
// them. Each twig swings to its left and right neighbour in turn and crosses
// it, once in front and once behind, so the twigs hold each other. A twisted
// rope is the foot and the rim.
//
// Prints standing, no supports: the twigs lean 22 degrees at most, and
// the rim's strands dip onto the twigs, so the rope only has to bridge the
// 6.5 mm between two twigs.

use <../../lib/tube.scad>

/* [Cup] */
height = 100;         // total height
inner_d = 76;         // clear width inside
floor_t = 2.4;        // thickness of the floor

/* [Twigs] */
twigs = 24;           // must be even, and a multiple of rope_strands
twig_r = 2.3;         // radius of a twig
swings = 2;           // half waves between foot and rim; each ends in a crossing
cross = 0.52;         // sideways swing, in twig spacings; 0.5 = just behind
                      // each other at the crossing, more = past each other
depth = 1.5;          // swing outwards / inwards at a crossing. Keep well below
                      // twig_r, or the twigs do not fuse where they cross

/* [Rope foot and rim] */
rope_strands = 3;     // twigs in the rope
strand_r = 2.5;       // radius of one
rope_r = 2;           // distance of the strands from the rope's middle

spread = 1;           // how fast the rim widens upwards, sideways / up
foot_w = 1.8;         // half width of the rim where it starts on a twig

/* [Natural look] */
wander = 0.5;         // how far a twig strays from its path
taper = 0.1;          // thicker at the butt, thinner at the tip
knots = 2;            // knots on a twig
knot_h = 0.45;        // height of a knot
seed = 4;             // another number gives other twigs

/* [Quality] */
sides = 28;           // sides of a twig
step_z = 0.6;         // mesh step along a twig

// --------------------------------------------------------------- derived

assert(twigs % 2 == 0, "twigs must be even, or the crossings do not pair up");
assert(twigs % rope_strands == 0, "the rim's strands must dip onto the twigs");

mid_r = inner_d / 2 + max(depth + twig_r * (1 + taper) + knot_h,
                          rope_r + strand_r);
foot_z = 2.6;                                   // middle of the foot rope
rim_z = height - rope_r - strand_r;             // middle of the rim rope
lo = foot_z + 2;                                // the twigs swing from here
hi = rim_z - rope_r - 1;                        // to here
rope_turns = twigs / rope_strands;
pitch = 2 * PI * mid_r / twigs;

echo(gap_mm = pitch - 2 * twig_r,
     lean_deg = atan(cross * pitch * 180 * swings / (hi - lo) * PI / 180));

rnd_a = rands(0, 360, twigs, seed);
rnd_b = rands(0, 360, twigs, seed + 1);
rnd_k = rands(0.08, 0.92, twigs * max(knots, 1), seed + 2);

// ----------------------------------------------------------------- tubes

module twig(k) {
    n = round((rim_z - 0) / step_z);
    side = k % 2 == 0 ? 1 : -1;
    tube([for (i = [0 : n])
        let (z = i * rim_z / n,
             t = max(0, min(1, (z - lo) / (hi - lo))),
             s = side * sin(180 * swings * t),
             calm = sin(180 * t),               // no straying at foot and rim
             a = k * 360 / twigs + (s * cross * pitch
                 + wander * calm * sin(500 * t + rnd_a[k])) / mid_r * 180 / PI,
             r = mid_r + depth * s,
             w = twig_r * (1 + taper * (1 - 2 * t))
                 + (knots == 0 ? 0 : knot_h * max([for (q = [0 : knots - 1])
                     exp(-pow((t - rnd_k[k * knots + q]) * (hi - lo) / 1.7, 2))])))
        [for (j = [0 : sides - 1]) let (b = j * 360 / sides,
             // not quite round, turning slowly along the twig
             v = w * (1 + 0.05 * sin(2 * b + rnd_b[k] + 200 * t)))
            [r * cos(a) + v * cos(b), r * sin(a) + v * sin(b), z]]], false);
}

module rope(zc) {
    n = twigs * 16;
    for (s = [0 : rope_strands - 1])
        tube([for (i = [0 : n - 1])
            let (a = i * 360 / n,
                 p = rope_turns * a + 270 + s * 360 / rope_strands,
                 r = mid_r + rope_r * cos(p), z = zc + rope_r * sin(p))
            [for (j = [0 : sides - 1]) let (b = -j * 360 / sides,
                 q = r + strand_r * cos(b))
                [q * cos(a), q * sin(a), z + strand_r * sin(b)]]], true);
}

// The room the rim may fill: narrow where it lands on the twigs, wider
// upwards, so the rope does not hang out past the twigs in the air.
module rim_room() {
    tall = 2 * (rope_r + strand_r) + 1;
    translate([0, 0, rim_z - rope_r - strand_r])
        rotate_extrude($fn = twigs * 16)
            translate([mid_r, 0])
                polygon([[-foot_w, 0], [foot_w, 0],
                         [foot_w + spread * tall, tall],
                         [-foot_w - spread * tall, tall]]);
}

// -------------------------------------------------------------- assembly

color("peru") union() {
    intersection() {
        rope(foot_z);
        cylinder(r = mid_r * 2, h = height);
    }
    intersection() {
        rope(rim_z);
        rim_room();
    }
    for (k = [0 : twigs - 1]) twig(k);
    cylinder(r = mid_r, h = floor_t, $fn = 180);
}
