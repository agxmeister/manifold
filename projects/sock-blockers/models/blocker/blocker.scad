// Sock blocker — a flat sock-shaped board a freshly washed hand-knit sock is
// pulled over to dry in shape. One flat part, printed lying on its back.
//
// Five sizes, as in the reference set (EU shoe size, overall height x width):
//   "36/37" 250 x 150   "38/39" 260 x 160   "40/41" 270 x 170
//   "42/43" 280 x 180   "44/45" 290 x 190
//
// The outline, the engraved lines and the hole/label positions are traced
// from the reference photo (outline.scad, unit box) and stretched to each
// size's height and width. The hole and label keep their own size.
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

$fn = 48;

// [label, height, width]
sizes = [
    ["36/37", 250, 150],
    ["38/39", 260, 160],
    ["40/41", 270, 170],
    ["42/43", 280, 180],
    ["44/45", 290, 190],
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
    }
}

blocker();
