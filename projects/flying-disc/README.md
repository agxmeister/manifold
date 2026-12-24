# flying-disc

A 3D-printable **twist-launch flying disc** — the playground toy where a spiral
rod is pulled through a handle and the rotor threaded on it spins up and flies
off the end.

**The rotor is 160 mm across, and one 136 mm stroke spins it through 3.9 turns
of the spiral.**

Three things are deliberately different from the toy this copies.

**The handle is a handle.** The original is a flat plastic tongue with a finger
loop — fine for an adult pinching it, awkward for a child. This one is
sized for a whole small fist: an oval grip, 25–29 mm deep and 21–24 mm wide,
with a gentle swell in the palm. It curves out into a collar above the hand and
a foot below it, so the hand cannot slip off either end. There are no finger
grooves, because those fit only one size of hand, and it is the same front and
back for left and right hands.

**You pull it, you don't push it.** The rod ends in a 52 mm **T-bar** below the
handle. Hold the handle in one hand, pull the T-bar down with the other. Pulling
is a much stronger motion than pushing a palm against the rotor, and it keeps
both hands well away from the disc as it spins up.

**The rotor is light and prints without support.** It weighs **19 g in PLA**
(the first version was 34 g). The six blades are plates only 1 mm thick, about
6 g together instead of 21 g. Each stands on the print bed on its trailing edge
and rises at 60° near the hub, easing to 46° at the rim, so it prints as a
leaning wall. The first version had shallow 9–20° blades, which printed badly.

Three models, because there are three components. The rod is one component that
happens to be too long for a bed, so it is one model printed in three parts.

```
flying-disc/
  lib/
    common.scad      # the dimensions tying the three models into one mechanism
  models/
    rotor/
      rotor.scad     # part: the 160 mm lifting disc              (print 1)
    handle/
      handle.scad    # part: the grip and the rotor's seat        (print 1)
    rod/
      lower.scad     # part: T-bar + shank + first helix          (print 1)
      middle.scad    # part: helix                                (print 1)
      upper.scad     # part: helix, to the very end               (print 1)
      shaft.scad     # the whole shaft, cut into those three parts (renders nothing)
  exports/           # generated meshes (gitignored): rotor-rotor.stl, ...
```

## Parts

| Model    | Part     | Print size (as exported) | Prints on               |
| -------- | -------- | ------------------------ | ----------------------- |
| `rotor`  | `rotor`  | 160.0 x 160.0 x 10.0 mm  | hub, rim and blades     |
| `handle` | `handle` | 40.0 x 36.0 x 85.0 mm    | its foot                |
| `rod`    | `lower`  | 51.9 x 18.0 x 128.0 mm   | the pull bar            |
| `rod`    | `middle` | 12.0 x 12.0 x 79.0 mm    | its splice face         |
| `rod`    | `upper`  | 12.0 x 12.0 x 62.0 mm    | its splice face         |

The rod's three parts **glue** into one 237 mm shaft. Nothing else glues and
nothing screws.

## How it works

The rod is not round. Its cross-section is two overlapping circles — a peanut,
12 mm across the lobes — twisted once every 35 mm. The spiral runs to the very
top of the rod; there is no straight tip.

The rotor's hub is bored to that same spiral, so the rotor is a nut on a very
coarse thread. It sits on a small raised ring on top of the handle. Pull the rod
down **without turning it** and the rotor has to spin. The rod drives it until
the tip leaves the hub, and at that moment the rotor is free and flies off.

The handle's bore is plain and round: it only guides the rod. Below the spiral
is a 57 mm plain shank, which stays inside the handle, then the T-bar.

The stroke is fixed by the geometry at

```
rod_h − rod_bar_h − handle_h  =  237 − 16 − 85  =  136 mm
```

which at a 35 mm pitch is 3.9 turns. A tighter pitch gives more turns for a
harder pull. Shortening the handle lengthens the stroke one-for-one.

## Fits

| Joint                | Gap     | Why                                             |
| -------------------- | ------- | ----------------------------------------------- |
| rotor hub / rod helix | 0.70 mm | must run down the spiral and leave it freely    |
| handle bore / rod    | 0.50 mm | the rod has to slide freely under a hard pull   |
| rod splice peg/socket| 0.15 mm | tight wall fit; the joint is glued              |

