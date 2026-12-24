// Julia Set: a Julia fractal breathes and morphs as its constant circles the edge of the Mandelbrot set,
// banded through the theme palette with glowing escape edges. The pointer steers the constant, clicks
// pulse the bands outward, holding deepens the detail left to right and the completed hold flashes it.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 z = (q - uSize * 0.5) / W * 3.4 * vec2(1.0, 1.3);
    float a = uClock * 0.22 + uSeed;
    vec2 c = 0.7885 * vec2(cos(a), sin(a));
    if (uInside > 0.5) c = mix(c, (uCursor - uSize * 0.5) / uSize * vec2(1.6, 1.2) + vec2(-0.4, 0.0), 0.6);
    float n = 0.0, maxI = 40.0 + 24.0 * hcov(q);
    float tr = 0.0, trap = 9.0;
    for (int i = 0; i < 64; i++) {
        if (float(i) >= maxI) break;
        z = vec2(z.x * z.x - z.y * z.y, 2.0 * z.x * z.y) + c;
        float m = dot(z, z);
        trap = min(trap, abs(length(z) - 0.6));
        if (m > 16.0) { tr = 1.0; break; }
        n += 1.0;
    }
    col = over(col, deepBg() * 0.6, 0.88 * lv);
    if (tr > 0.5) {
        float sn = n - log2(log2(dot(z, z))) + 4.0;
        float k = clamp(sn / 18.0, 0.0, 1.0);
        vec3 fcl = pal5(sn * 0.06 - uClock * 0.08 - clickFlash(1.0) * 0.5);
        col = add(col, fcl, (0.08 + 1.2 * pow(k, 0.75)) * lv);
        col = add(col, vec3(1.0), pow(k, 4.0) * (0.5 + doneFlash(1.0)) * lv);
    } else {
        float tb = exp(-trap * 9.0);
        col = add(col, pal5(trap * 3.0 + 0.5 + uClock * 0.05), (0.1 + 0.75 * tb) * lv);
        col = add(col, vec3(1.0), pow(tb, 6.0) * 0.4 * lv);
    }
    return col;
}
