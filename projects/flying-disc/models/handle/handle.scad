// handle — the grip, and the seat the rotor spins on.
//
// An oval, softly waisted grip for a child's whole fist (see handle_grip). The
// bore is plain and round: it only guides the rod. The raised ring on top
// carries the rotor's hub while the rod is pulled down through both.
//
// Prints upright on its foot, bore vertical, support-free.

include <../../lib/common.scad>

grip_z0  = handle_grip[0][0];
grip_z1  = handle_grip[len(handle_grip) - 1][0];
grip_top = handle_h - seat_h;
grip_fn  = 120;

// Half-axis k (1 = depth, 2 = width) at height z, cosine-eased between rows, so
// the outline is flat at every row and has no corner anywhere.
function eased(z, k, i = 0) =
    z <= handle_grip[i + 1][0] || i == len(handle_grip) - 2
        ? let (a = handle_grip[i], b = handle_grip[i + 1],
               u = min(1, max(0, (z - a[0]) / (b[0] - a[0]))))
          a[k] + (b[k] - a[k]) * (1 - cos(180 * u)) / 2
        : eased(z, k, i + 1);

// How far the rounded foot and collar edges pull the outline in.
foot_c = handle_foot_r * sin(45);        // height of the 45 deg arc
function inset(z) =
      z < foot_c   ? handle_foot_r * (1 - cos(asin((foot_c - z) / handle_foot_r)))
    : z > grip_z1  ? handle_top_r * (1 - sqrt(max(0, 1 - pow((z - grip_z1) / handle_top_r, 2))))
    : 0;

// The outline as one skin of stacked ellipses. Slices are denser at the top
// edge, where the rounding turns fastest.
module grip() {
    zs = concat([for (z = [0 : 0.5 : grip_z1]) z],
                [for (a = [10 : 10 : 90]) grip_z1 + handle_top_r * sin(a)]);
    n = len(zs);
    pts = [for (z = zs) let (d = eased(z, 1) - inset(z), w = eased(z, 2) - inset(z))
           for (j = [0 : grip_fn - 1]) let (t = j * 360 / grip_fn)
               [d * cos(t), w * sin(t), z]];
    polyhedron(points = pts, convexity = 6, faces = concat(
        [[for (j = [0 : grip_fn - 1]) j]],
        [[for (j = [grip_fn - 1 : -1 : 0]) (n - 1) * grip_fn + j]],
        [for (i = [0 : n - 2]) for (j = [0 : grip_fn - 1])
            let (k = (j + 1) % grip_fn, a = i * grip_fn, b = a + grip_fn)
            [a + j, b + j, b + k, a + k]]));
}

module handle() {
    difference() {
        union() {
            grip();
            // The rotor's seat, sunk into the grip so the two are one solid.
            translate([0, 0, grip_top - 2])
                cylinder(r = seat_r, h = seat_h + 2, $fn = grip_fn);
        }
        translate([0, 0, -1])
            cylinder(r = handle_bore, h = handle_h + 2, $fn = 96);
        translate([0, 0, -1])
            cylinder(r1 = handle_bore + 2 * handle_lead, r2 = handle_bore - 0.5 * handle_lead,
                     h = 2.5 * handle_lead, $fn = 96);
    }
}

handle();
