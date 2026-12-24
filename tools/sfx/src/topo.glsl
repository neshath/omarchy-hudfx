// Topographic: contour lines of a slowly drifting landscape, with a hill raised under the pointer;
// a click drops a ripple into the terrain; hold floods the bands with colour left to right.
float height(vec2 q) {
    float h = fbm(q * 0.022 + vec2(uSeed * 0.01, uClock * 0.04));
    vec2 d = q - focus();
    h += 0.45 * exp(-dot(d, d) / (uSize.y * uSize.y * 0.5)) * (0.4 + 0.6 * uInside);
    h += 0.15 * rings(q, 1.0, 80.0, 14.0);
    return h;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float h = height(q);
    float hx = height(q + vec2(1.0, 0.0)) - h, hy = height(q + vec2(0.0, 1.0)) - h;
    float g = max(length(vec2(hx, hy)), 1e-4);
    float N = 9.0;
    float fr = fract(h * N);
    float dist = min(fr, 1.0 - fr) / (N * g);            // px to the nearest contour
    float major = step(0.5, fract(floor(h * N) / 5.0 + 0.1)) ;
    float line = 1.0 - smoothstep(0.4, 1.3 + major * 0.4, dist);
    vec3 tone = pal5(h * 0.9);
    float hc = hcov(q);
    col = over(col, tone * 0.55, hc * 0.85);
    col = over(col, hc > 0.5 ? mix(tone, vec3(1.0), 0.4) : tone, line * lv * (0.55 + 0.35 * major));
    return col;
}
