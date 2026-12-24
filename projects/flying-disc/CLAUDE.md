# CLAUDE.md — flying-disc

Project-specific guidance for AI agents. This sits beside the repo-root
`CLAUDE.md` (which still applies); the rules here are flying-disc-only and win
where they add detail.

## Three models, five printed parts

One component per model, per the repo-root rule:

- `models/rotor/rotor.scad` — one part.
- `models/handle/handle.scad` — one part.
- `models/rod/` — **one** component that is simply too long for a bed, so it is
  one model in three parts: `lower.scad`, `middle.scad`, `upper.scad`, each a
  thin wrapper around `rod_piece(i)` in **`shaft.scad`** (the whole shaft's
  geometry, renders nothing). They glue into a single 237 mm rod.

Do not collapse these into one model just because they only work together, and
do not promote the rod's three parts into models of their own — they are pieces
of one component.

**Every dimension lives in `lib/common.scad`**, which all three models include;
the model files contain geometry and nothing else. Read `lib/common.scad`
first, then `models/rod/shaft.scad`.

## The three models are one mechanism — you cannot edit them independently

They are coupled through `rod_pitch` and the peanut section, which is why the
shared numbers sit in `lib/`:

- **`rod_section()` is shared.** It is the shaft's profile and, grown by
  `hub_gap` and twisted at `rod_pitch`, the rotor's hub bore.
- **The rod does not turn; the rotor does.** The rotor is a nut on the helix. It
  sits on the handle's `seat_r` ring and the rod is pulled straight through.
- **The launch stroke is `rod_h - rod_bar_h - handle_h`** (136 mm). Turns =
  stroke / `rod_pitch`.
- **`rod_shank_h` must stay below `handle_h`**, so the untwisted shank never
  reaches the rotor.
- **Handedness.** With the rod's positive `linear_extrude` twist, the rod moving
  down turns the rotor CLOCKWISE seen from above. So the blades' high leading
  edge is at -y on the +x blade. Mirroring one part alone drives the rotor down.
- **`seat_h` keeps the blades off the collar.** The trailing edges are level with
  the hub's underside; without the raised seat they would scrape.

## The helix runs to the very top — do not add a straight tip back

The user asked for this explicitly. The first version had a 24 mm straight tip,
a straight hub bore, and ball followers in the handle that turned the rod. That
mechanism needs the straight tip: on a helical tip a rotor at rest simply
unscrews off a turning rod before it spins up. It also locked solid 8 mm past
the stroke, and could not turn while a hand gripped the T-bar. So the followers
are gone and the bore is helical. Don't reintroduce either one.

The rod's `lower` and `middle` parts kept their geometry through that change.

## The splice: two traps, both already hit

`splice_*` in `lib/common.scad`, built in `models/rod/shaft.scad`. Both of
these were real bugs, caught only by the checks:

- **The peg is twisted at the helix's own rate, and must stay that way.** A
  straight peg rotates ~160° out of alignment with the shaft over its own depth
  and bursts out through the groove waist — the piece then exports with an extra
  topological handle (genus 2) and a wall measured at 0.27 mm. `splice_twist()`
  exists for this.
- **The peg is an OVAL along the lobe axis, not a scaled `rod_section()`.** The
  section is 12 mm across the lobes but 5.4 mm through the waist, so a peanut peg
  crowds the one direction with no room: it gave 1.21 mm of wall at 12.8 mm² of
  peg. The oval gives 1.35 mm at 16.9 mm². If you resize it, re-derive the wall
  numerically against the union-of-two-circles boundary — the analytic "waist
  minus waist" figure is wrong, because the closest approach is not on an axis.
- **`splice_root` sinks the peg 1.5 mm into the shaft.** Without it the peg meets
  the top face on a coplanar patch only, `union()` does not merge it, and the
  piece exports as two shells (genus −1) while still passing manifold checks.

## Verifying a change

Renders cannot see any of the failure modes in this model. After **any** edit to
`lib/common.scad` or to a mating surface, re-run all of it:

1. Export all five parts; run connectivity, wall-thickness and overhang checks on
   each.
2. **Expect wall-thickness false positives on the rod pieces.** The pieces are
   cut out of a twisted extrude, and the probe reports 0.05–0.35 mm at the cut
   planes (z ≈ 0 and the top face) where it measures across a face/wall corner.
   These are artifacts. To get the real number, slice the STL and trace the
   cross-section **loops**: the socket wall is the minimum distance between the
   outer loop and the socket loop, and it is 1.35 mm. Do not classify slice
   points by radius — the shaft's own waist is at r = 2.68, inside any threshold
   you would pick for the socket, and misclassifying it reports a phantom
   0.27 mm wall.
