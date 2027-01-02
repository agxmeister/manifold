# marker-holder

A **cup for markers and pencils**. Three designs look woven from twigs, one is
for New Year and Christmas:

- **cup** - a closed basket: upright stakes, one twig per row passing in front
  of one stake and behind the next, a twisted rope as the foot and the rim. The
  weave shows inside as well. The twigs have a wood grain.
- **open-cup** - only upright twigs with empty space between them. Each twig
  crosses its left and right neighbour in turn, once in front and once behind.
  The foot and the rim are the same rope.
- **tapered-cup** - like the open cup, but narrow at the bottom, with thinner
  gaps and no two twigs alike: each has its own thickness, bends, knots and
  buds, and crosses its neighbours at random heights.
- **winter-cup** - wide at the bottom and narrower at the top, so it stands
  firmly. Fir trees with stars in snow drifts round a closed wall, snowflakes
  cut right through it, the same rope as the foot and the rim. Two sizes.

```
marker-holder/
  models/cup/cup.scad             # the closed basket, one piece
  models/open-cup/open-cup.scad   # the open one, one piece
  models/tapered-cup/tapered-cup.scad   # the tapered one, one piece
  models/winter-cup/winter-cup.scad     # the New Year one, one piece
  lib/tube.scad                   # the mesh of a twig or a rope strand
  exports/                        # generated meshes (gitignored)
  previews/                       # generated .png renders (gitignored)
```

The twig cups are 100 mm tall. The closed cup is about 100 mm across and the open one
94 mm, both 76 mm clear inside. The tapered one is 74 mm across at the foot and
96 mm at the rim, 58 and 80 mm clear inside.

The winter cup:

| `size` | Height | Across the foot | Clear inside, bottom / rim |
| --- | --- | --- | --- |
| `standard` | 100 mm | 102 mm | 92 / 71 mm |
| `big` | 130 mm | 132 mm | 120 / 91 mm |

## Parameters

In `models/cup/cup.scad`:

| Variable | Default | What it sets |
| --- | --- | --- |
| `height` / `inner_d` | 100 / 76 | total height, clear width inside at the bottom |
| `flare` | 3 | how much the radius grows towards the rim |
| `floor_t` / `core_t` | 2.4 / 1.6 | floor thickness, wall between the twigs (the thinnest wall) |
| `stakes` / `rows` | 18 / 15 | upright twigs (must be even), woven rows |
| `stake_r` / `twig_t` / `weave` | 2.2 / 1.7 / 1.9 | stake radius, twig half thickness, how far a twig swings out and in |
| `rope_strands` / `rope_turns` | 3 / 9 | twigs in the rope, twists round the cup |
| `wobble` / `taper` / `knots` | 0.45 / 0.22 / 3 | how irregular the twigs are |
| `seed` | 11 | another number gives other twigs |
| `grain_d` / `grain_pitch` / `grain_wander` | 0.45 / 1.6 / 0.5 | wood grain: depth (0 = smooth twigs), distance between the lines, how far they stray |
| `max_slope` | 0.95 | steepest overhang; undersides are cut back to it |

When changing the height, change `rows` with it: a row about 5-6 mm high looks
right.

In `models/open-cup/open-cup.scad`:

| Variable | Default | What it sets |
| --- | --- | --- |
| `height` / `inner_d` / `floor_t` | 100 / 76 / 2.4 | total height, clear width inside, floor thickness |
| `twigs` | 24 | upright twigs; even, and a multiple of `rope_strands` |
| `twig_r` | 2.3 | radius of a twig |
| `swings` | 2 | crossings up each twig; 3 looks more woven, 2 more upright |
| `cross` / `depth` | 0.52 / 1.5 | sideways swing in twig spacings, swing out and in at a crossing |
| `wander` / `taper` / `knots` | 0.5 / 0.1 / 2 | how irregular the twigs are |
| `seed` | 4 | another number gives other twigs |

The console prints the gap between twigs at the foot and the rim, and the
steepest lean; keep the lean under 45 degrees.

In `models/tapered-cup/tapered-cup.scad`:

| Variable | Default | What it sets |
| --- | --- | --- |
| `height` / `bottom_d` / `top_d` | 100 / 58 / 80 | total height, clear width inside at the bottom / top |
| `twigs` | 36 | upright twigs; even, and a multiple of `rope_strands`. More = smaller gaps |
| `twig_r_min` / `twig_r_max` | 1.8 / 2.5 | radius of the thinnest / thickest twig |
| `levels` / `miss` | 3 / 0.18 | crossings up each twig, share of them where the twigs miss (never twice in a row on one twig) |
| `level_jitter` / `side_jitter` / `bend` | 5.5 / 0.2 / 0.75 | how uneven the paths are |
| `knots` / `knot_h` / `bud_h` | 3 / 0.6 / 1.1 | knots on a twig, height of the biggest knot and bud |
| `seed` | 7 | another number gives another cup |

After changing the randomness or the seed, check that the export is one piece
and that the slicer shows no steep overhangs.

In `models/winter-cup/winter-cup.scad` (the picture is drawn in millimetres of
the standard size and grows with the cup; the wall, the floor and `web` do not):

| Variable | Default | What it sets |
| --- | --- | --- |
| `size` / `big` | "standard" / 1.3 | which size, and how much bigger the big one is |
| `std_height` / `std_bottom_d` / `std_top_d` | 100 / 92 / 76 | height, clear width inside at the bottom / top; the rim's rope takes about 5 mm of the top |
| `wall_t` / `floor_t` | 2.2 / 2.6 | wall and floor thickness |
| `tall` / `small` | 5 numbers each | heights of the tree tops |
| `tree_h` / `needle_d` / `star_h` / `drift_h` | 2.1 / 0.4 / 1.9 / 1.6 | how far trees stand out, depth of their needle lines, stars, snow drifts |
| `flake_r` / `flakelet_r` / `web` | 10.5 / 5 / 1.2 | size of the snowflakes, thinnest bridge inside a big one |
| `rope_turns` | 11 | twists of the rope round the cup |

## Building

```
openscad --export-format binstl -o projects/marker-holder/exports/cup-cup.stl \
  projects/marker-holder/models/cup/cup.scad
openscad --export-format binstl -o projects/marker-holder/exports/open-cup-open-cup.stl \
  projects/marker-holder/models/open-cup/open-cup.scad
openscad --export-format binstl -o projects/marker-holder/exports/tapered-cup-tapered-cup.stl \
  projects/marker-holder/models/tapered-cup/tapered-cup.scad
for s in standard big; do
  openscad --export-format binstl -D "size=\"$s\"" \
    -o projects/marker-holder/exports/winter-cup-winter-cup-$s.stl \
    projects/marker-holder/models/winter-cup/winter-cup.scad
done
```

## Printing

- Standing on its foot, as exported. No supports, no brim.
- 0.4 mm nozzle, 0.2 mm layers, 3 walls, 10-15 % infill. Not vase mode.
- Wood-filled or matt brown filament suits the twig cups best.
- The winter cup's snowflake slots are bridged by the slicer; keep supports off.
- The open and the tapered cup print as thin columns: use 4 walls so the twigs come out
  solid, and slow down if they wobble. The rim bridges the 5-7 mm between
  twigs, so its underside may be a little rough. Expect some stringing; dry
  filament helps.
