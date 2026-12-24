// Shared dimensions for the twist-launch flying disc — the numbers that tie
// the rotor, handle and rod models into one mechanism. Renders nothing on its
// own; every model includes it.

$fn = 48;

// ---------------------------------------------------------------------------
// The drive rod: a two-lobe ("peanut") section twisted into a helix.
// The rod does NOT turn: it is pulled straight down through the handle, and the
// rotor, whose hub bore is the same helix, is the nut that has to spin.
// ---------------------------------------------------------------------------

rod_lobe_r    = 3.6;   // radius of each lobe circle
rod_lobe_off  = 2.4;   // lobe centre offset from the rod axis
rod_env_r     = rod_lobe_r + rod_lobe_off;   // 6.0 — envelope radius
// Groove floor sits at sqrt(rod_lobe_r^2 - rod_lobe_off^2) = 2.68 from the axis.
rod_groove_r  = sqrt(rod_lobe_r * rod_lobe_r - rod_lobe_off * rod_lobe_off);

// Travel per full turn. The rotor is driven from the moment the rod moves until
// the tip leaves its hub, so the stroke is rod_h - rod_bar_h - handle_h = 136 mm
// and the pitch buys 136 / 35 = 3.9 turns.
rod_pitch     = 35;

// The shaft, bottom to top. z = 0 is the underside of the pull bar.
rod_bar_h     = 16;    // T-bar: the grip that is pulled
rod_bar_len   = 52;
rod_bar_w     = 18;
rod_bar_cap   = 3;     // chamfered top of the bar

// Plain, untwisted shank between the bar and the helix. With the bar pushed up
// against the handle it lies wholly inside the bore, so the rotor never meets
// it: it must stay shorter than handle_h.
rod_shank_h   = 57;

helix_z0      = rod_bar_h + rod_shank_h;                // 73
rod_helix_h   = 164;   // runs to the very top of the rod — no straight tip
rod_tip_cap   = 1.2;   // tapered lead-in, the last bit of the helix itself
rod_h         = helix_z0 + rod_helix_h;                 // 237
rod_twist_deg = 360 * rod_helix_h / rod_pitch;

// ---------------------------------------------------------------------------
// The shaft prints as three glued pieces. Splice heights are measured on the
// full rod. The bottom piece is the long one because it prints standing on the
// pull bar, which is a 52 x 18 mm footprint — the other two stand on a bare
// 12 mm section, so they are kept short.
// ---------------------------------------------------------------------------

splice_z      = [112, 175];   // pieces: 112 / 63 / 62 mm
// The peg is an OVAL lying along the lobe axis, not a scaled copy of the rod's
// own section. The section is 12 mm wide across the lobes but only 5.4 mm
// through the waist, so a peanut-shaped peg puts material exactly where there
// is none to spare: at 12.8 mm2 it already left only 1.21 mm of wall. An oval
// peg of 8.5 x 2.1 mm (the 8.8 x 2.4 socket below, less splice_gap) is both
// bigger (16.9 mm2) and kinder — 1.35 mm of wall, measured on the exported
// mesh, not the 1.48 mm the ideal section would give — and being 180-degree
// symmetric about the lobe axis it registers the phase just as unambiguously.
//
// It is twisted at the SAME rate as the helix. That is not decoration: a
// straight peg would rotate ~160 deg out of alignment with the shaft over its
// own depth and burst out through the groove waist. Twisting it makes the
// joint a coarse thread that screws together, self-registering in angle and
// depth at once.
splice_l      = 4.4;   // socket half-length, along the lobe axis
splice_w      = 1.2;   // socket half-width
splice_peg_h  = 16;    // long, for glue area on the flanks — see below
splice_seat   = 1;     // socket cut deeper than the peg, so it never bottoms
splice_gap    = 0.15;  // tight wall fit
// The joint MUST be glued. The peg is an alignment key: the launch torque is
// carried by the glued butt face (~63 mm2 at a ~4 mm mean radius) and by the
// peg's own 16 mm of glued flank, not by the peg in torsion.

// 2D cross-section of the rod, optionally grown by `gap` (for bores).
module rod_section(gap = 0) {
    union() {
        translate([ rod_lobe_off, 0]) circle(r = rod_lobe_r + gap);
        translate([-rod_lobe_off, 0]) circle(r = rod_lobe_r + gap);
    }
}

// ---------------------------------------------------------------------------
// Fits. Both joints slide: the rod runs freely through the handle, and the
// rotor spins down the helix without drag.
// ---------------------------------------------------------------------------

// 0.45 was not enough on a real print and the rotor had to be forced onto the
// tip. The plain radial gap is not the whole story: where the bore's two lobe
// circles cross it has a pair of REENTRANT corners, and a 0.4 mm nozzle cannot
// cut a sharp inside corner — it leaves a bead-radius fillet of material at
// exactly the two places the rod's waist ridge has to pass. The nominal gap is
// intact on the flanks and gone at the notches. So the fix is two-part: more
// gap, and `bore_relief_r` below to pocket the corners out of the way.
//
// 0.7 is deliberately loose: the only cost is a little backlash at the start.
hub_gap   = 0.70;   // rotor bore vs. rod helix — must run and release freely
bore_gap  = 0.50;   // handle bore vs. rod envelope

