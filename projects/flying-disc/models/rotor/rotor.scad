// rotor — the 160 mm lifting disc.
//
// Six thin slanted plates between a hub and a safety rim. Each blade stands on
// the bed on its trailing edge and rises at 46-60 deg, so it prints as a leaning
// wall without support. The hub is bored to the rod's own helix: pulling the
// rod down through it is what spins the rotor.
//
// Prints flat, hub, rim and blades all down on the bed.

include <../../lib/common.scad>

// One spanwise slice of a blade: a parallelogram with its trailing edge flat on
// the bed. The rotor turns CLOCKWISE seen from above (see CLAUDE.md), so on the
// +x blade the leading edge is at -y, and it is the high one.
module station(t) {
    pitch = blade_p0 + (blade_p1 - blade_p0) * t;
    y     = blade_h / tan(pitch) / 2;
    w     = blade_t / sin(pitch) / 2;    // half-width of a horizontal cut
    translate([blade_r0 + (blade_r1 - blade_r0) * t, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(height = 0.01)
                polygon([[y - w, 0], [y + w, 0], [-y + w, blade_h], [-y - w, blade_h]]);
}

module blade(n = 16) {
    for (i = [0 : n - 1])
        hull() {
            station(i / n);
            station((i + 1) / n);
        }
}

// The rim is revolved from its own profile rather than cut out of a cylinder.
// That buys two things at once: the wall can taper (thick on the bed, thin at
// the top — see rim_t0/rim_t1), and the top finishes as a full bullnose, which
// is both the friendliest edge for the hand that catches this and thicker than
// the thin land a chamfer would have left on a 1.4 mm wall. It also retires
// the old chamfer cutter, which had to be run deliberately past the rim top to
// avoid meshing a coplanar face pair as a degenerate downward annulus.
module rim() {
    nose_z = rim_h - rim_t1 / 2;   // centre height of the bullnose round
    // The global $fn = 48 is set for 12 mm rod sections; on a 160 mm circle it
    // is a 0.17 mm chord error and reads as a visibly faceted hoop. Revolve
    // this one at 160 (0.015 mm) — it is the surface a hand actually holds.
    rotate_extrude($fn = 160)
        union() {
            polygon([[rotor_r - rim_t0, 0], [rotor_r, 0],
                     [rotor_r, nose_z], [rotor_r - rim_t1, nose_z]]);
            translate([rotor_r - rim_t1 / 2, nose_z])
                circle(r = rim_t1 / 2, $fn = 24);
        }
}

// The bore's cross-section: the rod's own peanut grown by hub_gap, plus a
// relief circle sunk into each of the two reentrant corners where the lobe
// circles cross. Those corners are where a 0.4 mm nozzle leaves an inside
// fillet and where the fit actually binds — see hub_gap in common.scad.
module hub_bore_2d() {
    corner_y = sqrt(pow(rod_lobe_r + hub_gap, 2) - pow(rod_lobe_off, 2));
    union() {
        rod_section(hub_gap);
        for (s = [-1, 1])
            translate([0, s * corner_y]) circle(r = bore_relief_r);
    }
}

// Bore cutter: the rod's helix run past both faces, plus the elephant-foot
// flare at the bed (bottom face only: see bore_lead_r in common.scad). The
// section is at phase 0 at z = 0.
module hub_cutter() {
    k = bore_lead_r / bore_lead_h;   // 32 deg from vertical
    h = hub_h + 2;

    translate([0, 0, -1]) rotate([0, 0, 360 / rod_pitch])
        linear_extrude(height = h, twist = h * 360 / rod_pitch,
                       slices = round(h * 60 / rod_pitch), convexity = 8)
            hub_bore_2d();

    for (s = [-1, 1])
        translate([s * rod_lobe_off, 0, -0.5])
            cylinder(r1 = rod_lobe_r + hub_gap + bore_lead_r + 0.5 * k,
                     r2 = rod_lobe_r + hub_gap,
                     h  = bore_lead_h + 0.5);
}

module hub() {
    difference() {
        union() {
            cylinder(r = hub_r, h = hub_h - 1.2);
            translate([0, 0, hub_h - 1.2])
                cylinder(r1 = hub_r, r2 = hub_r - 1.2, h = 1.2);
        }
        hub_cutter();
    }
}

module rotor() {
    hub();
    rim();
    for (i = [0 : blade_n - 1]) rotate([0, 0, i * 360 / blade_n]) blade();
}

rotor();
