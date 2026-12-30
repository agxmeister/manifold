// Every dimension the car's parts share, and the few shapes they have in common.
// Renders nothing on its own.
//
// Car frame: +x forward, +y left, +z up. x = 0 is the front axle, y = 0 the
// middle of the car, z = 0 the ground.

$fn = 64;

// ---- Whole car ----
wheel_r   = 30;
wheelbase = 160;
axle_z    = wheel_r;     // wheels, crankshaft and rear axle share this height
rear_x    = -wheelbase;
outer_y   = 71.5;        // outer face of all four wheels

// ---- Fits (per side) ----
run_gap   = 0.3;    // anything that turns
hex_gap   = 0.12;   // hub's hexagonal hole, over the shaft's nominal size
grip_gap  = 0.17;   // the same for the removable starting handle: loose, its
                    // split hub keeps it on
shaft_slim = 0.13;  // shafts are this much under nominal, so a hub that turns with
                    // its shaft has hex_gap + shaft_slim = 0.25. Raise it if the
                    // parts will not slide on, lower it if they rattle: only the
                    // shafts have to be printed again.
pin_gap   = 0.25;   // pin in its hole
face_gap  = 0.2;    // sideways play between a shoulder and its bearing

// ---- Shafts: hexagons lying on a flat, so they print strong and unsupported ----
shaft_seat = 8;     // crankshaft and rear axle, nominal size across flats
shaft_af  = shaft_seat - 2 * shaft_slim;
shaft_jr  = 4.3;    // the hexagon's corners are rounded to this where it runs
stub_af   = 9.7;    // front wheel stubs
stub_jr   = 5.35;   // nominal; the wheel's bore is run_gap over it
stub_slim = 0.2;    // stubs are this much under nominal, so a front wheel turns with
                    // run_gap + stub_slim = 0.5. Raise it if the wheels still turn
                    // stiffly: only the knuckles have to be printed again.
stub_r    = stub_jr - stub_slim;
stub_play = 0.5;    // front wheel's play along its stub
col_seat  = 6;      // steering column, nominal
col_af    = col_seat - 2 * shaft_slim;
col_jr    = 3.25;
bore_r    = shaft_jr + run_gap;

// ---- Pins ----
bolt_r      = 2.7;    // kingpins, engine bolts, tie bolts
bolt_hole   = bolt_r + pin_gap;
bolt_head_r = 4.4;
keeper_r    = 2;      // pins that lie across a bearing and keep its shaft in
keeper_hole = keeper_r + 0.2;
bolt_grip   = 12.5;   // engine foot + rail, and also steering arm + rack
keeper_grip = 20.4;

// ---- Frame ----
frame_z   = 16;           // underside
rail_top  = 22;
rail_in   = 19;           // rails span |y| = 19..28
rail_out  = 28;
frame_x0  = 12;           // front end
frame_x1  = -189.5;       // rear end
beam_top  = 42;           // front axle beam
beam_hx   = 5.5;

// ---- Front suspension ----
king_y    = 42;
boss_r    = 5.7;
lug_t     = 5.6;
lug_gap   = 0.4;
lug_top0  = beam_top + lug_gap;        // upper lug and steering arm: 42.4..48
lug_top1  = lug_top0 + lug_t;
lug_bot1  = frame_z - lug_gap;         // lower lug: 10..15.6
lug_bot0  = lug_bot1 - lug_t;
king_grip = lug_top1 - lug_bot0;
spine_y0  = king_y + boss_r + 0.5;     // 48.2
spine_y1  = spine_y0 + 4.8;            // 53
front_in  = spine_y1 + 0.5;            // front wheel's inner face, as the wheel is drawn
front_out = 0.5;                       // the stub holds the wheel this much further out,
                                       // so that it can lean without rubbing the spine

