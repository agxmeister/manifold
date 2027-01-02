// Marker holder, New Year version: wide at the bottom, narrower at the top, so
// it stands firmly. Fir trees with stars on their tops stand in snow drifts
// round the wall, and snowflakes are cut right through it. A twisted rope is
// the foot and the rim, as on the other cups.
//
// The outside is one mesh: a radius for every angle and height, with the
// undersides of the relief cut back to a printable slope. Every hole is
// convex (a snowflake is a group of separate slots), so no bit of the wall
// starts in the air. Prints standing, no supports.

use <../../lib/tube.scad>

/* [Size] */
size = "standard";    // [standard, big]
big = 1.3;            // how much bigger the big one is

/* [Cup, standard size; the picture grows with the cup] */
std_height = 100;     // total height
std_bottom_d = 92;    // clear width inside at the bottom
std_top_d = 76;       // clear width inside at the top, below the rim
wall_t = 2.2;         // thinnest wall, both sizes
floor_t = 2.6;        // thickness of the floor, both sizes

/* [Trees] */
// One number per tall tree: the height of its top. A small one stands
// between each two. The list sets how many there are.
tall = [77, 71, 79, 73, 75];
small = [43, 47, 40, 45, 42];
tree_z = 15;          // where the lowest branches are
tall_w = 16;          // half width of a tall tree
small_w = 11;         // and of a small one
tree_h = 2.1;         // how far the branches stand out at most
needle_d = 0.4;       // depth of the lines between the twigs; 0 = smooth
star_r = 5.6;         // size of the stars
star_h = 1.9;         // how far they stand out

/* [Snow] */
drift_z = 12;         // height of the snow drifts
drift_h = 1.6;        // how far they stand out
flake_r = 10.5;       // size of the big snowflakes
flakelet_r = 5;       // and of the small ones
web = 1.2;            // thinnest bridge between two holes, both sizes

/* [Rope foot and rim] */
rope_strands = 3;     // strands in the rope
rope_turns = 11;      // twists round the cup
strand_r = 2.3;       // radius of a strand
rope_r = 1.8;         // distance of the strands from the rope's middle

/* [Quality] */
max_slope = 0.9;      // steepest underside, sideways / up (1 = 45 deg)
step_a = 0.4;         // mesh step round the cup
step_z = 0.25;        // mesh step upwards
sides = 32;           // sides of a strand

// --------------------------------------------------------------- derived

assert(size == "standard" || size == "big", "size is standard or big");
assert(len(tall) == len(small), "one small tree between each two tall ones");

// The picture is drawn in millimetres of the standard size; k makes it real.
k = size == "big" ? big : 1;
height = std_height * k;
trees = len(tall);
pitch = 360 / trees;                            // angle between tall trees
rope_half = (rope_r + strand_r) * k;
foot_z = 2.3 * k;                               // middle of the foot rope
rim_z = height - rope_half;                     // middle of the rim rope

function in_r(z) = (std_bottom_d + (std_top_d - std_bottom_d) * z / height)
                   * k / 2;
function out_r(z) = in_r(z) + wall_t;
draw_r = out_r(height / 2) / k;                 // where the picture is to scale

echo(size = size, height = height, clear_bottom = 2 * in_r(0),
     clear_rim = 2 * (in_r(rim_z) + wall_t / 2 - rope_half),
     across_foot = 2 * (out_r(0) - wall_t / 2 + rope_half));

function angle_gap(a, b) = let (d = (a - b) % 360)
    d > 180 ? d - 360 : d < -180 ? d + 360 : d;
function clamp01(x) = max(0, min(1, x));

// ---------------------------------------------- the picture, standard mm
// x = round the cup from the middle of the thing, y = height.
// Each function gives how far the thing stands out there; 0 = not there.

// One storey of branches: thin at its tip, thickest at its hem, like a shingle.
function storey(x, y, hem, tip, w) =
    let (t = (tip - y) / (tip - hem))
    t <= 0 || abs(x) >= w ? 0 :
    let (half = w * (0.7 * t + 0.3 * t * t),
         u = x / w,
         teeth = max(2, round(w / 2.6)),        // twig ends on half a hem
         edge = hem + 0.22 * w * u * u + 0.9 * abs(sin(180 * teeth * u)),
         d = min(0.85 * (half - abs(x)), y - edge))
    d <= 0 ? 0 :
    clamp01(d / 0.9) * (tree_h * (0.3 + 0.7 * min(1, t))
        - needle_d * min(1, 1.6 * t) * pow(cos(180 * teeth * x / half), 6));

function tree(x, y, top, w, n) =
    let (s = (top - tree_z) / (n + 0.7))
    max(concat(
        [abs(x) < 2 && y < tree_z + 3 ? 1.3 * clamp01((2 - abs(x)) / 0.5) : 0],
        [for (i = [0 : n - 1])
            storey(x, y, tree_z + i * s, tree_z + (i + 1.7) * s,
                   w * (1 - 0.68 * i / (n - 1)))]));

// five-pointed, with a ridge along every ray
function star(x, y) =
    let (r = norm([x, y]))
    r >= star_r ? 0 :
    let (q = atan2(x, y), f = abs(q - 72 * round(q / 72)),
         p = [r * cos(f), r * sin(f)],
         v = 0.45 * star_r * [cos(36), sin(36)], // the notch between two rays
         e = v - [star_r, 0],
         d = (e[0] * p[1] - e[1] * (p[0] - star_r)) / norm(e),
         full = e[1] * star_r / norm(e))           // d in the middle
    max(0, star_h * d / full);

