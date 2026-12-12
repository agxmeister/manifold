// clay-molds — STAMP: a solid plunger in the mould's outline. Slide it into
// the cutter from the flange side: its ridges press the pattern into the cut
// clay, then it pushes the piece out. The head stops on the cutter's flange
// with the face just past the cutting edge.
//
// Prints head-down, ridges up (no supports).
//
//   openscad -D 'shape="star"' -o ../../exports/stamp-stamp-star.stl stamp.scad

shape = "heart";   // heart | star | flower | snowflake

include <../../lib/molds.scad>

body_l = cutter_h + eject;   // head underside to pressing face

module stamp() {
    // head: wider than the cutter opening, rests on the flange
    linear_extrude(head_t) offset(r = head_over) outline(shape);
    // body: the outline less the sliding gap
    translate([0, 0, head_t - 0.01]) linear_extrude(body_l + 0.01) stamp_face(shape);
    // pattern ridges on the pressing face
    translate([0, 0, head_t + body_l - 0.01]) linear_extrude(ridge_h + 0.01)
        intersection() {
            pattern(shape);
            offset(r = -ridge_keep) stamp_face(shape);
        }
}

stamp();