// ---- Steering ----
arm_x     = 16;     // tie bolts sit this far behind the kingpins
arm_out   = 3;      // and this far outboard: the inner wheel turns more
rack_s    = 7.5;    // rack travel each way
rack_z0   = 35.5;   // clears the crankshaft passing underneath
rack_z1   = 41.9;
rack_w    = 8;
rack_pad_w = 11;
guide_y   = 28;     // outer faces of the rack's guides; the pads stop on them
rack_pad_y = guide_y + rack_s + 0.4;
st_m      = 1.25;   // module
st_z      = 12;     // pinion teeth
st_pa     = 25;
st_pr     = st_m * st_z / 2;           // 7.5
st_face   = 10;
st_backlash = 0.45;
st_sep    = 0.25;   // rack's teeth sit this much lower than theory asks
col_y     = 15.5;
col_tilt  = 15;
pitch_z   = 42.5;   // rack's pitch plane at x = -arm_x
col_x0    = -arm_x + st_pr * sin(col_tilt);
col_z0    = pitch_z + st_pr * cos(col_tilt);
// along the column, measured from the middle of the pinion
brg1_s    = [7.5, 14.5];
brg2_s    = [100.7, 107.7];
swheel_s  = brg2_s[1] + 0.6;
swheel_h  = 8;
swheel_r  = 19;
col_keep  = col_seat / sqrt(3) + 0.3 + keeper_r;   // keeper's height over the axis

// ---- Engine: four in line, flat crank (outer pistons up, inner ones down) ----
eng_x     = -69;
cyl_pitch = 16;
throw     = 7;
rod_l     = 25;
bulk_in   = 31;     // bulkheads span 31..40 from the engine's middle
bulk_out  = 40;
cyl_r     = 7.1;
piston_r  = cyl_r - 0.25;
bank_z0   = 44;
bank_z1   = 67;
bank_hy   = 10;
foot_y    = 23.6;                      // engine bolts
foot_seat = frame_z + bolt_grip;       // 28.5
crankpin_l = 7.5;
rod_t     = 5;
wrist_d   = 1.75;   // a piece of filament
wrist_gap = 0.65;   // its hole in the piston is this much wider: it prints lying
                    // down, so it closes up. The cylinder keeps the pin in.
piston_up = 9;      // crown above the wrist pin
piston_dn = 5;
cyl_u     = [-24, -8, 8, 24];
cyl_s     = [1, -1, -1, 1];
function piston_z(a, s) = axle_z + s * throw * cos(a)
                        + sqrt(rod_l * rod_l - pow(throw * sin(a), 2));

// ---- Drive line ----
tail_x    = [-133.4, -125.4];   // rear crankshaft bearing
fly_x     = [-124.9, -117.3];
fly_r     = 18;
bv_m      = 1.8;
bv_zp     = 12;     // pinion
bv_zr     = 24;     // ring: the engine turns twice per turn of the wheels
bv_pa     = 25;
bv_rp     = bv_m * bv_zp / 2;   // 10.8
bv_rr     = bv_m * bv_zr / 2;   // 21.6
bv_toe    = 0.71;
bv_backlash = 0.6;
bv_sep    = 0.95;    // ring's teeth sit this much further back than theory asks
ded       = 1.45;   // tooth depth below the pitch line, in modules: the shafts
                    // can lean towards each other by all of their play
ring_r    = 22.6;
ring_back = 16;     // ring's back face, from the middle of the car
rear_in   = 46;     // rear wheel's inner face
hub_out   = 66;     // rear hub's outer face; the axle's hooks sit beyond it
layer_h   = 0.2;    // the wheels' ledges are built for this layer height
hub_ledge = 5.6;    // depth of the pocket for the hooks, in whole layers: at least
                    // outer_y - hub_out
pocket_r  = 6.8;
ax_block_hx = 10.2;
ax_keep   = axle_z + shaft_seat / sqrt(3) + 0.3 + keeper_r;
crank_x0  = 26;
handle_x  = [13, 25];
handle_r  = 22;

