# clay-molds

**Cutter + stamp moulds for modelling clay** (play-doh, plasticine). Each
shape is a pair:

- a **cutter**: an open wall in the shape, with a flat flange to press on;
- a **stamp**: a solid plunger in the same shape. It slides into the cutter,
  presses a pattern of lines into the clay, then pushes the cut piece out.

```
clay-molds/
  lib/molds.scad             # the outlines, stamp patterns and shared sizes
  models/cutter/cutter.scad  # one cutter, `shape` picks which
  models/stamp/stamp.scad    # one stamp, `shape` picks which
  exports/                   # generated meshes (gitignored)
  previews/                  # generated .png renders (gitignored)
```

## Shapes

All shapes are **60 mm** across their widest point (`size`).

| `shape`     | Stamp pattern                         | Exports                                              |
| ----------- | ------------------------------------- | ---------------------------------------------------- |
| `heart`     | an inner heart 6 mm in from the edge  | `cutter-cutter-heart.stl`, `stamp-stamp-heart.stl`   |
| `star`      | a ray to each point (a faceted star)  | `cutter-cutter-star.stl`, `stamp-stamp-star.stl`     |
| `flower`    | a centre ring and a vein in each of 6 petals | `cutter-cutter-flower.stl`, `stamp-stamp-flower.stl` |
| `snowflake` | a hexagon in the hub, a line along each arm  | `cutter-cutter-snowflake.stl`, `stamp-stamp-snowflake.stl` |

To add a shape, write a `<name>_raw()` outline and a `pattern()` branch in
`lib/molds.scad`, and add it to `outline()`.

## How to use

1. Roll the clay out about 5 mm thick.
2. Hold the cutter flange-up and press its edge through the clay.
3. Put the stamp in from the flange side, ridges down, and press. The ridges
   print the pattern into the piece.
4. Lift the cutter and push the stamp all the way in. Its head stops on the
   flange when its face is 0.5 mm past the edge, which pushes the piece out.

## Parameters

In `lib/molds.scad`:

| Variable      | Default | What it sets                                      |
| ------------- | ------- | ------------------------------------------------- |
| `size`        | 60      | widest point of every shape (mm)                  |
| `corner_r`    | 1.2     | rounding of every corner of the outline           |
| `cutter_h`    | 18      | cutter height, flange face to cutting edge        |
| `edge_wall`   | 1.2     | wall thickness at the cutting edge (top 7 mm)     |
| `base_wall`   | 2.0     | wall thickness lower down, for stiffness          |
| `flange_w` / `flange_t` | 4 / 2.4 | pressing flange width outside the wall / thickness |
| `gap`         | 0.4     | stamp-to-cutter clearance per side                |
| `eject`       | 0.5     | how far the stamp face goes past the cutting edge |
| `head_over` / `head_t` | 3.5 / 3 | stamp head overhang past the shape / thickness |
| `ridge_w` / `ridge_h` | 1.2 / 1.0 | pattern ridge width / height              |

## Building

```
openscad -D 'shape="star"' -o projects/clay-molds/exports/cutter-cutter-star.stl \
  projects/clay-molds/models/cutter/cutter.scad
openscad -D 'shape="star"' -o projects/clay-molds/exports/stamp-stamp-star.stl \
  projects/clay-molds/models/stamp/stamp.scad
```

## Printing

- **Cutter**: flange down, cutting edge up. **Stamp**: head down, ridges up.
  Both print with no supports and no brim.
- About 72 x 72 mm on the bed, so a cutter and its stamp fit side by side.
- PLA is fine. The 1.2 mm edge cuts soft clay. It is not sharp.
