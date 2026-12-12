# CLAUDE.md — clay-molds

Project-specific guidance for AI agents. The repo-root `CLAUDE.md` still
applies; the rules here are clay-molds-only.

- Two models, `cutter` and `stamp`: different components, so different
  models. The shapes are **variants** picked by `shape`, exported as
  `cutter-cutter-<shape>.stl` / `stamp-stamp-<shape>.stl`. Don't make a model
  folder per shape.
- Everything comes from `outline(shape)` in `lib/molds.scad`. The cutter's
  inside **is** the outline, and the stamp is the outline shrunk by `gap`, so
  they match by construction. Keep any new shape's narrowest part at least
  ~5 mm wide. The stamp loses 2 x `gap` there, and its ridges need room.
- The cutting zone (top `edge_len` of the cutter) must be a **thin wall
  everywhere** — never fill gaps there, a flat top presses clay instead of
  cutting it (the user caught this on the snowflake). Only the lower wall is a
  morphological *closing* (`fill`), so slots between neighbouring walls are
  just `edge_len` deep. A new shape must leave room for two edge walls plus a
  real gap between its neighbouring lobes/branches; reshape the outline rather
  than fill the edge.
- **Fit check** — the models call `cutter();` / `stamp();` at top level and
  each hard-codes `shape = "heart"`. So `use`-ing them in a harness silently
  tests the heart for every shape. Strip those lines (sed) and `include` the
  bodies, intersect the two in use position with the head lifted 0.05, and
  expect "top level object is empty". A `-D gap=-0.2` control must produce
  geometry.
- Known benign check output: `check_wall_thickness` at its default 1.2 mm
  flags the cutting edge and the ridges, which are exactly 1.2 mm by design.
  Use `--min-thickness 1.15` to see real problems.
