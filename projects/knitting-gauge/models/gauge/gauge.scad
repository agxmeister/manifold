// Knitting gauge: a square plate with a 10 x 10 cm window for counting
// stitches and rows, a ruler along two of its sides, and needle-size holes.
// Prints flat on its back, face up. No supports.
//
// Everything on the face is engraved exactly face_t deep. Print the bottom
// (base) in one colour and the top face_t in another, and the engraving shows
// the base colour: two colours for a single filament change.

/* [Plate] */
window   = 100;    // window side = length of the rulers
margin   = 20;     // plate width around the window
plate_t  = 3;      // whole thickness
face_t   = 0.6;    // face layer thickness = engraving depth
corner_r = 3;      // outer corner radius
foot     = 0.4;    // 45-degree chamfer at the bed, against elephant's foot

/* [Ruler] */
tick_w   = 0.45;   // line width; the ridge left between mm lines is 1 - tick_w
tick_mm  = 2.2;    // line lengths: every mm ...
tick_5mm = 3.3;    // ... every 5 mm ...
tick_cm  = 4.6;    // ... every cm
num_size = 3.4;    // cm numbers

/* [Needle holes] */
hole_clear = 0.2;  // added to every needle diameter; under 0.25, the size step
row_sizes  = [2, 2.25, 2.5, 2.75, 3, 3.25, 3.5, 3.75, 4, 4.5, 5]; // bottom
col_sizes  = [5.5, 6, 6.5, 7, 7.5, 8, 9, 10];                      // right side
hole_y     = 8;    // centre line of the bottom row
hole_edge  = 7.4;  // plate edge to the right column's holes
lab_size   = 3;    // size labels
decimal    = ",";  // decimal mark on the labels

/* [Look] */
font    = "Arial:style=Bold";
garland = true;    // leaves and flowers over the window
accent  = false;   // true: two coloured solids, for a two-colour 3MF
base_color = "#2E7D32";
face_color = "#FFFFFF";

/* [Hidden] */
$fn  = 64;
eps  = 0.01;
side = window + 2 * margin;
w1   = margin + window;
gap  = 0.7;        // face left standing between garland elements

assert(hole_clear < 0.25, "a needle would pass the hole one size smaller");
assert(plate_t - face_t >= 1.2, "base too thin under the engraving");

// ---- outlines --------------------------------------------------------------

function label(d) = let (i = floor(d), f = round((d - i) * 100))
    f == 0 ? str(i) : str(i, decimal, f % 10 == 0 ? f / 10 : f);

// [x, y, needle size] of every hole
row_pitch = window / len(row_sizes) + 0.8;
col_pitch = (w1 - 6 - hole_y) / (len(col_sizes) - 1);
row_holes = [for (i = [0 : len(row_sizes) - 1])
    [margin + i * row_pitch, hole_y, row_sizes[i]]];
col_holes = [for (i = [0 : len(col_sizes) - 1])
    [side - hole_edge - col_sizes[i] / 2, hole_y + i * col_pitch, col_sizes[i]]];

module outer() {
    translate([corner_r, corner_r])
        offset(corner_r) square(side - 2 * corner_r);
}

module openings() {
    translate([margin, margin]) square(window);
    for (h = concat(row_holes, col_holes))
        translate([h.x, h.y]) circle(d = h.z + hole_clear, $fn = 96);
}

// Centred on the digits' height, so a decimal comma does not lift the label.
module txt(s, size, h = "center")
    translate([0, -size / 2])
        text(s, size = size, font = font, halign = h, valign = "baseline");

// ---- engraving -------------------------------------------------------------

// One ruler, running along +x from the origin, its lines pointing to -y.
module ticks() {
    for (i = [0 : window]) {
        l = i % 10 == 0 ? tick_cm : i % 5 == 0 ? tick_5mm : tick_mm;
        translate([i - tick_w / 2, -l]) square([tick_w, l + eps]);
    }
}

module ruler_marks() {
    translate([margin, margin]) {
        ticks();
        mirror([1, -1]) ticks();
        for (c = [0 : window / 10]) {
            translate([c * 10, -tick_cm - 0.7 - num_size / 2])
                txt(str(c), num_size);
            translate([-tick_cm - 0.9, c * 10]) txt(str(c), num_size, "right");
        }
    }
}

