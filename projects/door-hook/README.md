# door-hook

A **decorative hook for an entrance door**, for whatever the season calls for:
a Christmas wreath, something spooky, spring flowers. It is a live-edge wooden
plaque with a knot in it. A twig grows out of the knot and is the hook, with
three leaves round its root. The flat back is stuck to the door with
double-sided tape.

```
door-hook/
  models/hook/hook.scad   # the hook, one piece
  exports/                # generated meshes (gitignored)
  previews/               # generated .png renders (gitignored)
```

## Size and load

- About 69 x 90 mm on the door, standing out 31 mm.
- Meant for **light decorations, under 0.5 kg, hung on a loop** of ribbon,
  string or wire. The twig leans up, so the loop slides down to its root,
  close to the door, where it pulls least on the tape.

## Parameters

In `models/hook/hook.scad`:

| Variable | Default | What it sets |
| --- | --- | --- |
| `plaque_w` / `plaque_h` / `plaque_t` | 56 / 90 / 6 | plaque size |
| `edge_wave` | 1.3 | how far the live edge wanders |
| `grain_pitch` / `grain_w` / `grain_d` | 3.6 / 1.2 / 0.6 | grain line spacing / width / depth |
| `twig_y` | -12 | height of the twig's root, from the plaque's middle |
| `twig_reach` | 25 | how far the twig stands out from the plaque's face |
| `twig_r` / `twig_tip_r` | 5.5 / 4.2 | twig radius at root / tip |
| `lean_root` / `lean_tip` | 0.15 / 0.88 | upward lean, rise per reach; keep under 1 so it prints without support |
| `leaves` | 3 leaves | direction, length, width, bend and height of each leaf |
| `leaf_edge` | 1.2 | thickness of a leaf's edge |
| `leaf_under` | 4 | how far the leaves taper in underneath |
| `accent` | false | true writes the hook as two colours |
| `leaf_color_z` | 4.4 | height the leaves turn green at |

## Building

```
openscad -o projects/door-hook/exports/hook-hook.stl \
  projects/door-hook/models/hook/hook.scad
```

### Two colours

Green leaves on brown wood, in two steps:

```
openscad --enable=lazy-union -D accent=true -o raw.3mf \
  projects/door-hook/models/hook/hook.scad
python3 tools/multicolor-3mf.py raw.3mf projects/door-hook/exports/hook-hook.3mf
```

It is one object with the wood on filament 1 and the leaves on filament 2.
Set those slots to the colours you want, and don't move the parts. The leaves
are green only from 4.4 mm up to their top at 9.1 mm, so about 24 layers of
0.2 mm hold both colours and need filament changes. The first 4.4 mm and the
rest of the twig are wood only.

## Printing

- Back on the bed, twig up. No supports, no brim.
- The load bends the twig across its layers, so use 4 walls or more.
- PETG or ASA for a door in the sun: PLA softens at about 55 °C, which a dark
  door can reach.

## Fixing to the door

1. Wipe the door and the hook's back with alcohol and let them dry.
2. Cover as much of the back as you can with outdoor double-sided foam tape,
   right up to the **top** edge. That is where the load tries to peel it off.
3. Press hard for half a minute, and leave it a day before hanging anything.
