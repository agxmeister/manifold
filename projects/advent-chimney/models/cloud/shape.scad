// shape — the cloud's geometry, shared by its parts (renders nothing).
//
// A heap of round puffs wider than the chimney. Underneath, a solid plug
// fills the top section's pocket (which has no gate), including the front
// notch, and sits on its rim's 45° bevel like a section would; a skirt hangs
// round the front and sides of the section's top. The shaft is closed. The
// back is cut flat on the chimney's back plane, to sit against the wall.
//
// Every puff hangs on a 45° cone under its equator (an upside-down teardrop)
// that ends inside the puffs below it or under the bed, so nothing needs
// support.
//
// Snowflakes decorate the front, in one of two ways:
//   cloud.scad `accent`   inlaid flush, a second colour on a multicolour printer;
//   cloud.scad `split` + snowflake.scad
//                         printed apart in any colour and pressed into pockets
//                         (see Loose snowflakes, at the end).

include <../../lib/chimney.scad>

/* [Cloud] */
// [x, y, z, r]: x across from the chimney's middle, y back from its middle,
// z of the puff's centre above the underside
puffs = [
    // front row
    [-59, -21,  13,  21], [-28, -24,  17,  27], [  6, -25,  18,  28],
    [ 38, -22,  15,  25], [ 64, -13,  11,  17],
    // back row
    [-56,  20,  14,  22], [-18,  22,  21,  28], [ 21,  22,  20,  28], [ 57,  17,  13,  20],
    // crown
    [-25,  -1,  38,  24], [ 13,   0,  43,  27], [ 42,   3,  32,  18],
];
core_o = 3;          // the core under the puffs reaches this far past the chimney
                     //   (the skirt round the section's top is this, less skirt_gap)
core_h = 20;         // core height
skirt_gap = 0.2;     // skirt to the section's outside, per side (it only hides
                     //   the joint; the plug is what grips)

/* [Snowflakes] */
// [x, z, size, turn]: centre across from the chimney's middle and above the
// underside, tip-to-tip size, rotation in degrees. Each sits on the front of
// a puff, near the puff's centre height where it faces forward.
flakes = [
    [-59,  14,  15,  20], [-28,  18,  22,   0], [  6,  20,  24,  15], [ 38,  17,  21,  30],
];
flake_w = 1.4;      // arm width (two lines on a 0.4 nozzle)
flake_d = 1.2;      // inlay depth, front to back

$fn = 48;

// A puff: a ball over a 45° cone, so its underside prints without support.
module puff(p)
    translate([p[0], p[1], p[2]]) hull() {
        sphere(p[3]);
        translate([0, 0, -p[3] * sqrt(2)]) sphere(0.01);
    }

plug_h = pocket_d - gate_vgap;   // plug and skirt reach this far below the joint

// What fills the top section's pocket: the ring a section would hang there,
// the space below it where a gate would lie, and the front notch.
module plug() {
    ring_solid();
    slab(-plug_h, plug_h) ch_rect(-(rim + joint_gap));
    translate([-(in_w / 2 + groove_d - joint_gap), -joint_gap - 0.01, -plug_h])
        cube([in_w + 2 * (groove_d - joint_gap), rim + 1, plug_h]);
}

// In the joint frame: z = 0 is the top section's top edge.
module cloud() {
    difference() {
        intersection() {
            translate([0, ch_d / 2, 0]) union() {
                for (p = puffs) puff(p);
                // fill between the puffs' centres, or gaps among them are
                // left as sealed pockets inside the cloud
                hull() for (p = puffs) translate([p[0], p[1], p[2]]) cube(0.01, center = true);
                // a flat core so the underside covers the whole pocket and
                // wraps the section's top as a skirt
                translate([0, 0, -plug_h]) linear_extrude(core_h + plug_h) offset(r = core_o)
                    square([ch_w, ch_d], center = true);
            }
            // nothing below the underside or behind the chimney's back
            translate([-500, ch_d - 1000, -plug_h]) cube(1000);
        }
        // room for the top section, less the plug that goes into it
        difference() {
            slab(-plug_h - 1, plug_h + 1) ch_rect(skirt_gap);
            plug();
        }
        // ... with a 45° roof over the gap round the section's top edge
        difference() {
            hull() {
                slab(-0.001, 0.001) ch_rect(skirt_gap);
                slab(skirt_gap, 0.001) ch_rect(0);
            }
            slab(-1, 2) ch_rect(0);
        }
    }
}

