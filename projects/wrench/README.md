# wrench

A **set of combination wrenches**: an open jaw at one end and a closed
six-point ring at the other. Each is one flat piece, printed lying down. One
file makes every size.

```
wrench/
  models/wrench/wrench.scad   # the wrench, one piece
  exports/                    # generated meshes (gitignored)
  previews/                   # generated .png renders (gitignored)
```

| Size | Length x width x thickness, mm |
| --- | --- |
| 8 | 101 x 23 x 4 |
| 10 | 126 x 29 x 4.5 |
| 12 | 152 x 35 x 5 |
| 13 | 164 x 38 x 5.5 |
| 14 | 177 x 41 x 5.5 |
| 17 | 215 x 49 x 6.5 |
| 19 | 240 x 55 x 7 |

- Both openings are 0.2 mm wider than the nut and run straight through the
  full thickness.
- The jaw is turned 15 degrees off the handle, like on a steel wrench, so
  flipping the wrench over gives a new grip in a tight spot.
- The size is engraved on the handle.

It is a plastic tool: good for hand-tight nuts, furniture and toys, not for
seized or torqued fasteners. Use the ring end when a nut is stiff, as it
holds all six corners.

## Parameters

In `models/wrench/wrench.scad`:

| Variable | Default | What it sets |
| --- | --- | --- |
| `af` | 12 | nut size across flats; every size below follows it |
| `clear` | 0.2 | added to `af` in both openings, in total |
| `thick` | 2 + `af` / 4, rounded up to 0.5 | thickness of the whole wrench |
| `length` | 10 x `af` | jaw centre to ring centre |
| `handle_w` | `af` | handle width |
| `open_r` / `ring_r` | 17/12 x `af` / `af` | outer radius of the open head / the ring |
| `jaw_reach` | `af` / 4 | how far the open head is stretched towards the jaw tips |
| `jaw_angle` | 15 | turn of the jaw off the handle's line |
| `fillet` | `af` / 2 | rounding where the heads meet the handle |
| `chamfer` | 0.6 | bevel round the outer edges |
| `relief` / `tip_r` | 0.4 / `af` / 10 | rounding in the openings' corners / of the jaw tips |
| `label_size` / `label_depth` | 0.54 x `af` / 0.6 | engraved size number |

Set `af` for any other size; a single value such as `thick` can still be
overridden on its own.

## Building

The whole set:

```
for af in 8 10 12 13 14 17 19; do
  openscad -D af=$af -o projects/wrench/exports/wrench-wrench-$af.stl \
    projects/wrench/models/wrench/wrench.scad
done
```

## Printing

- Flat on its back, label up. No supports, no brim.
- Strength comes from the walls: 4 or more perimeters and 40 % infill or
  higher. PETG or another tough filament holds up better than PLA.
- The 19 is 240 mm long: it fits a 256 mm bed along one side, and smaller
  beds only on the diagonal.
- If a nut does not go in, raise `clear` to 0.3. If it rattles, lower it to
  0.1.
