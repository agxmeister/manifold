// Door hook: a live-edge wooden plaque with a twig growing out of a knot.
// The twig is the hook, leaves sit round its base. The back is flat and is
// stuck to the door with double-sided tape.
//
// Modelled as printed: back on the bed (z = 0), +y is up on the door, +z
// points away from the door.

/* [Plaque] */
plaque_w = 56;        // width of the plaque
plaque_h = 90;        // height of the plaque
plaque_t = 6;         // thickness
plaque_square = 4.5;  // superellipse exponent: 2 = oval, higher = squarer
edge_wave = 1.3;      // how far the live edge wanders
edge_round = 2.2;     // rounding of the front edge

/* [Grain] */
grain_pitch = 3.6;    // spacing of the grain lines
grain_w = 1.2;        // width of a line
grain_d = 0.6;        // depth of a line

/* [Twig (the hook)] */
twig_y = -12;         // where it grows out of the plaque
twig_reach = 25;      // how far it stands out from the plaque's face
twig_r = 5.5;         // radius at the root
twig_tip_r = 4.2;     // radius at the tip
lean_root = 0.15;     // upward lean at the root, as rise / reach
lean_tip = 0.88;      // upward lean at the tip; keep below 1 (45 deg)
flare = 4;            // extra radius where the root meets the plaque

/* [Leaves] */
// [direction from +y (deg, + = left), length, width, sideways bend,
//  height over the plaque's face at the stem, same at the tip]
leaves = [
    [ 38, 44, 20,  5, 2.4, 0.6],
    [-33, 50, 22, -6, 2.4, 0.6],
    [104, 29, 15,  4, 2.0, 0.4],
];
leaf_start = 5;       // distance of a leaf's stem end from the twig's axis
veins = 6;            // side veins along a leaf
vein_d = 0.7;         // depth of the veins
leaf_edge = 1.2;      // thickness of a leaf's edge
leaf_under = 4;       // how far a leaf's sides lean in towards the bed, so its
                      // edge looks thin (keep under plaque_t - leaf_edge: 45 deg)

/* [Colour] */
// false: one solid, one colour. true: two top-level solids that together are
// exactly the same hook, green leaves and brown wood, for a multicolour 3MF.
accent = false;
wood_color = "saddlebrown";
leaf_color = "forestgreen";
leaf_color_z = 4.4;   // the leaves are green from here up. Below it they are
                      // wood, which saves filament changes. Keep it on a
                      // layer boundary and under the leaves' edges.

/* [Quality] */
step = 0.32;          // mesh step of the plaque and the leaves

// ---------------------------------------------------------------- meshes

function flat(l) = [for (a = l) for (b = a) b];
function sq(x) = x * x;

// Solid between a stack of closed rings (all with the same point count),
// capped flat at both ends. Rings run counter-clockwise, bottom to top.
module skin(rings) {
    n = len(rings[0]);
    m = len(rings);
    polyhedron(
        points = flat(rings),
        faces = concat(
            [[for (i = [0 : n - 1]) i]],
            [[for (i = [n - 1 : -1 : 0]) (m - 1) * n + i]],
            [for (k = [0 : m - 2], i = [0 : n - 1])
                let (a = k * n + i, b = k * n + (i + 1) % n)
                each [[a, a + n, b], [b, a + n, b + n]]]),
        convexity = 10);
}

// Solid between a grid of top points and a matching grid of bottom points.
// Its side drops straight down by `lip` before it heads for the bottom grid.
module slab(grid, under, lip) {
    nu = len(grid);
    nv = len(grid[0]);
    top = flat(grid);
    o = nu * nv;
    function id(i, j) = i * nv + j;
    rim = concat(
        [for (j = [0 : nv - 1]) id(0, j)],
        [for (i = [1 : nu - 1]) id(i, nv - 1)],
        [for (j = [nv - 2 : -1 : 0]) id(nu - 1, j)],
        [for (i = [nu - 2 : -1 : 1]) id(i, 0)]);
    polyhedron(
        points = concat(top, flat(under), [for (i = rim) top[i] - [0, 0, lip]]),
        faces = concat(
            [for (i = [0 : nu - 2], j = [0 : nv - 2])
                let (a = id(i, j), b = id(i, j + 1), c = id(i + 1, j), d = id(i + 1, j + 1))
                each [[a, c, b], [b, c, d],
                      [o + a, o + b, o + c], [o + b, o + d, o + c]]],
            [for (k = [0 : len(rim) - 1])
                let (k2 = (k + 1) % len(rim), a = rim[k], b = rim[k2],
                     c = 2 * o + k, d = 2 * o + k2)
                each [[a, b, d], [a, d, c], [c, d, o + b], [c, o + b, o + a]]]),
        convexity = 10);
}

// ---------------------------------------------------------------- plaque

// The live edge: a squarish superellipse whose sides wander.
function edge(a) =
    let (c = cos(a), s = sin(a),
         r = pow(pow(abs(c) / (plaque_w / 2), plaque_square)
               + pow(abs(s) / (plaque_h / 2), plaque_square), -1 / plaque_square),
         y = r * s,
         side = c > 0 ? 0 : 140,
         w = edge_wave * abs(c) * (0.6 * sin(y * 5.1 + side)
                                 + 0.4 * sin(y * 11.3 + 2 * side) - 0.4))
    [(r + w) * c, (r + w) * s];

