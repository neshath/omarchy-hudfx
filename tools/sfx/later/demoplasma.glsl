// Demo Plasma: an old-school demoscene plasma, four interfering sine fields quantised into chunky pixels
// and a palette from the theme that keeps cycling. The pointer drops another wave source into the mix,
// clicks send rings of interference across it, holding sharpens the pixels left to right to full
// resolution and the completed hold flashes the palette.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y, t = uClock;
    float hc = hcov(q);
    float px = floor(mix(4.0, 1.0, hc) + 0.5);
    vec2 g = (floor(q / px) + 0.5) * px;
    float v = sin(g.x * 0.045 + t * 1.3) + sin(g.y * 0.07 - t * 1.7) + sin((g.x + g.y) * 0.033 + t)
            + sin(length(g - uSize * vec2(0.3 + 0.2 * sin(t * 0.4), 0.5)) * 0.06 - t * 2.0);
    vec2 d = g - focus();
    v += 1.4 * sin(length(d) * 0.18 - t * 6.0) * exp(-length(d) / (H * 1.2)) * uInside;
    v += 2.0 * rings(g, 1.0, 120.0, 10.0);
    float lq = floor((v * 0.125 + 0.5 + t * 0.15) * 12.0) / 12.0;
    vec3 c = pal5(lq) * (0.5 + 0.35 * fract(v * 0.5 + 0.5));
    c = mix(c, vec3(1.0), doneFlash(0.5) * 0.6);
    c *= 0.85 + 0.15 * step(0.5, fract(q.y * 0.5));
    col = over(col, deepBg(), 0.9 * lv);
    col = add(col, c * 0.8, lv);
    return col;
}