The rotor bore is not simply the rod's section grown by 0.70 mm. Where the two
lobe circles cross, the bore has a pair of **reentrant corners**, and a 0.4 mm
nozzle cannot cut a sharp inside corner — it leaves a bead-radius fillet at
exactly the two spots the rod's waist ridge must pass, so the nominal clearance
survives on the flanks and disappears at the notches. This is what made the
first print too tight to assemble. Two small features fix it: a **0.8 mm relief
circle** sunk into each corner to give that fillet somewhere to go, and a
**0.5 x 0.8 mm chamfer** at the bottom of the bore to clear the squashed first
layer where the rod tip enters.

All were verified by exporting `intersection()` of the mating parts in their
assembled pose. Rod/handle and rotor/rod come out empty along the whole stroke. The two splices come
out as zero-thickness, zero-volume sheets on the joint plane — that is the flush
butt seat, not a collision, confirmed with `check_interference.py`.

## The rod splice

The shaft is modelled whole and then cut, so the helix is continuous across the
joints by construction rather than by arithmetic. Each joint is an **oval peg**,
8.5 x 2.1 mm and 16 mm long, in a matching socket.

Two things about it are worth knowing before changing anything:

- **It is an oval, not a small copy of the rod's section.** The section is 12 mm
  wide across the lobes but only 5.4 mm through the waist, so a peanut-shaped
  peg puts material exactly where there is none to spare — at 12.8 mm² it left
  only 1.21 mm of wall. The oval is both bigger (16.9 mm²) and kinder: 1.35 mm
  of measured wall at its thinnest.
- **It is twisted at the same rate as the helix.** A straight peg would rotate
  ~160° out of alignment with the shaft over its own depth and burst out through
  the groove waist. Twisting it makes the joint a coarse thread: the pieces
  **screw together**, and because the oval shares the shaft's own 180° symmetry
  they can only seat at the correct angle and depth. There is no wrong way to
  assemble it, and no alignment to measure.

**Glue the splices.** The peg is an alignment key. The launch torque is carried
by the glued butt face (~63 mm² at a ~4 mm mean radius) and by the peg's 16 mm
of glued flank, not by the peg in torsion. Any gap-filling CA or epoxy is fine;
apply it, screw the joint home, and let it set with the shaft rolled straight on
a flat surface.

## Printing

PLA or PETG, 0.4 mm nozzle, 0.2 mm layers, 3 perimeters. No part needs support.

- **handle** — on its foot, as exported.
- **rod / lower** — support-free, standing on the pull bar. The bar's flat
  underside is an 866 mm² footprint, so despite being the tallest piece at
  128 mm this is the most stable print of the set.
- **rod / middle and upper** — support-free, standing on their splice faces
  (a bare 12 mm section, ~54 mm² of contact). **Use a brim on these two.** Each
  socket is a blind hole opening downward at the bed; its roof is coned to a
  point so it prints itself instead of needing to bridge.
- **rotor** — print flat, as exported. Hub, rim and all six blades start on the
  bed. The blades' undersides lean at most 44° from vertical, so leave support
  off.

Rotor and rod belong together: the rod's twist turns the rotor clockwise seen
from above, and the blades are pitched to lift in that direction. Don't mirror
one without the other.

## Assembly

1. Screw and glue the three rod pieces together, lower to upper. Let it set
   straight.
2. Feed the rod **up through the handle from below**, tip first — the T-bar
   cannot pass the bore — until the bar meets the handle.
3. Put the rotor on the top of the rod, **blades' sharp lower edges down** (the
   way it printed), and let it spin down the spiral until it sits on the handle.

To launch, hold the handle in one hand and pull the T-bar straight down with the
other, all the way out of the rotor.

The rotor should run down the spiral under its own weight or with a light
touch. If it has to be forced, the fit is too tight and the launch will suffer.

## Safety

It is a 160 mm disc thrown into the air by a child, so: outdoors, eyes up, and
away from faces. The rim's top is a full bullnose round and the blades are
enclosed by the rim, which is what the rim is for — the blade tips never present
an exposed edge.

## License

The models in this project are licensed **CC BY-NC 4.0** — see `LICENSE`.