// Grain runs up the plaque and flows round knots, like water round stones.
knots = [[0, twig_y, 9], [-15, -33, 3.2], [17, 34, 2.6]];
function knot_pull(x, y, k) =
    let (dx = x - k[0], dy = y - k[1])
    dx * sq(k[2]) / max(sq(dx) + sq(dy), sq(k[2]));
function grain_at(x, y) =
    x - knot_pull(x, y, knots[0]) - knot_pull(x, y, knots[1]) - knot_pull(x, y, knots[2])
    + 0.9 * sin(y * 3.1 + x * 4) + 0.5 * sin(y * 7.7 - x * 3);
function groove(d, w) = abs(d) < w / 2 ? 0.5 + 0.5 * cos(360 * d / w) : 0;
function grain(x, y) =
    let (g = grain_at(x, y) / grain_pitch,
         line = round(g),
         // each line fades in and out along its length
         fade = 0.65 + 0.35 * sin(y * 4.3 + line * 97))
    grain_d * fade * groove((g - line) * grain_pitch, grain_w);

module plaque() {
    n = round(2 * (plaque_w + plaque_h) / step);
    m = round(plaque_h / 2 / step);
    rim = [for (i = [0 : n - 1]) edge(360 * i / n)];
    function lift(p, rho) =
        let (d = min((1 - rho) * norm(p), edge_round))
        plaque_t - grain(p[0] * rho, p[1] * rho)
        - (edge_round - sqrt(sq(edge_round) - sq(edge_round - d)));
    skin(concat(
        [[for (p = rim) [p[0], p[1], 0]]],
        [for (k = [m : -1 : 1])
            let (rho = k / m)
            [for (p = rim) [p[0] * rho, p[1] * rho, lift(p, rho)]]]));
}

// ------------------------------------------------------------------ twig

// A twig leaning towards +y. Its sections are level, so no layer steps out
// further than the lean itself.
module twig(reach, r0, r1, s0, s1, foot, sink) {
    n = 72;
    end = 1.6;    // rounding of the tip
    zs = concat([-sink], [for (z = [0 : 0.5 : reach - end - 0.01]) z],
                [for (a = [0 : 15 : 75]) reach - end + end * sin(a)], [reach]);
    skin([for (z = zs)
        let (t = max(z, 0) / reach,
             s = s0 + (s1 - s0) * sqrt(t),
             cy = reach * (s0 * t + (s1 - s0) * 2 / 3 * pow(t, 1.5)),
             k = max(0, z - (reach - end)) / end,
             r = r0 + (r1 - r0) * t + foot * exp(-max(z, 0) / 2.5)
                 - end * (1 - sqrt(max(0, 1 - k * k))),
             wob = 0.35 * sin(z * 24) * min(1, t * 4))
        [for (i = [0 : n - 1])
            let (a = 360 * i / n,
                 bark = 1 + 0.035 * sin(5 * a + z * 5) + 0.025 * sin(8 * a - z * 7))
            [wob + r * bark * cos(a),
             cy + r * bark * sqrt(1 + s * s) * sin(a),
             z]]]);
}

// ---------------------------------------------------------------- leaves

module leaf(len, w, bend, z0, z1) {
    nu = round(len / step);
    nv = 2 * round(w / 2 / step);
    function half(u) = 0.5 + (w / 2 - 0.5) * pow(max(0, sin(180 * pow(u, 0.8))), 0.9);
    function mid(u) = -bend * u * u;
    function top(u, v) =
        let (av = abs(v), h = half(u),
             q = u * veins - 0.9 * av * h / (w / 2),
             body = min(1, h / 3),
             // puffed between the veins, folded along the midrib
             puff = vein_d * (sqrt(abs(sin(180 * q))) - 1) * min(1, av * 4) * body,
             rib = -1.0 * body * groove(v * h, 1.6),
             fall = 1.0 * av * av * body)
        [mid(u) + v * h, u * len,
         plaque_t + z0 + (z1 - z0) * u + body * 0.9 + puff + rib - fall];
    // On the bed the leaf is a smaller copy of itself. It never gets narrower
    // than a 1.6 mm keel, except where the leaf itself is.
    function under(u, v) =
        let (h = half(u), b = max(h - leaf_under, min(h, 0.8)),
             y = u * (len - leaf_under))
        [mid(y / len) + v * b, y, 0];
    slab([for (i = [0 : nu]) [for (j = [0 : nv]) top(i / nu, 2 * j / nv - 1)]],
         [for (i = [0 : nu]) [for (j = [0 : nv]) under(i / nu, 2 * j / nv - 1)]],
         leaf_edge);
}

// -------------------------------------------------------------- assembly

module leaves() {
    translate([0, twig_y, 0])
        for (l = leaves)
            rotate(l[0]) translate([0, leaf_start, 0])
                leaf(l[1], l[2], l[3], l[4], l[5]);
}

module twigs() {
    translate([0, twig_y, 0]) {
        translate([0, 0, plaque_t])
            twig(twig_reach, twig_r, twig_tip_r, lean_root, lean_tip, flare, 3);
        // a short cut side shoot
        translate([0, 3, plaque_t + 9]) rotate(-62)
            twig(10.5, 3.2, 2.5, 0.75, 0.9, 0, 0);
    }
}

module hook() {
    plaque();
    leaves();
    twigs();
}

// What is green: the leaves' upper part, without the twig, so the twig stays
// one piece of wood with the plaque.
module green() {
    difference() {
        leaves();
        twigs();
        translate([-200, -200, -1]) cube([400, 400, leaf_color_z + 1]);
    }
}

if (accent) {
    color(wood_color) difference() { hook(); green(); }
    color(leaf_color) green();
} else
    hook();
