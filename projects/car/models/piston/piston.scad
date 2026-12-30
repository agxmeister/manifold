// Piston; a 12 mm piece of 1.75 mm filament is its wrist pin. Print four, crown down.
include <../../lib/common.scad>

// Origin at the wrist pin, which runs along x.
module piston() difference() {
    translate([0, 0, -piston_dn]) {
        cylinder(r = piston_r, h = piston_dn + piston_up - 0.6);
        translate([0, 0, piston_dn + piston_up - 0.6]) cylinder(r1 = piston_r, r2 = piston_r - 0.6, h = 0.6);
    }
    translate([-rod_t / 2 - 0.35, -5.2, -piston_dn - 1]) cube([rod_t + 0.7, 10.4, piston_dn + 1 + 4.2]);
    // turned over, because the piston prints crown down
    rotate([180, 0, 0]) teardrop((wrist_d + wrist_gap) / 2, 40);
    // two ring grooves
    for (z = [4.6, 6.6]) translate([0, 0, z]) rotate_extrude()
        polygon([[piston_r + 0.1, -0.5], [piston_r + 0.1, 0.5], [piston_r - 0.4, 0]]);
}

translate([0, 0, piston_up]) rotate([180, 0, 0]) piston();