3. Re-run the interference exports from a scratch assembly file. Place
   the rod so that rod height `hr = rod_bar_h + handle_h + k` is at the rotor's
   underside (world z = `handle_h`), for `k` from 0 to about 125, and turn the
   rotor by `-(hr - helix_z0) * 360 / rod_pitch`. Include a rotor turned 60 deg
   too far as a positive control: it must collide.
   - `rod ∩ handle`, `rotor ∩ handle` and `rotor ∩ rod` must export **empty**.
   - The two splices export as **zero-thickness, zero-volume sheets** on the
     joint plane. That is the flush butt seat, not a jam — confirm with
     `check_interference.py`, do not "fix" it.
   - Also difference the whole shaft against the three reassembled pieces: the
     only leftover volume should be the two 0.15 mm clearance shells around the
     pegs. Anything else means a piece is missing geometry.

## The rotor's blades: thin leaning walls

`blade_t` 1.0 mm plates, trailing edge on the bed, leading edge at `blade_h`,
pitch 60 deg at the root to 46 deg at the tip. The first version's 9-20 deg solid
lens aerofoils weighed 21.5 g and **printed badly on a real print**, although
the overhang check had passed them as a "RAMP". The user asked for much lighter
blades at a self-supporting angle, so:

- **Never pitch below 45 deg** (`common.scad` asserts it). Shallow is better
  aerodynamics, but printability wins here.
- Chord follows from `blade_h` and pitch. Get more lift from `blade_n`, not from
  a shallower angle or a thicker section.
- The thickness check reports 0.00 mm at z = 9: those are the sharp corners of
  the slanted section, not thin walls. Measured mid-height it is 1.0 mm.

## The handle's grip

`handle_grip` in `common.scad` holds the oval outline, eased between rows by
`models/handle/handle.scad`. Keep both ends' flares (the hand pushes up on the
collar during a launch), the smooth curves, and the front/back symmetry. The
half-width must stay well above `handle_bore`: it leaves 4 mm of wall at the
narrowest. Changing `handle_h` changes the launch stroke.

## The rotor bore: a fit that CAD clearance alone does not describe

Confirmed on a real print — 0.45 mm of radial clearance was not enough and the
rotor had to be forced onto the tip, even though `intersection()` exported
empty. The gap was never the whole story: the bore's two lobe circles cross at
a pair of **reentrant corners**, and a 0.4 mm nozzle leaves a bead-radius
fillet in any inside corner. The nominal clearance therefore survives on the
flanks and vanishes at exactly the two notches the rod's waist ridge passes
through. An `intersection()` test cannot see this, because it models a
perfectly sharp corner that the printer will never produce.

So the bore is `rod_section(hub_gap)` **plus** `bore_relief_r` circles sunk
into both corners, **plus** a small `bore_lead_r` chamfer at the bed. Keep all
three. If you retune the fit, the relief matters more than the gap.

Also worth knowing before touching `hub_cutter()`: **watch the genus.** The
rotor is genus 7 (hub bore + six gaps between blades). On the first version
(genus 5), an attempt
at the lead-in flared both faces at 1.0 x 1.5 mm and dropped it to 3 — the
bottom flare had reached r = 7.7 and cut the two lobe-axis blade roots off the
bed. Connectivity, thickness and stability all still passed. Genus is the only
check that noticed, so treat an unexplained genus change as a real finding and
chase it before trusting the green board.

The same attempt also flared the **top** face, which left a 0.6 mm lip
against the hub's chamfered top — and the thickness
probe did not sample it. There is no top flare now and there should not be one:
the rod tip only ever *exits* the top, and it has its own tapered cap.

## Printability

- **All five parts are support-free and must stay that way.** Each splice
  socket's roof is coned to a point because the socket opens downward at the bed.
- Blades must stay below `rim_h` so the rim shrouds them.
- Cutters must not end **coplanar** with the face they cut — this cost a
  degenerate downward annulus once, when the rim's chamfer cutter was ended
  flush with the rim top. The rim no longer uses a cutter at all: it is
  `rotate_extrude`d from its own profile, which is also what lets the wall
  taper and the top finish as a bullnose. Don't reintroduce a difference-based
  rim.
- Keep the rod's `middle` and `upper` parts short. They stand on a bare 12 mm
  section (~54 mm² of contact); `lower` is the long one because it stands on
  the pull bar's 866 mm² footprint. If the shaft grows, add the length to
  `lower` via `splice_z`, not to the other two.
