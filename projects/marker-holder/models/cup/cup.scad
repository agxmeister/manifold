// Marker holder: a cup woven from twigs. Upright stakes, one twig per row
// passing in front of one stake and behind the next, and a twisted rope of
// twigs as the foot and as the rim. The weave shows inside as well.
//
// The wall is one mesh: an outer and an inner radius for every angle and
// height, each the outermost (innermost) of the twigs there. A thin core
// closes the gaps between the twigs. Printed as it stands, no supports.

/* [Cup] */
height = 100;         // up to the middle of the rim's crest, about
inner_d = 76;         // clear width inside, at the bottom
flare = 3;            // how much the radius grows towards the rim
floor_t = 2.4;        // thickness of the floor
core_t = 1.6;         // wall between the twigs; the thinnest wall there is

/* [Weave] */
stakes = 18;          // upright twigs; must be even
stake_r = 2.2;        // their radius
rows = 15;            // woven rows
twig_t = 1.7;         // half thickness of a woven twig
weave = 1.9;          // how far it swings out and in round the stakes

/* [Rope foot and rim] */
rope_strands = 3;     // twigs in the rope
strand_r = 2.5;       // radius of one
rope_r = 2;           // distance of the strands from the rope's middle
rope_turns = 9;       // twists all the way round

/* [Natural look] */
wobble = 0.45;        // how far a row strays up and down
taper = 0.22;         // a twig is this much thicker at its butt, thinner at its tip
knots = 3;            // knots on a twig
knot_h = 0.55;        // height of a knot
seed = 11;            // another number gives other twigs

/* [Wood grain] */
grain_d = 0.45;       // depth of the grain lines; 0 = smooth twigs
grain_pitch = 1.6;    // distance between them
grain_wander = 0.5;   // how far they stray sideways

/* [Quality] */
max_slope = 0.95;     // steepest overhang, sideways / up (1 = 45 deg)
step_a = 0.42;        // mesh step round the cup
step_z = 0.25;        // mesh step upwards

// --------------------------------------------------------------- derived

assert(stakes % 2 == 0, "stakes must be even, or the weave does not close");

core = core_t / 2;
// radius of the wall's middle at the bottom; the weave reaches inwards most
mid_r = inner_d / 2 + max(weave + twig_t * (1 + taper), rope_r + strand_r);
foot_z = 2.6;                                   // middle of the foot rope
rim_z = height - rope_r - strand_r;             // middle of the rim rope
weave_lo = foot_z + 2.6;                        // the rows run from here
weave_hi = rim_z - 2.6;                         // to here
row_h = (weave_hi - weave_lo) / rows;

na = round(2 * PI * mid_r / step_a);
nz = round(height / step_z);

function wall_r(z) = mid_r + flare * z / height;

// ---------------------------------------------------------------- random

rnd_phase = rands(0, 360, rows + 1, seed);
rnd_waves = rands(2, 6, rows + 1, seed + 1);
rnd_end   = rands(0, stakes, rows, seed + 2);
rnd_knot  = rands(0, 360, rows * max(knots, 1), seed + 3);
rnd_stake = rands(0, 360, stakes, seed + 4);

function angle_gap(a, b) = let (d = (a - b) % 360)
    d > 180 ? d - 360 : d < -180 ? d + 360 : d;

// ----------------------------------------------------------------- grain

// Depth of the grain at a point of a twig's skin: v mm across the twig, x mm
// along it; salt makes twigs differ; eye = mm along the twig to the nearest
// knot. The lines wander, fade in and out, and run in rings round a knot.
// (x only enters in multiples of 3 deg / mm, see rope_x.)
function grain(v, x, salt, eye = 100) = grain_d == 0 ? 0 :
    let (far = sqrt(eye * eye / 3 + v * v),
         near = exp(-pow(far / 1.9, 4)),
         flow = v + grain_wander * (0.6 * sin(9 * x + salt)
                                    + 0.4 * sin(21 * x + 2 * salt)),
         q = (flow * (1 - near) + far * near) / grain_pitch + 0.5,
         n = round(q),
         fade = max(near, min(1, 0.75 + 0.6 * sin(12 * x + 137 * n + 3 * salt))))
    grain_d * fade * pow(cos(180 * (q - n)), 4);

// mm round the cup for the ropes, stretched so that the grain closes on itself
function rope_x(a) = a * round(PI / 60 * mid_r) / 3;

// ----------------------------------------------------------------- twigs

// height of the border under row i; the first and the last are level
function border(i, a) = weave_lo + i * row_h
    + (i <= 0 || i >= rows ? 0
       : wobble * sin(floor(rnd_waves[i]) * a + rnd_phase[i]));

// Every twig ends where the next butt begins, beside a stake: 0 .. 1 along it.
function twig_pos(i, a) =
    let (from = (floor(rnd_end[i]) + 0.72) * 360 / stakes)
    ((a - from) % 360 + 360) % 360 / 360;

function twig_half(i, a) =
    let (t = twig_pos(i, a))
    twig_t * (1 + taper * (1 - 2 * t))
    + (knots == 0 ? 0 : knot_h * max([for (k = [0 : knots - 1])
        let (x = angle_gap(a, rnd_knot[i * knots + k]) * PI / 180 * mid_r / 1.6)
        exp(-x * x)]));

