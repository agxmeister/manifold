// Sock blocker — a flat sock-shaped board a freshly washed hand-knit sock is
// pulled over to dry in shape. One flat part, printed lying on its back.
//
// Sizes (EU shoe size, overall height x foot length heel-to-toe). Heights
// are the reference set's; its widths came out 3 cm short at 38/39, so every
// width is scaled by 190/160:
//   "36/37" 250 x 178   "38/39" 260 x 190   "40/41" 270 x 202
//   "42/43" 280 x 214   "44/45" 290 x 226
//
// The outline, the engraved lines and the hole/label positions are traced
// from the reference photo (outline.scad, unit box) and stretched to each
// size's height and width. The hole and label keep their own size.
// `pattern = "honeycomb"` cuts whole hexagonal holes through the board.
// Build with --enable=roof (the edge chamfer uses roof()).

include <outline.scad>

size = "36/37";        // one of the labels in `sizes`

thickness = 3;         // board thickness (mm)
chamfer   = 0.6;       // 45° edge break top and bottom, so yarn doesn't snag

hole_d     = 8;        // hang hole
groove_w   = 0.8;      // engraved lines (cuff, heel, toe)
groove_d   = 0.6;
label_size = 9;        // engraved size label (mm)
label_d    = 0.6;
label_font = "Liberation Sans:style=Bold";

pattern   = "solid";   // "solid" board, or "honeycomb" through-holes
cell      = 12;        // honeycomb: hexagon across flats (mm)
web       = 3;         // honeycomb: bar between neighbouring hexagons (mm)
rim       = 6;         // honeycomb: solid band along the outline (mm)
keep      = 3;         // honeycomb: solid band either side of each line (mm)

$fn = 48;

// [label, height, width]
sizes = [
    ["28/29", 210, 131],   // child size, extrapolated (10 mm per height step)
    ["36/37", 250, 178],
    ["38/39", 260, 190],
    ["40/41", 270, 202],
    ["42/43", 280, 214],
    ["44/45", 290, 226],
];

// ---- size lookup --------------------------------------------------------
function size_row(l) = [for (s = sizes) if (s[0] == l) s][0];
row = size_row(size);
assert(!is_undef(row), str("unknown size ", size));
H = row[1];
W = row[2];

function mm(p)   = [p[0] * W, p[1] * H];
function mms(ps) = [for (p = ps) mm(p)];

// ---- 2D ------------------------------------------------------------------
module outline() { polygon(mms(outline_unit)); }

module polyline(pts, w) {
    for (i = [0 : len(pts) - 2])
        hull() for (p = [pts[i], pts[i + 1]]) translate(p) circle(d = w, $fn = 16);
}

module grooves_2d() {
    intersection() {
        outline();
        union() {
            polyline(mms(cuff_line_unit), groove_w);
            polyline(mms(heel_line_unit), groove_w);
            polyline(mms(toe_line_unit),  groove_w);
        }
    }
}

module label_2d() {
    translate(mm(label_unit))
        text(size, size = label_size, font = label_font,
             halign = "center", valign = "center", spacing = 1.15);
}

// ---- honeycomb ----------------------------------------------------------
// Whole hexagons only, never clipped ones: a cell is kept when its outline
// clears the board's edge by `rim` and each engraved line by
// `groove_w/2 + keep`. The tag above the cuff line stays solid. Flat-topped
// hexagons in columns, so every cell edge is vertical through the board.
hex_r  = cell / 2;                 // inradius (centre to flat)
hex_R  = hex_r / cos(30);          // circumradius (centre to corner)
pitch  = cell + web;               // centre-to-centre across a shared flat
col_dx = pitch * cos(30);          // column spacing
row_dy = pitch;                    // row spacing within a column

function seg_dist(p, a, b) =
    let (ab = b - a, t = max(0, min(1, ((p - a) * ab) / (ab * ab))))
    norm(p - (a + t * ab));
function line_dist(p, pts) =
    min([for (i = [0 : len(pts) - 2]) seg_dist(p, pts[i], pts[i + 1])]);
function loop_dist(p, pts) =
    min([for (i = [0 : len(pts) - 1]) seg_dist(p, pts[i], pts[(i + 1) % len(pts)])]);
// even-odd ray cast
function inside(p, pts) =
    let (n = len(pts),
         hits = [for (i = [0 : n - 1])
                    let (a = pts[i], b = pts[(i + 1) % n])
                    if ((a[1] > p[1]) != (b[1] > p[1]) &&
                        p[0] < a[0] + (p[1] - a[1]) / (b[1] - a[1]) * (b[0] - a[0])) 1])
    len(hits) % 2 == 1;
