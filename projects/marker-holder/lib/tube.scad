// Shared by the open cups: a twig, or a strand of the rope, as one mesh.

// Rings of points joined into a tube; closed = the last ring meets the first.
module tube(rings, closed) {
    n = len(rings);
    m = len(rings[0]);
    polyhedron([for (g = rings) each g], concat(
        [for (i = [0 : n - (closed ? 1 : 2)], j = [0 : m - 1])
            let (a = i * m, b = (i + 1) % n * m, k = (j + 1) % m)
            each [[a + j, b + j, b + k], [a + j, b + k, a + k]]],
        closed ? [] : [[for (j = [0 : m - 1]) j],
                       [for (j = [m - 1 : -1 : 0]) (n - 1) * m + j]]),
        convexity = 10);
}