// two rows of drifts, the front one lower and standing out more
function drifts(a, y) =
    let (back = drift_z + 1.6 * sin(3 * a + 40) + 1.2 * sin(7 * a + 100),
         front = drift_z - 3.6 + 1.5 * sin(4 * a + 200) + 1 * sin(9 * a))
    max(0.6 * drift_h * sqrt(clamp01((back - y) / 3)),
        drift_h * sqrt(clamp01((front - y) / 3)));

function picture(a, y) =
    let (i = round(a / pitch), j = floor(a / pitch),
         x = (a - i * pitch) * PI / 180 * draw_r,
         xs = (a - (j + 0.5) * pitch) * PI / 180 * draw_r)
    max(drifts(a, y),
        tree(x, y, tall[i % trees], tall_w, 4),
        star(x, y - tall[i % trees] - 0.6 * star_r),
        tree(xs, y, small[j % trees], small_w, 3));

// --------------------------------------------------------------- outside

// Cut undersides back to max_slope, going up from the bed.
function limit(v) = [
    for (i = 0, o = v[0][1]; i < len(v);
         i = i + 1,
         o = i < len(v) ? min(v[i][1], o + max_slope * (v[i][0] - v[i-1][0])) : 0)
        [v[i][0], o]];

module outside() {
    na = round(2 * PI * out_r(0) / step_a);
    nz = round(rim_z / step_z);
    m = nz + 1;
    pts = [for (n = [0 : na - 1])
        let (a = n * 360 / na, c = cos(a), s = sin(a))
        each [for (p = limit([for (j = [0 : nz]) let (z = j * rim_z / nz)
                                 [z, out_r(z) + k * picture(a, z / k)]]))
            [p[1] * c, p[1] * s, p[0]]]];
    polyhedron(pts, concat(
        [for (n = [0 : na - 1], j = [0 : nz - 1])
            let (p = n * m + j, q = (n + 1) % na * m + j)
            each [[p, p + 1, q + 1], [p, q + 1, q]]],
        [[for (n = [0 : na - 1]) n * m],
         [for (n = [na - 1 : -1 : 0]) n * m + nz]]), convexity = 12);
}

// ------------------------------------------------------------ snowflakes

// a slot with pointed ends from r0 to r1, w wide
module slot(r0, r1, w) {
    polygon([[r0, 0], [r0 + w * 0.8, w / 2], [r1 - w * 0.6, w / 2],
             [r1, 0], [r1 - w * 0.6, -w / 2], [r0 + w * 0.8, -w / 2]]);
}

module flake(r) {
    gap = web / k;                              // in picture millimetres
    for (q = [0 : 5]) rotate(90 + 60 * q) {
        w = r > 8 ? 2.2 : 1.6;
        slot(r > 8 ? 2 : 1.5, r, w);
        if (r > 8)                              // the side twigs
            for (s = [-1, 1])
                translate([0.74 * r, s * (w / 2 + gap + 0.35)])
                    rotate(s * 40) slot(0, 0.24 * r, 1.3);
    }
}

// cuts a flat shape through the wall at angle a, picture height y
module through(a, y) {
    rotate(a) translate([out_r(y * k) - 9 * k, 0, y * k]) rotate([90, 0, 90])
        linear_extrude(18 * k) scale(k) children();
}

function deg(x) = x / draw_r * 180 / PI;        // picture mm -> angle

module snow() {
    for (i = [0 : trees - 1]) {
        a = i * pitch;
        mid = a + pitch / 2;
        through(mid, 69 + (i % 2)) flake(flake_r);
        through(a + deg(13.5), 84) flake(flakelet_r);
        through(a - deg(13), 51 + 2 * (i % 2)) flake(flakelet_r);
        // single snowdrops
        for (p = [[-12.5, 82], [13, 54], [9.5, 63], [-10, 66]])
            through(a + deg(p[0]), p[1]) circle(1.2, $fn = 8);
    }
}

// ----------------------------------------------------------------- ropes

module rope(zc) {
    n = 360;
    mid = in_r(zc) + wall_t / 2;
    for (s = [0 : rope_strands - 1])
        tube([for (i = [0 : n - 1])
            let (a = i * 360 / n, p = rope_turns * a + s * 360 / rope_strands,
                 r = mid + k * rope_r * cos(p), z = zc + k * rope_r * sin(p))
            [for (j = [0 : sides - 1]) let (b = -j * 360 / sides,
                 q = r + k * strand_r * cos(b))
                [q * cos(a), q * sin(a), z + k * strand_r * sin(b)]]], true);
}

// The room the rim may fill: it widens upwards from the wall at 45 degrees.
module rim_room() {
    tall = 2 * rope_half + 1;
    w = wall_t / 2;
    translate([0, 0, rim_z - rope_half]) rotate_extrude($fn = 360)
        translate([in_r(rim_z - rope_half) + w, 0])
            polygon([[-w, 0], [w, 0], [w + tall, tall], [-w - tall, tall]]);
}

module inside() {
    translate([0, 0, floor_t])
        cylinder(r1 = in_r(floor_t), r2 = in_r(height + 1),
                 h = height + 1 - floor_t, $fn = 360);
}

// -------------------------------------------------------------- assembly

color("seagreen") union() {
    difference() {
        union() {
            outside();
            intersection() {
                rope(foot_z);
                cylinder(r = 2 * in_r(0), h = height);
            }
        }
        inside();
        snow();
    }
    intersection() {
        rope(rim_z);
        rim_room();
    }
}
