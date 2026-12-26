# knitting-gauge

A **gauge ruler for knitting**: a square plate with a 10 x 10 cm window. Lay it
on a swatch and count the stitches and rows inside the window. The rulers along
two of its sides are for smaller swatches, and the holes tell a needle's size.

```
knitting-gauge/
  models/gauge/gauge.scad   # the gauge, one piece
  exports/                  # generated meshes (gitignored)
  previews/                 # generated .png renders (gitignored)
```

- 140 x 140 x 3 mm, window 100 x 100 mm.
- Rulers 0-10 cm with millimetre lines, starting at the window's lower left
  corner.
- 19 needle holes: 2 to 4 mm by quarters, 4.5 to 8 by halves, 9 and 10. A
  needle's size is the smallest hole it slides through.

## Parameters

In `models/gauge/gauge.scad`:

| Variable | Default | What it sets |
| --- | --- | --- |
| `window` / `margin` / `plate_t` | 100 / 20 / 3 | window side, plate width round it, thickness |
| `face_t` | 0.6 | face layer thickness, which is also the engraving depth |
| `tick_w` | 0.45 | width of the ruler lines |
| `num_size` / `lab_size` | 3.4 / 3 | height of the cm numbers / needle sizes |
| `hole_clear` | 0.2 | added to every needle hole's diameter; keep under 0.25 |
| `row_sizes` / `col_sizes` | 2-5 / 5.5-10 | needle sizes along the bottom / right side |
| `decimal` | `","` | decimal mark on the labels |
| `garland` | true | leaves and flowers over the window |
| `accent` | false | true writes two coloured solids |

## Building

```
openscad -o projects/knitting-gauge/exports/gauge-gauge.stl \
  projects/knitting-gauge/models/gauge/gauge.scad
```

Two colours, a green base under a white face:

```
openscad --enable=lazy-union -D accent=true -o raw.3mf \
  projects/knitting-gauge/models/gauge/gauge.scad
python3 tools/multicolor-3mf.py raw.3mf \
  projects/knitting-gauge/exports/gauge-gauge.3mf
```

The base is filament 1 and the face filament 2. The engraving goes right
through the face, so the base shows as the marks. The colours never share a
layer: it is **one filament change, at 2.4 mm**. The STL gives the same result
with a manual change at that height.

## Printing

- Flat on its back, engraving up. No supports, no brim.
- 0.4 mm nozzle, 0.2 mm layers (the colour change must fall on a layer), and
  the Arachne wall generator for the thin ridges between the mm lines.
- A dark base under a light face reads best. Printed in one colour, the marks
  are only grooves; rub some paint or crayon in to make them stand out.
- Check the window with callipers: it should be 100 mm. If a needle does not
  pass its own hole, raise `hole_clear` a little or ream the hole.
