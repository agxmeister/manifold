// clay-molds — shared outlines and dimensions for the cutter and the stamp.
//
// Every mould is a pair: a CUTTER (an open wall with a pressing flange) and a
// STAMP (a plunger that slides inside it, presses a pattern into the clay and
// pushes the cut piece out). Both are built from the same 2D outline, so they
// always match.
//
// Outlines are in mm, centred on the origin, `size` across their widest point.

$fn = 64;

shapes = ["heart", "star", "flower", "snowflake"];

size        = 60;    // widest point of every outline (mm)
corner_r    = 1.2;   // every convex and concave corner is rounded by this

// --- cutter -----------------------------------------------------------------
cutter_h    = 18;    // flange face to cutting edge
edge_wall   = 1.2;   // wall at the cutting edge
base_wall   = 2.0;   // wall near the flange (stiffer)
edge_len    = 7;     // how far the thin edge wall reaches down from the edge
flange_w    = 4;     // flange width outside the wall (pressing surface)
flange_t    = 2.4;   // flange thickness

// --- stamp ------------------------------------------------------------------
gap         = 0.4;   // stamp-to-cutter clearance per side (loose, it slides)
eject       = 0.5;   // stamp face pokes this far past the cutting edge
head_over   = 3.5;   // stamp head reaches this far outside the outline
head_t      = 3;     // stamp head thickness
ridge_w     = 1.2;   // pattern ridge width
ridge_h     = 1.0;   // pattern ridge height (imprint depth in the clay)
ridge_keep  = 1.0;   // ridges stop this far inside the stamp's edge

// Round every corner of a 2D shape: convex first, then concave.
module rounded(r = corner_r) {
    offset(r = -r) offset(delta = r)
        offset(r = r) offset(delta = -r) children();
}

// A stroke from a to b, w wide, round ends.
module stroke(a, b, w = ridge_w) {
    hull() { translate(a) circle(d = w); translate(b) circle(d = w); }
}

// A ring, w wide, outer radius r.
module ring(r, w = ridge_w, n = $fn) {
    difference() { circle(r, $fn = n); offset(delta = -w) circle(r, $fn = n); }
}

function dir(a) = [cos(a), sin(a)];

// ---------------------------------------------------------------- outlines --

// Two round lobes hulled down to a point.
heart_lobe_r = size / 2 * 0.55;           // 16.5 at size 60
heart_lobe_x = size / 2 - heart_lobe_r;   // lobes touch the 60 mm width
heart_lobe_y = size * 0.10;
heart_tip_y  = -size * 0.50;

module heart_raw() {
    for (s = [-1, 1]) hull() {
        translate([s * heart_lobe_x, heart_lobe_y]) circle(heart_lobe_r);
        translate([0, heart_tip_y]) circle(0.5);
    }
}

// Five-pointed star; R sized so tip-to-tip width is `size`.
star_R     = size / 2 / sin(72);
star_inner = 0.50;                         // inner/outer radius (fat = kid-proof)

module star_raw() {
    polygon([for (i = [0:9])
        (i % 2 ? star_R * star_inner : star_R) * dir(90 + i * 36)]);
}

// Six round petals around a round centre.
flower_petal_r = size / 2 * 0.40;
flower_petal_d = size / 2 - flower_petal_r;   // petal centre distance
flower_core_r  = size / 2 * 0.45;

module flower_raw() {
    circle(flower_core_r);
    for (i = [0:5]) translate(flower_petal_d * dir(90 + i * 60))
        circle(flower_petal_r);
}

// Six arms with two side branches each, round hub.
snow_arm_w    = 5;
snow_branch_w = 4.2;
snow_branch_at = size / 2 * 0.58;   // where the branches leave the arm
snow_branch_l  = size / 2 * 0.25;
snow_branch_a  = 50;                // branch angle off the arm
// (placed so neighbouring arms' branch tips stay ~8 mm apart: the cutter's
//  thin edge walls between them need open space, not a filled web)
snow_hub_r     = size / 2 * 0.30;

module snowflake_raw() {
    circle(snow_hub_r, $fn = 6);
    for (i = [0:5]) rotate(90 + i * 60) {
        stroke([0, 0], [size / 2 - snow_arm_w / 2, 0], snow_arm_w);
        for (s = [-1, 1])
            stroke([snow_branch_at, 0],
                   [snow_branch_at, 0] + snow_branch_l * dir(s * snow_branch_a),
                   snow_branch_w);
    }
}

module outline(shape) {
    rounded()
        if      (shape == "heart")     heart_raw();
        else if (shape == "star")      star_raw();
        else if (shape == "flower")    flower_raw();
        else if (shape == "snowflake") snowflake_raw();
        else assert(false, str("unknown shape: ", shape));
}

// -------------------------------------------------------- stamp patterns --
// Lines the stamp's ridges press into the clay, in outline coordinates.

module pattern(shape) {
    if (shape == "heart") {
        // an inner heart, following the edge 6 mm in
        difference() {
            offset(r = -6) outline("heart");
            offset(r = -6 - ridge_w) outline("heart");
        }
    } else if (shape == "star") {
        // a ray to every point: the facets of a 3D star
        for (i = [0:4]) stroke([0, 0], (star_R - 7) * dir(90 + i * 72));
    } else if (shape == "flower") {
        // a ring for the middle and a vein down each petal
        ring(7);
        for (i = [0:5]) stroke(9 * dir(90 + i * 60), (size / 2 - 6) * dir(90 + i * 60));
    } else if (shape == "snowflake") {
        // a small hexagon in the hub and a line along every arm
        ring(5.5, n = 6);
        for (i = [0:5]) stroke(7 * dir(90 + i * 60), (size / 2 - 4.5) * dir(90 + i * 60));
    }
}

// The stamp's pressing face: the outline shrunk by the sliding gap.
module stamp_face(shape) { offset(r = -gap) outline(shape); }