module hole_labels() {
    for (h = row_holes) translate([h.x, 1.6 + lab_size / 2])
        txt(label(h.z), lab_size);
    for (h = col_holes) translate([side - 3.4 - lab_size / 2, h.y])
        rotate(90) txt(label(h.z), lab_size);
}

// ---- garland ---------------------------------------------------------------
// Drawn around its own centre, right half only, then mirrored.

wave_l = 36;                                        // stem wave length
wave_a = 1.8;                                       // and height
stem_end = 55;
leaf_off = 1.5;                                     // leaf root to stem centre
function stem_y(x) = wave_a * cos(x * 360 / wave_l);

flowers = [[0, 0.6, 7.2, 6], [18, -0.6, 5.4, 5], [36, 0.8, 6.4, 6]]; // x, y, r, petals
//          x   angle length width
leaves  = [[ 9,   68,  6.6, 3.6], [ 9.5, -72,  6.2, 3.4],
           [26,  112,  6.4, 3.4], [27.4, -76,  6.4, 3.4],
           [45,   62,  7.0, 3.6], [44.5, -78,  6.0, 3.4],
           [50.5,-48,  6.6, 3.4], [stem_end, 14, 8.4, 4.2]];
//          x   angle stalk
berries = [[24.4, -96, 4.4], [50, 74, 5.2]];

module leaf(l, w) {                                 // a lens with a bare midrib
    r = (l * l + w * w) / (4 * w);
    difference() {
        intersection() {
            translate([l / 2,  r - w / 2]) circle(r, $fn = 160);
            translate([l / 2, -r + w / 2]) circle(r, $fn = 160);
        }
        translate([l * 0.22, -0.28]) square([l, 0.56]);
    }
}

module flower(r, n) {
    for (i = [0 : n - 1]) rotate(90 + i * 360 / n)
        translate([r * 0.27, 0]) {
            l = r * 0.73; w = min(l * 0.62, 2 * r * 0.55 * sin(180 / n) - 0.2);
            q = (l * l + w * w) / (4 * w);
            intersection() {
                translate([l / 2,  q - w / 2]) circle(q, $fn = 160);
                translate([l / 2, -q + w / 2]) circle(q, $fn = 160);
            }
        }
    circle(r * 0.16);
}

module half_garland() {
    difference() {
        union() {
            for (x = [0 : 1 : stem_end - 1]) hull() {
                translate([x, stem_y(x)]) circle(0.4, $fn = 16);
                translate([x + 1, stem_y(x + 1)]) circle(0.4, $fn = 16);
            }
            for (b = berries) translate([b.x, stem_y(b.x)]) rotate(b.y) {
                translate([0, -0.3]) square([b.z, 0.6]);
                translate([b.z, 0]) circle(1);
            }
        }
        for (f = flowers) translate([f.x, f.y]) circle(f.z * 0.86 + gap);
    }
    for (l = leaves) translate([l.x, stem_y(l.x)]) rotate(l.y)
        translate([leaf_off, 0]) leaf(l.z, l[3]);
    for (f = flowers) translate([f.x, f.y]) flower(f.z, f[3]);
}

module garland_marks() translate([side / 2, w1 + margin / 2 - 0.3]) {
    half_garland();
    mirror([1, 0]) half_garland();
}

module engraving() {
    ruler_marks();
    hole_labels();
    if (garland) garland_marks();
}

// ---- solids ----------------------------------------------------------------

module base() {
    t = plate_t - face_t;
    difference() {
        hull() {
            linear_extrude(eps) offset(delta = -foot) outer();
            translate([0, 0, foot]) linear_extrude(t - foot) outer();
        }
        translate([0, 0, -1]) linear_extrude(plate_t + 2) openings();
        // the same chamfer round the window and every hole
        translate([margin + window / 2, margin + window / 2, -eps])
            rotate(45) cylinder(foot + eps, d1 = (window + 2 * foot) * sqrt(2),
                                d2 = window * sqrt(2), $fn = 4);
        for (h = concat(row_holes, col_holes)) let (d = h.z + hole_clear)
            translate([h.x, h.y, -eps])
                cylinder(foot + eps, d1 = d + 2 * foot, d2 = d, $fn = 96);
    }
}

module face(h0 = 0) {                // h0: how far to sink into the base
    translate([0, 0, plate_t - face_t - h0]) linear_extrude(face_t + h0)
        face_2d();
}

module face_2d() difference() { outer(); openings(); engraving(); }

if (accent) {
    color(base_color) base();
    color(face_color) face();
} else union() {
    base();
    face(eps);
}