// Bore relief and lead-in, both rotor-side (built in models/rotor/rotor.scad).
// The relief circles sit on the bore's two reentrant corners and give the
// nozzle's unavoidable inside fillet somewhere to go.
bore_relief_r = 0.8;
// The lead-in is a 32 deg cone at the BOTTOM FACE ONLY, and it is small on
// purpose. Its job is not to guide the rod in — the rod tip has its own
// tapered cap for that — but to clear the squashed first layer (elephant
// foot), which narrows the bore exactly where the tip enters.
//
// It was 1.0 x 1.5 mm at both faces and both halves of that were wrong. At the
// top it flared to r = 7.7 against a hub that has already tapered to 8.3,
// leaving a 0.6 mm lip that the thickness probe did not sample; and the top
// face is the one the rod tip only ever exits, so it bought nothing. At the
// bottom it ate 23% of the hub's first-layer ring and cut the two lobe-axis
// blade roots off the bed. Keep it small.
bore_lead_r   = 0.5;   // radial flare at the bed face
bore_lead_h   = 0.8;   // axial depth of that flare

// ---------------------------------------------------------------------------
// Rotor
// ---------------------------------------------------------------------------

rotor_r     = 80;     // 160 mm disc

// The rim is a TAPERED hoop, thick at the plate and thin at the top, finished
// with a bullnose instead of a chamfered land. Mass is why: the rim is the
// single heaviest element and it sits at the largest radius on a part whose
// whole job is to leave the ground, so every 0.1 mm of wall is paid for in
// flight. The taper sheds a quarter of it while keeping the full first-layer
// ring (the thick end is the one on the bed) and the full tip shroud. The
// inner face leans out by only atan((rim_t0 - rim_t1) / rim_h) = 4.6 deg from
// vertical, far inside the self-supporting cone.
rim_t0      = 2.2;    // rim wall at the bed
rim_t1      = 1.4;    // rim wall at the top — also the bullnose diameter
rim_h       = 10;     // rim height — sits on the bed, shrouds the blade tips
hub_r       = 9.5;    // bore envelope is 6.7, so this is a 2.8 mm wall
hub_h       = 10;

// The blades are thin slanted walls standing on the bed: trailing edge on the
// plate, leading edge at blade_h. The pitch is a PRINT limit as much as an
// aerodynamic one — the underside leans (90 - pitch) from vertical, so anything
// under 45 deg needs support. The first rotor (9-20 deg, solid lens section)
// printed badly for exactly that reason and weighed 21 g in blades alone.
blade_n     = 6;
blade_t     = 1.0;    // plate thickness, measured square to the blade
blade_h     = 9;      // stays under rim_h so the rim shrouds the blades
blade_p0    = 60;     // pitch at the root, deg from horizontal
blade_p1    = 46;     // pitch at the tip; never below 45
blade_r0    = 7.5;    // inside the hub wall, clear of the bore
blade_r1    = rotor_r - 1.0;   // inside the rim wall
assert(min(blade_p0, blade_p1) >= 45, "blade underside would need support");

// ---------------------------------------------------------------------------
// Handle — sized for a child's fist, not the pencil-thin grip of the original.
// ---------------------------------------------------------------------------

// 85 mm rather than 100: a shorter handle lengthens the stroke one-for-one, and
// 85 mm is still far more than a child's fist needs.
handle_h     = 85;
handle_bore  = rod_env_r + bore_gap;   // 6.5

// The rotor sits and spins on this small raised seat. It lifts the rotor off
// the collar, so that only the hub touches: the blades' trailing edges are level
// with the hub's underside and would otherwise scrape the collar.
seat_r       = 9.5;
seat_h       = 3;

// The grip's outline: [height, half-depth, half-width], eased smoothly between
// rows. Depth runs from palm to fingertips. An oval sits in a closed hand better
// than a round bar and does not twist in it. It is the same front and back, so
// either hand fits any way round, and it has no finger grooves because those fit
// only one size of hand.
handle_grip = [
    [ 5, 19.5, 17.0],   // foot: stops the hand sliding off, and stands on the bed
    [19, 12.5, 10.5],   // little finger
    [41, 14.5, 11.8],   // palm swell
    [61, 12.5, 10.5],   // index finger and thumb
    [79, 20.0, 18.0],   // collar: the hand bears up against its curved underside
];
handle_foot_r  = 5;     // rounding of the foot; starts at 45 deg off the bed
handle_top_r   = handle_h - seat_h - 79;   // rounding of the collar's top edge
handle_lead    = 1;     // flare at the bottom of the bore, where the rod goes in
