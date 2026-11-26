# CLAUDE.md — sock-blockers

Project-specific guidance for AI agents. The repo-root `CLAUDE.md` still
applies; the rules here are sock-blockers-only.

- One model, `models/blocker/blocker.scad`. The five shoe sizes are
  **variants** of one part selected by `size`, exported as
  `blocker-blocker-<36-37>.stl` and so on. They are not separate models.
- The outline is **traced from the user's product photo**, not designed.
  `outline.scad` is generated. The method: segment the five boards by colour
  (R−B > 40), trace each contour, normalise each to its own bounding box,
  align and average, then resample to 240 points. The lines, hole and label
  were picked off the 36/37 board. The user asked for exactly the photo's
  shape, so don't "improve" the curves by hand. Re-trace instead.
- Everything is in a unit box (x: heel back → toe tip, y: sole → tag top),
  scaled per size by `mm()` to `[W, H]`. Anything that must keep its size
  (hole, label, groove width) is placed at scaled coordinates but not scaled
  itself.
- **`--enable=roof` is required** for every render and export, because the
  chamfer is built with `roof()`. Use `method = "voronoi"`. `"straight"`
  produced a non-closed mesh at `$fn` 64/96 on this outline. A minkowski
  chamfer crashed CGAL.
- PNG previews need `--render`. Without it, preview mode drops the engravings.
- Known benign check output: `check_wall_thickness` flags near-zero "walls"
  at the label's mid-height. These are the wedge tips inside the glyph notches
  (the "3"), 0.6 mm deep on a solid board. `check_overhangs` reports one
  ~7 mm² near-flat region at z ≈ 0.6, made of the voronoi roof's sliver facets
  where the bottom bevel meets the straight side. Slicers don't see either.
- `pattern="honeycomb"` places whole cells only. `cell_ok()` tests 13
  sample points of each hexagon (centre, corners, edge midpoints) against the
  outline, the lines and the cuff side. Testing the circumcircle alone
  wasted about half the cells. `cells()` tries `phases`² grid offsets and
  keeps the fullest, which makes a render take about 12 s. Exports carry a
  `-honeycomb` suffix.
- Bed fit was computed against a 256 mm bed (see README). Re-derive the
  rotation table if the outline changes.
