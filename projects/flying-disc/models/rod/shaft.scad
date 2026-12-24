// rod / shaft — geometry of the drive shaft, shared by its three printed
// pieces. Renders nothing on its own; see lower/middle/upper.scad.
//
// The shaft is modelled whole and then cut at `splice_z`, so the helix is
// continuous across the joints by construction rather than by arithmetic.

include <../../lib/common.scad>

// Section phase at height z on the full rod. The helix is extruded from
// helix_z0, so everything below it is unrotated and everything above the helix
// carries the helix's final rotation.
function rod_phase(z) =
      z <= helix_z0                ? 0
    : z >= helix_z0 + rod_helix_h  ? -rod_twist_deg
    : -(z - helix_z0) * 360 / rod_pitch;

// ---------------------------------------------------------------------------
// The pull bar
// ---------------------------------------------------------------------------

module bar_2d() {
    hull()
        for (s = [-1, 1])
            translate([s * (rod_bar_len - rod_bar_w) / 2, 0])
                circle(d = rod_bar_w);
}

// Flat on the bed, vertical sides, chamfered top: the bar is both the grip and
// the bottom piece's print base, so its underside stays a plain flat face.
module pull_bar() {
    linear_extrude(height = rod_bar_h - rod_bar_cap) bar_2d();
    translate([0, 0, rod_bar_h - rod_bar_cap])
        linear_extrude(height = rod_bar_cap, scale = 0.88) bar_2d();
}

// ---------------------------------------------------------------------------
// The whole shaft
// ---------------------------------------------------------------------------

module rod_full() {
    pull_bar();

    // Plain shank, run from the bed up through the bar so the two are solidly
    // merged rather than meeting at the bar's chamfered top face.
    linear_extrude(height = helix_z0) rod_section();

    // The helix, all the way to the top. Butted exactly against the shank — both
    // share the identical section polygon at that height, so the union is clean;
    // an epsilon overlap here would leave a degenerate sliver instead. The last
    // rod_tip_cap keeps turning while it tapers, to lead into the rotor's bore.
    body = rod_helix_h - rod_tip_cap;
    translate([0, 0, helix_z0]) {
        linear_extrude(height = body, twist = body * 360 / rod_pitch,
                       slices = round(body * 60 / rod_pitch), convexity = 8)
            rod_section();
        translate([0, 0, body]) rotate([0, 0, -body * 360 / rod_pitch])
            linear_extrude(height = rod_tip_cap, scale = 0.72, slices = 6,
                           twist = rod_tip_cap * 360 / rod_pitch)
                rod_section();
    }
}

// ---------------------------------------------------------------------------
// The splice
// ---------------------------------------------------------------------------

// Both halves of the splice follow the helix (see the splice notes in common)
// — they are extruded with the shaft's own twist rate, so the peg stays inside
// the section all the way up instead of rotating out through the groove waist.
function splice_twist(h) = h * 360 / rod_pitch;

// `root` sinks the peg into the shaft below the splice plane. Without it the
// peg meets the shaft's top face only on a coplanar patch, which union() does
// not merge — the piece exports as two separate shells.
splice_root = 1.5;

// The oval splice section. `gap` grows it (socket) or shrinks it (peg).
module splice_section(gap = 0) {
    hull()
        for (s = [-1, 1])
            translate([s * (splice_l - splice_w), 0])
                circle(r = splice_w + gap);
}

module splice_peg(ph) {
    h1 = splice_peg_h - 0.8;
    rotate([0, 0, ph]) {
        // Wound back by the root's own twist, so that at the splice plane the
        // section is at exactly `ph` and the helix continues unbroken.
        translate([0, 0, -splice_root]) rotate([0, 0, splice_twist(splice_root)])
            linear_extrude(height = splice_root + h1,
                           twist = splice_twist(splice_root + h1), slices = 40)
                splice_section(-splice_gap);
        // Lead-in on the peg tip, not on the socket wall — a chamfer on the
        // gripping surface would spend the very fit it needs.
        translate([0, 0, h1]) rotate([0, 0, -splice_twist(h1)])
            linear_extrude(height = 0.8, twist = splice_twist(0.8), scale = 0.7)
                splice_section(-splice_gap);
    }
}

module splice_socket(ph) {
    depth = splice_peg_h + splice_seat;
    rotate([0, 0, ph]) {
        linear_extrude(height = depth, twist = splice_twist(depth), slices = 44)
            splice_section();
        // Cone the socket's roof to a point over its own half-length, so the
        // roof stays within 45 deg. The socket opens downward at the bed, so a
        // flat roof would be an unsupported ceiling; a cone prints itself.
        translate([0, 0, depth]) rotate([0, 0, -splice_twist(depth)])
            linear_extrude(height = splice_l, scale = 0.01)
                splice_section();
    }
}

// ---------------------------------------------------------------------------
// One printed piece, i = 0 (bottom) .. 2 (top), placed at z = 0 in its own
// print orientation: socket down, peg up.
// ---------------------------------------------------------------------------

module rod_piece(i) {
    z0 = (i == 0) ? 0      : splice_z[i - 1];
    z1 = (i == 2) ? rod_h  : splice_z[i];

    difference() {
        union() {
            translate([0, 0, -z0])
                intersection() {
                    rod_full();
                    translate([0, 0, z0])
                        cylinder(r = rod_bar_len, h = z1 - z0);
                }
            if (i < 2)
                translate([0, 0, z1 - z0]) splice_peg(rod_phase(z1));
        }
        if (i > 0)
            translate([0, 0, -0.01]) splice_socket(rod_phase(z0));
    }
}
