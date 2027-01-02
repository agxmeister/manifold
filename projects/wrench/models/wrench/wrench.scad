// Combination wrench: an open jaw at one end, a closed ring at the other.
// Prints flat on its back in one piece, no supports.

// ---- Size ----------------------------------------------------------------
af          = 12;    // nut size, across flats; everything below follows it
clear       = 0.2;   // added to af in both openings (total, not per side)

// ---- Body (scaled from the nut size) ---------------------------------------
thick       = ceil((2 + af / 4) * 2) / 2;  // thickness, in half millimetres
length      = 10 * af;        // jaw centre to ring centre
handle_w    = af;             // handle width
open_r      = af * 17 / 12;   // outer radius of the open head
ring_r      = af;             // outer radius of the ring head
jaw_reach   = af / 4;         // the open head is stretched this far towards the jaw tips
jaw_angle   = 15;             // the jaw is turned this far off the handle's line
fillet      = af / 2;         // rounding where the heads meet the handle
chamfer     = 0.6;            // bevel round the outer edges, top and bottom
relief      = 0.4;            // rounding in the openings' corners, against cracks
tip_r       = af / 10;        // rounding of the jaw tips

// ---- Label ---------------------------------------------------------------
label       = str(af);
label_size  = af * 6.5 / 12;
label_depth = 0.6;

$fn   = 96;

// A hexagon of the given across-flats size, two flats parallel to x.
module hexagon(w) {
    circle(d = w / cos(30), $fn = 6);
}

// Rounds the corners that point out of a 2D shape.
module round_corners(r) {
    offset(r = r) offset(delta = -r) children();
}

// Outer silhouette: two round heads joined by the handle.
module outline() {
    offset(r = -fillet) offset(r = fillet) {
        hull() {
            circle(r = open_r);
            rotate(180 - jaw_angle) translate([jaw_reach, 0]) circle(r = open_r);
        }
        translate([length, 0]) circle(r = ring_r);
        translate([0, -handle_w / 2]) square([length, handle_w]);
    }
}

// Open jaw: a slot as wide as the nut, ending in two faces of its hexagon.
module jaw_opening() {
    w = af + clear;
    rotate(180 - jaw_angle) round_corners(relief) {
        hexagon(w);
        translate([0, -w / 2]) square([open_r + jaw_reach + 1, w]);
    }
}

// Ring: a six-point hole.
module ring_opening() {
    translate([length, 0]) round_corners(relief) hexagon(af + clear);
}

// Extrudes a 2D shape with a 45-degree bevel on its bottom and top edges:
// a slab of the shape shrunk by c, swollen again by a double cone.
module beveled_extrude(h, c) {
    translate([0, 0, c]) minkowski() {
        linear_extrude(h - 2 * c) offset(delta = -c) children();
        union() {
            cylinder(r1 = c, r2 = 0, h = c, $fn = 24);
            mirror([0, 0, 1]) cylinder(r1 = c, r2 = 0, h = c, $fn = 24);
        }
    }
}

module wrench() {
    label_x = (open_r + length - ring_r) / 2;
    difference() {
        // The bevel follows the outer edge only; the openings stay straight
        // so the nut is held over the full thickness.
        intersection() {
            beveled_extrude(thick, chamfer) outline();
            linear_extrude(thick) round_corners(tip_r) difference() {
                outline();
                jaw_opening();
                ring_opening();
            }
        }
        translate([label_x, 0, thick - label_depth])
            linear_extrude(label_depth + 1)
                text(label, size = label_size, halign = "center",
                     valign = "center", font = "Liberation Sans:style=Bold");
    }
}

wrench();