function box_dist(p, c, half) =                 // distance to an axis box
    let (d = [max(0, abs(p[0] - c[0]) - half[0]), max(0, abs(p[1] - c[1]) - half[1])])
    norm(d);

// label keep-out: the text's box, estimated from its glyph count
label_half = [len(size) * label_size * 0.62 / 2, label_size * 0.62];

// a hexagon's own outline, sampled: centre, 6 corners and 6 edge midpoints
// (no two samples more than ~R/2 apart, so a line can't slip between them
// unseen at any clearance used here)
function hex_samples(p) = concat([p],
    [for (a = [0 : 60 : 300]) p + hex_R * [cos(a), sin(a)]],
    [for (a = [30 : 60 : 330]) p + hex_r * [cos(a), sin(a)]]);

// the tag above the cuff line (hang hole, label) stays solid
function below_cuff(p) =
    let (a = mm(cuff_line_unit[0]), b = mm(cuff_line_unit[1]), d = b - a)
    d[0] * (p[1] - a[1]) - d[1] * (p[0] - a[0]) < 0;

function cell_ok(p) =
    let (O = mms(outline_unit), S = hex_samples(p),
         lines = [mms(cuff_line_unit), mms(heel_line_unit), mms(toe_line_unit)])
    inside(p, O)
    && below_cuff(p)
    && min([for (q = S) loop_dist(q, O)]) >= rim
    && min([for (q = S, l = lines) line_dist(q, l)]) >= groove_w / 2 + keep
    && min([for (q = S) norm(q - mm(hole_unit))]) >= hole_d / 2 + keep
    && min([for (q = S) box_dist(q, mm(label_unit), label_half)]) >= keep;

// the grid's phase decides how well whole cells pack into each zone, so try
// `phases` x `phases` offsets across one grid period and keep the fullest
phases = 4;
function cells_at(o) = [
    for (i = [-1 : ceil(W / col_dx)], j = [-1 : ceil(H / row_dy)])
        let (p = o + [i * col_dx, (j + (i % 2) / 2) * row_dy])
        if (cell_ok(p)) p
];
function cells() =
    let (tries = [for (a = [0 : phases - 1], b = [0 : phases - 1])
                     cells_at([a * 2 * col_dx / phases, b * row_dy / phases])],
         counts = [for (t = tries) len(t)])
    tries[search(max(counts), counts)[0]];

// one hexagonal through-hole, its top and bottom edges chamfered like the rim
module cell_hole() {
    s = (hex_r + chamfer) / hex_r;
    translate([0, 0, -1]) linear_extrude(thickness + 2) circle(r = hex_R, $fn = 6);
    translate([0, 0, thickness - chamfer])
        linear_extrude(chamfer + 0.01, scale = s) circle(r = hex_R, $fn = 6);
    translate([0, 0, chamfer]) mirror([0, 0, 1])
        linear_extrude(chamfer + 0.01, scale = s) circle(r = hex_R, $fn = 6);
}

module honeycomb() { for (p = cells()) translate(p) cell_hole(); }

// ---- 3D ------------------------------------------------------------------
// chamfered slab: a true 45° chamfer on both edges. roof() rises at 45° from
// the outline, so the material within `chamfer` of the top (or bottom) face
// is kept only under a roof raised to that face. The bottom chamfer is a
// self-supporting 45° ramp. "voronoi": "straight" can emit an open mesh.
module chamfer_body() {
    translate([0, 0, -thickness - 1]) linear_extrude(thickness + 1.01) outline();
    roof(method = "voronoi") outline();
}

module slab() {
    intersection() {
        linear_extrude(thickness) outline();
        translate([0, 0, thickness - chamfer]) chamfer_body();                 // top
        translate([0, 0, chamfer]) mirror([0, 0, 1]) chamfer_body();           // bottom
    }
}

module blocker() {
    difference() {
        slab();
        translate([each mm(hole_unit), -1]) cylinder(d = hole_d, h = thickness + 2);
        translate([0, 0, thickness - groove_d])
            linear_extrude(groove_d + 1) grooves_2d();
        translate([0, 0, thickness - label_d])
            linear_extrude(label_d + 1) label_2d();
        if (pattern == "honeycomb") honeycomb();
    }
}

blocker();
