# car

A 3D-printable **car chassis with working mechanics**, 220 mm long. Turn the
steering wheel and the front wheels steer. Spin the engine and the rear wheels
drive. Everything is printed; the only extra is four 12 mm pieces of 1.75 mm
filament.

Test-printed: the parts fit and assemble. On a new printer or filament, print the
fit test below before the whole car.

## How it works

- **Steering.** The wheel turns a tilted column with a small gear on its end.
  The gear pushes a toothed rack sideways, and the rack swings both steering
  knuckles on their kingpins. Full lock is 57 degrees of the wheel to each side.
  The inner front wheel turns 26 degrees and the outer one 23, as on a real car.
- **Engine.** Four cylinders in line on a flat crankshaft: the outer two pistons
  rise while the inner two fall. Turn it with the starting handle at the front
  or with a thumb on the flywheel.
- **Drive.** The crankshaft runs back to a pair of bevel gears on the rear axle.
  Two turns of the engine make one turn of the wheels. Turning the handle
  clockwise, seen from the front, drives the car forward. Pushing the car makes
  the pistons move.

There is no clutch and no differential: the engine is always in gear, and both
rear wheels turn together. The handle pulls off when it is not needed.

## Parts

| Model | Part | Print | Stands on |
|---|---|---|---|
| `frame` | `frame` | 1 | its flat underside |
| `engine-block` | `engine-block` | 1 | its top, upside down |
| `crankshaft` | `crankshaft` | 1 | lying down |
| `conrod` | `conrod` | 4 | lying flat |
| `piston` | `piston` | 4 | its crown |
| `flywheel` | `flywheel` | 1 | flat |
| `starting-handle` | `starting-handle` | 1 | flat, grip up |
| `bevel-pinion` | `bevel-pinion` | 1 | its narrow end |
| `ring-gear` | `ring-gear` | 1 | its back, teeth up |
| `rear-axle` | `rear-axle` | 1 | lying down |
| `rear-wheel` | `left`, `right` | 1 each | outer face |
| `front-wheel` | `left`, `right` | 1 each | outer face |
| `knuckle` | `left`, `right` | 1 each | front face |
| `steering-rack` | `steering-rack` | 1 | its flat underside |
| `steering-pinion` | `steering-pinion` | 1 | flat |
| `steering-column` | `steering-column` | 1 | lying down |
| `steering-wheel` | `steering-wheel` | 1 | flat |
| `pins` | `kingpin` | 2 | lying down |
| `pins` | `bolt` | 6 | lying down |
| `pins` | `keeper` | 5 | lying down |

Every file is already in its print orientation. The longest part is the frame,
202 mm.

`lib/common.scad` holds every shared dimension and fit, `lib/gears.scad` the
teeth, `lib/wheel.scad` the wheel. `lib/assembly.scad` shows the whole car and
is not for printing; `steer` (-7.5 to 7.5) and `crank` (degrees) move it.

## Print settings

- 0.2 mm layers, 0.4 mm nozzle, 3 walls, 20 % infill, **no supports**.
- Pins, shafts, conrods and knuckles: 4 walls. PETG bends better than PLA for
  the hooks, but PLA should do.
- Do not scale the parts in the slicer: the clearances would scale too.
- Printed tyres slip on a smooth floor. TPU wheels, or a wide rubber band round
  each rear wheel, give grip.
- The ledges the hooks catch on, inside the wheels' hubs and on the engine block's
  feet, close in a few bridged layers, drawn for 0.2 mm. For another height change `layer_h` in
  `lib/common.scad`, and make `hub_ledge` a whole number of layers.

**Fit test.** Print `steering-column`, `steering-pinion`, `steering-wheel` and
one `keeper` first. The gear and the wheel should slide on by hand and click at
the end. If they will not go on, raise `shaft_slim` in `lib/common.scad`; if they
rattle, lower it. It changes only the shafts, so printed gears, wheels and the
frame stay good.

The front wheels should spin freely on the knuckles' stubs. If they are stiff,
raise `stub_slim` and print only the knuckles again.

## Print sequence

Print the car in three stages. Each one adds something that works, and nothing
already assembled has to come apart again. A stage may need more than one plate.
Anything already printed for the fit test counts towards stage 3.

| Stage | Parts (copies) | Assembly steps | What works after it |
|---|---|---|---|
| 1. Rear drive | `frame` (1), `crankshaft` (1), `flywheel` (1), `bevel-pinion` (1), `ring-gear` (1), `rear-axle` (1), rear wheel `left` (1) and `right` (1), `starting-handle` (1), `keeper` (3) | 1, 2, and 8 for the rear wheels and handle | the handle turns the rear wheels |
| 2. Engine | `engine-block` (1), `piston` (4), `conrod` (4), `bolt` (4), and four 12 mm pieces of filament | 3, 4 | the pistons move |
| 3. Steering | `steering-rack` (1), `steering-column` (1), `steering-pinion` (1), `steering-wheel` (1), knuckle `left` (1) and `right` (1), front wheel `left` (1) and `right` (1), `kingpin` (2), `bolt` (2), `keeper` (2) | 5, 6, 7, and 8 for the front wheels | the front wheels steer |

After stage 1, turn the handle before printing more: the rear wheels should turn
without jamming or skipping. Hold the crankshaft down near the front while you
do, because the engine block that normally does it is not there yet.

## Assembly

1. **Crankshaft.** From its rear end, slide on the flywheel, then lay the shaft
   into the frame, throws between the rails. Click the bevel pinion onto the
   end, narrow end backwards. Lock the bearing behind the flywheel with a keeper.
2. **Rear axle.** Slide the ring gear on, back against the axle's collar. Lay
   the axle in the frame with the **collar on the left** (the steering wheel's
   side), and lock it with two keepers.
3. **Engine block.** Set it over the crankshaft. Push four bolts up through the
   frame from below.
4. **Pistons.** Pin each conrod's small eye into a piston with 12 mm of
   filament. It is a loose fit; once the piston is in, the cylinder keeps the
   pin from sliding out. Turn the engine until the throws point straight up and
   down, drop each piston in from the top, open eye down, and push until it
   clicks.
5. **Rack.** Lay it across the frame behind the front beam, teeth up and on the
   left.
6. **Steering column.** Click on the pinion (the end with two collars) and the
   steering wheel. Centre the rack, lay the column in its two bearings, and lock
   it with two keepers.
7. **Front wheels.** Slip each knuckle over the end of the beam, arm backwards
   and on top. Push in the kingpin from above, then a bolt down through the arm
   and the rack.
8. **Wheels.** Push on all four until they click. The V of the tread points
   forward at the top of each wheel; if it points back, swap left and right. Slide the handle on the
   front, wide mouth first; its split hub springs open and grips the shaft. If it
   falls off or goes on too hard, change `press` in `starting-handle.scad`.

To take a wheel off, squeeze the two hooks in the middle of its hub together.

## License

[CC BY-NC 4.0](LICENSE).
