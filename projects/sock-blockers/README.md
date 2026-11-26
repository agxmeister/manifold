# sock-blockers

Flat, sock-shaped **sock blockers**: boards you pull a freshly washed
hand-knit sock over so it dries in shape. Each one is a 3 mm board with a hang
hole, the EU shoe size engraved on the tag, and engraved lines marking the
cuff, heel and toe, like the familiar wooden sets.

```
sock-blockers/
  models/
    blocker/blocker.scad   # one board, `size` picks which (print 1 per sock)
    blocker/outline.scad   # the traced outline + line/hole/label positions
  exports/                 # generated meshes (gitignored)
  previews/                # generated .png renders (gitignored)
```

## Sizes

| `size`  | Height x width (mm) | Export                       |
| ------- | ------------------- | ---------------------------- |
| `28/29` | 210 x 110 (child)   | `blocker-blocker-28-29.stl`  |
| `36/37` | 250 x 150           | `blocker-blocker-36-37.stl`  |
| `38/39` | 260 x 160           | `blocker-blocker-38-39.stl`  |
| `40/41` | 270 x 170           | `blocker-blocker-40-41.stl`  |
| `42/43` | 280 x 180           | `blocker-blocker-42-43.stl`  |
| `44/45` | 290 x 190           | `blocker-blocker-44-45.stl`  |

The outline is **traced from the product photo**. All five boards in the
photo were traced, scaled to the same box and averaged. They agree to within
3.5 %, because the photo draws one shape five times. The engraved lines and
the hole and label positions were picked off the same photo. That one shape
is stretched to each size's height and width. The hole and the label keep
their own size.

The child size 28/29 is not in the photo. It carries the set's 10 mm per
size step down four steps from 36/37.

Print **two of a size** for a pair.

## Parameters

At the top of `models/blocker/blocker.scad`:

| Variable     | Default  | What it sets                               |
| ------------ | -------- | ------------------------------------------ |
| `size`       | `"36/37"`| which size (a label from the `sizes` table)|
| `thickness`  | 3        | board thickness (mm)                       |
| `chamfer`    | 0.6      | 45° edge bevel top and bottom (mm)         |
| `hole_d`     | 8        | hang hole (mm)                             |
| `groove_w` / `groove_d` | 0.8 / 0.6 | engraved lines (mm)          |
| `label_size` / `label_d` | 9 / 0.6  | engraved size label (mm)      |
| `pattern`    | `"solid"`| `"solid"` board, or `"honeycomb"` holes    |
| `cell` / `web` | 12 / 3 | honeycomb hexagon across flats / bar between them (mm) |
| `rim` / `keep` | 6 / 3  | honeycomb solid band along the edge / either side of each line (mm) |

### Honeycomb

`pattern = "honeycomb"` cuts hexagonal holes through the board, which makes
it lighter and lets the sock dry from both sides. Only whole hexagons are
cut. Each one stays `rim` from the edge and `keep` from every engraved line,
so the lines stay unbroken. The tag above the cuff line stays solid. The
hole edges get the same 45° bevel as the outline, so they don't catch yarn.
The grid's offset is picked from 16 tries to fit the most cells, so each
size gets its own layout. Export it with a `-honeycomb` suffix:

```
openscad --enable=roof -D 'size="40/41"' -D 'pattern="honeycomb"' \
  -o projects/sock-blockers/exports/blocker-blocker-40-41-honeycomb.stl \
  projects/sock-blockers/models/blocker/blocker.scad
```

Add a size by adding a `[label, height, width]` row to `sizes`.

## Building

The edge bevel uses OpenSCAD's `roof()`, so every export needs
`--enable=roof` (a 2026 development snapshot):

```
openscad --enable=roof -D 'size="40/41"' \
  -o projects/sock-blockers/exports/blocker-blocker-40-41.stl \
  projects/sock-blockers/models/blocker/blocker.scad
```

## Printing

- Prints flat on its back, engraving up. No supports and no brim needed.
  The bottom bevel is a 45° ramp.
- **Bed fit on a 256 x 256 mm bed:** 28/29 and 36/37 fit straight. Every larger size
  is taller than the bed, so turn it in the slicer:

  | Size  | Turn it by      | Footprint at the first angle |
  | ----- | --------------- | ---------------------------- |
  | 38/39 | 8.5° to 39.5°   | 172 x 249 mm                 |
  | 40/41 | 14° to 33.5°    | 195 x 250 mm                 |
  | 42/43 | 18.5° to 29°    | 219 x 250 mm                 |
  | 44/45 | 22.5° to 25°    | 243 x 249 mm                 |

  The ranges keep the board inside 250 mm, which leaves 3 mm on each side.
  44/45 fits best at about 24° (246 x 246 mm).
- 3 walls and 15–20 % infill are plenty. PETG takes warm, wet wool better
  than PLA does.