// A six-armed snowflake, `size` tip to tip, centred on the origin.
module snowflake(size) {
    r = size / 2;
    w = flake_w;
    circle(d = w * 2.4, $fn = 6);
    for (a = [0:60:300]) rotate(a) {
        translate([0, -w / 2]) square([r, w]);
        // a pair of branches part way out
        for (s = [-1, 1]) translate([r * 0.55, 0]) rotate(s * 50)
            translate([0, -w / 2]) square([r * 0.38, w]);
    }
}

// The front skin under each snowflake: what the flake's outline, pushed in
// from the front, meets within `flake_d` of the surface.
module flake_region() {
    difference() {
        intersection() {
            cloud();
            // union() matters: under --enable=lazy-union a bare for() here
            // would be intersected flake by flake, leaving nothing
            union() for (f = flakes) translate([f[0], 200, f[1]]) rotate([90, 0, 0])
                linear_extrude(400) rotate(f[3]) snowflake(f[2]);
        }
        translate([0, flake_d, 0]) cloud();
    }
}

// ---- Loose snowflakes ------------------------------------------------------
// For a printer with one filament, each snowflake prints on its own and
// presses into a pocket in the cloud's front. A loose flake is the same
// inlay as the colour version, but with a FLAT BACK: its front follows the
// cloud (flush), its back is a plane `flake_d` behind the surface at the
// flake's tips, where the puff curves back furthest. So it is flake_d thick at
// the tips and thicker towards the middle, and prints lying on that back,
// the curved front up. The pocket is the flake's outline grown by flake_gap,
// straight in from the front to that plane (plus flake_gap), so its walls are
// horizontal or vertical-ish slots no wider than an arm: they bridge.

/* [Loose snowflakes] */
flake_gap = 0.1;    // flake to pocket wall, per side, and behind its back (snug press fit)

// The front of puff p at (x, z), in the cloud's frame (y back), or a large
// number where the puff doesn't cover it.
function puff_front(p, x, z) =
    let(d2 = pow(x - p[0], 2) + pow(z - p[2], 2))
    d2 < p[3] * p[3] ? ch_d / 2 + p[1] - sqrt(p[3] * p[3] - d2) : 1e9;
// The puff a flake sits on: the one furthest forward at its centre.
function flake_puff(f) =
    let(fr = [for (p = puffs) puff_front(p, f[0], f[1])], m = min(fr))
    puffs[search(m, fr)[0]];
// How far the flake's outline reaches from its puff's centre, in the face.
function flake_reach(f) = let(p = flake_puff(f)) norm([f[0] - p[0], f[1] - p[2]]) + f[2] / 2;
// The flake's flat back: flake_d behind the puff's surface where the outline
// reaches furthest round it. Other puffs only add material in front, so the
// flake is at least flake_d thick everywhere.
function flake_back(f) =
    let(p = flake_puff(f))
    ch_d / 2 + p[1] - sqrt(p[3] * p[3] - pow(flake_reach(f), 2)) + flake_d;

for (f = flakes)
    assert(flake_reach(f) < flake_puff(f)[3] - 1, "snowflake reaches round the side of its puff");

// The flake's outline pushed straight through the cloud, front to back.
module flake_prism(f, o = 0)
    translate([f[0], 200, f[1]]) rotate([90, 0, 0])
        linear_extrude(400) offset(delta = o) rotate(f[3]) snowflake(f[2]);

// One loose snowflake, in the cloud's frame: the cloud inside its outline,
// in front of its back.
module loose_flake(f) intersection() {
    cloud();
    flake_prism(f);
    translate([-500, flake_back(f) - 1000, -500]) cube(1000);
}

// The pockets the loose flakes press into.
module flake_pockets() for (f = flakes) intersection() {
    flake_prism(f, flake_gap);
    translate([-500, flake_back(f) + flake_gap - 1000, -500]) cube(1000);
}

// Loose flake i (0-based) as it prints: back on the bed, front up, seen
// from above as from the front of the cloud, at its place across the cloud.
module flake_part(i) let(f = flakes[i])
    translate([f[0], 0, flake_back(f)]) rotate([-90, 0, 0]) translate([-f[0], 0, -f[1]])
        loose_flake(f);
