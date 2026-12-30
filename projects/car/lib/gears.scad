// Involute teeth for the steering rack and the straight bevel pair.
include <common.scad>

function inv(a) = tan(a) - a * PI / 180;
// Half the angle (deg) a tooth covers at radius r.
function half_ang(r, rp, z, pa, backlash) =
    let (rb = rp * cos(pa), a = r > rb ? acos(rb / r) : 0)
    max(0.05, (PI / (2 * z) - backlash / (4 * rp) + inv(pa) - inv(a)) * 180 / PI);

// Polar outline of one tooth: [radius, angle], root to tip and back.
function tooth(rp, z, pa, m, backlash, n = 8) =
    let (r0 = rp - ded * m, r1 = rp + m,
         up = [for (i = [0:n]) let (r = r0 + (r1 - r0) * i / n)
               [r, half_ang(r, rp, z, pa, backlash)]])
    concat([for (p = up) [p[0], -p[1]]],
           [for (i = [n:-1:0]) [up[i][0], up[i][1]]]);

module steering_pinion2d() polygon([for (k = [0:st_z - 1])
    for (p = tooth(st_pr, st_z, st_pa, st_m, st_backlash))
        p[0] * [cos(p[1] + k * 360 / st_z), sin(p[1] + k * 360 / st_z)]]);

// Rack outline in (y, height over the pitch line), a gap centred on y = 0.
module steering_rack2d(y0, y1, depth) {
    p  = PI * st_m;
    hw = p / 4 - st_backlash / 4;
    a  = st_m * tan(st_pa);
    d  = ded * st_m;
    intersection() {
        union() {
            translate([y0, -depth]) square([y1 - y0, depth - d]);
            for (k = [-12:12]) translate([(k + 0.5) * p, 0])
                polygon([[-hw - ded * a, -d - 0.01], [hw + ded * a, -d - 0.01],
                         [hw - a, st_m], [-hw + a, st_m]]);
        }
        translate([y0, -depth]) square([y1 - y0, depth + st_m]);
    }
}

// Straight bevel teeth by Tredgold's method: a spur tooth on the back cone, seen
// from the pitch cones' common tip onto the plane z = h. Scaling that outline
// towards the tip gives the whole tooth. The common tip is the origin, the gear
// opens towards +z. rp: own pitch radius, h: the mate's.
module bevel_teeth(z, rp, h, z0, z1, phase) {
    assert(z1 > z0, "a negative extrusion silently makes no teeth");
    d   = atan(rp / h);
    rv  = rp / cos(d);
    za  = h + rp * tan(d);
    out = [for (k = [0:z - 1]) for (p = tooth(rv, z / cos(d), bv_pa, bv_m, bv_backlash))
        let (r = p[0] * cos(d) * h / (za - p[0] * sin(d)),
             a = p[1] / cos(d) + k * 360 / z + phase)
        [r * cos(a), r * sin(a)]];
    translate([0, 0, z0]) linear_extrude(z1 - z0, scale = z1 / z0, convexity = 8)
        scale(z0 / h) polygon(out);
}