// ---------------------------------------------------------------------------
// Shapes. Shafts run along +x and are printed as they lie, z = -af/2 on the bed.
// ---------------------------------------------------------------------------
module hex2d(af, gap = 0) circle(r = (af / 2 + gap) / cos(30), $fn = 6);

// Shaft's own section: a hexagon with its two edges on the bed bevelled, because a
// squashed first layer would bulge there and jam in the hubs.
module shaft2d(af, foot = 0.35) intersection() {
    hex2d(af);
    let (w = af / 2 * tan(30) - foot, h = -af / 2)
        polygon([[-w, h], [w, h], [w + 2 * af, h + 2 * af], [-w - 2 * af, h + 2 * af]]);
}

module sect2d(af, r) intersection() {
    shaft2d(af);
    circle(r = r, $fn = 96);
}

module along_x(x0, x1) translate([x0, 0, 0]) rotate([90, 0, 90])
    linear_extrude(x1 - x0) children();

module hexbar(x0, x1, af) along_x(x0, x1) shaft2d(af);
module journal(x0, x1, af, r) along_x(x0, x1) sect2d(af, r);

// Collar with the shaft's own flat, so that it lies on the bed with it.
module collar(x0, x1, af, r) along_x(x0, x1) intersection() {
    circle(r = r);
    square([4 * r, af], center = true);
}

// Split end with two hooks. children(0) is the shaft's 2D section. The hooks are
// the same section pushed out by `hook`, so pressed together they pass any bore
// the shaft passes. They bend along the layers, which is the strong way. The last
// 0.7 mm also narrows from above and below, to find the hole.
module hooks(x, hook, tip = 4.5, nose = 0.75, flat = 0.82) {
    module slice(at, off, k, kz = 1) translate([at, off, 0]) rotate([90, 0, 90])
        linear_extrude(0.01) scale([k, kz]) children();
    for (s = [-1, 1]) intersection() {
        hull() {
            slice(x, s * hook, 1) children();
            slice(x + 1.2, s * hook, 1) children();
            slice(x + tip - 0.7, 0, nose + 0.08) children();
            slice(x + tip, 0, nose, flat) children();
        }
        translate([x - 1, s > 0 ? 0 : -50, -50]) cube([tip + 2, 50, 100]);
    }
}
module hook_slot(x_end, len, w) {
    translate([x_end - len, -w / 2, -20]) cube([len + 1, w, 40]);
    translate([x_end - len, 0, 0]) cylinder(d = w + 0.45, h = 40, center = true, $fn = 24);
}

// Clip pin along +x: head's inner face at x = 0, hooks just past x = grip.
module clip_pin(r, grip, head_r, head_t, slot, hook, slot_l, tip) {
    h = 2 * r * 0.82;
    module s2() intersection() { circle(r = r); square([4 * r, h], center = true); }
    module h2() intersection() { circle(r = head_r); square([4 * head_r, h], center = true); }
    difference() {
        union() {
            along_x(-0.01, grip + 0.3) s2();
            along_x(-head_t, 0) h2();
            hooks(grip + 0.25, hook, tip, 0.72, 1) s2();
        }
        hook_slot(grip + 0.25 + tip, slot_l, slot);
    }
}

// Bevel for a hexagonal hole's edge on the bed, where the first layer squeezes in.
module bed_bevel(af) translate([0, 0, -0.01])
    linear_extrude(0.6, scale = af / (af + 1.2)) hex2d(af + 1.2);

// Horizontal round hole along x with a roof that needs no support.
module teardrop(r, l) rotate([90, 0, 90]) linear_extrude(l, center = true) {
    circle(r = r);
    intersection() {
        rotate(45) square(r);
        translate([-r, 0]) square([2 * r, r * 1.15]);
    }
}

// Places children, built along +x with +z up, on the steering column's axis.
module on_column() translate([col_x0, col_y, col_z0])
    rotate([0, 180 + col_tilt, 0]) rotate([180, 0, 0]) children();