function knot_gap(i, a) = knots == 0 ? 100 : min([for (k = [0 : knots - 1])
    abs(angle_gap(a, rnd_knot[i * knots + k])) * PI / 180 * mid_r]);

// [middle's offset, half thickness, bottom, top, mm along the twig, mm to the
//  nearest knot, salt] of row i at angle a
function twig(i, a) = [
    weave * (i % 2 == 0 ? 1 : -1) * cos(stakes / 2 * a),
    twig_half(i, a), border(i, a), border(i + 1, a),
    twig_pos(i, a) * 2 * PI * mid_r, knot_gap(i, a), 77 * i + rnd_phase[i]];

function twig_bulge(t, z) =
    let (u = (2 * z - t[2] - t[3]) / (t[3] - t[2]))
    t[1] * sqrt(max(0, 1 - u * u))
    // 3.1 = about the way over the skin from the crest to the edge
    - grain(asin(max(-1, min(1, u))) / 90 * 3.1, t[4], t[6], t[5]);

// [middle's offset sideways, middle's height] of the strands of a rope
function rope(zc, a, dir) = [for (s = [0 : rope_strands - 1])
    let (p = dir * rope_turns * a + s * 360 / rope_strands)
    [rope_r * cos(p), zc + rope_r * sin(p)]];

function rope_hits(ro, z, a) = [for (n = [0 : len(ro) - 1])
    let (d = z - ro[n][1]) if (abs(d) < strand_r)
    [ro[n][0], sqrt(strand_r * strand_r - d * d)
        - grain(asin(d / strand_r) * PI / 180 * strand_r, rope_x(a), 100 * n)]];

// ------------------------------------------------------------- one column

// Cut undersides back to max_slope, going up from the bed.
function limit(v) = [
    for (i = 0, o = v[0][1], n = v[0][2]; i < len(v);
         i = i + 1,
         o = i < len(v) ? min(v[i][1], o + max_slope * (v[i][0] - v[i-1][0])) : 0,
         n = i < len(v) ? max(v[i][2], n - max_slope * (v[i][0] - v[i-1][0])) : 0)
        [v[i][0], o, n]];

function column(a) =
    let (tw = [for (i = [0 : rows - 1]) twig(i, a)],
         foot = rope(foot_z, a, 1),
         rim = rope(rim_z, a, 1),
         top = max([for (s = rim) s[1]]) + strand_r,
         k = round(a * stakes / 360) % stakes,
         gap = angle_gap(a, k * 360 / stakes) * PI / 180 * mid_r,
         split = rim_z - 4)
    limit([for (j = [0 : nz])
        let (z0 = j * height / nz,
             // the last stretch follows the rope's crest
             z = z0 < split ? z0
                 : split + (z0 - split) / (height - split) * (top - split),
             r = wall_r(z),
             lean = gap + 0.35 * sin(z * 5 + rnd_stake[k]),
             st = z < weave_lo - 2 || z > weave_hi + 2 ? 0
                 : sqrt(max(0, stake_r * stake_r - lean * lean))
                   - grain(asin(max(-1, min(1, lean / stake_r)))
                           * PI / 180 * stake_r, z, rnd_stake[k]),
             i = floor((z - weave_lo) / row_h),
             hits = concat(
                 [[0, max(core, st)]],
                 [for (n = [max(0, i - 1) : 1 : min(rows - 1, i + 1)])
                     if (z >= tw[n][2] && z <= tw[n][3])
                         [tw[n][0], twig_bulge(tw[n], z)]],
                 rope_hits(foot, z, a), rope_hits(rim, z, a)))
        [z, r + max([for (h = hits) h[0] + h[1]]),
            r + min([for (h = hits) h[0] - h[1]])]]);

// ------------------------------------------------------------------ mesh

module wall() {
    cols = [for (n = [0 : na - 1]) column(n * 360 / na)];
    m = nz + 1;
    pts = [for (n = [0 : na - 1]) let (c = cos(n * 360 / na), s = sin(n * 360 / na))
           each concat([for (p = cols[n]) [p[1] * c, p[1] * s, p[0]]],
                       [for (p = cols[n]) [p[2] * c, p[2] * s, p[0]]])];
    function o(n, j) = (n % na) * 2 * m + j;
    function q(n, j) = o(n, j) + m;
    faces = [for (n = [0 : na - 1]) each concat(
        [for (j = [0 : nz - 1]) each [
            [o(n, j), o(n, j + 1), o(n + 1, j + 1)],
            [o(n, j), o(n + 1, j + 1), o(n + 1, j)],
            [q(n, j), q(n + 1, j + 1), q(n, j + 1)],
            [q(n, j), q(n + 1, j), q(n + 1, j + 1)]]],
        [[o(n, nz), q(n, nz), q(n + 1, nz)], [o(n, nz), q(n + 1, nz), o(n + 1, nz)],
         [o(n, 0), q(n + 1, 0), q(n, 0)], [o(n, 0), o(n + 1, 0), q(n + 1, 0)]])];
    polyhedron(pts, faces, convexity = 12);
}

color("peru") union() {
    wall();
    cylinder(r = mid_r, h = floor_t, $fn = na);   // ends inside the wall
}
