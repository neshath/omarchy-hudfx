// Ridgelines: stacked lines of a pulse plot scroll toward you, each ridge rising into peaks that flow and
// shift, shading through the theme palette from back to front. The ridges bulge up under the pointer,
// clicks send a peak racing through them, holding raises them left to right and the completed hold
// throws a spike across every line.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg() * 0.75, 0.9 * lv);
    float N = 9.0;
    float gap = H / (N + 1.0);
    for (int i = 8; i >= 0; i--) {
        float fi = float(i);
        float y0 = gap * (fi + 1.5) - fract(uClock * 0.4) * gap;
        float row = fi + floor(uClock * 0.4);
        float x = q.x;
        float bump = exp(-pow((x - W * (0.5 + 0.2 * sin(row * 1.7))) / (W * 0.18), 2.0));
        float hgt = (vnoise(vec2(x * 0.06, row * 3.1 + uClock * 0.5)) * 0.8 + bump * 1.4) * gap * 1.6;
        hgt += exp(-pow((x - fc.x) / (H * 0.8), 2.0)) * exp(-pow((y0 - fc.y) / (H * 0.5), 2.0)) * gap * 2.5 * uInside;
        if (uK0.w > 0.5 && uK0.z < 1.0) hgt += exp(-pow((x - mix(uK0.x, W * 1.2, uK0.z)) / (H * 0.4), 2.0)) * gap * 2.0;
        hgt += holdOf(uHold, x, W, 0.5, 0.05) * gap * 1.2 * vnoise(vec2(x * 0.15, row));
        hgt += doneFlash(1.0) * gap * 3.0 * exp(-pow((x - W * 0.5) / (H * 0.4), 2.0));
        float yl = y0 - hgt;
        float fade = smoothstep(0.0, gap, y0) * (1.0 - smoothstep(H - gap * 0.5, H + gap, y0));
        vec3 c = pal5(fi / N + uClock * 0.03);
        if (fade < 0.01 || q.y < yl - 3.0) continue;
        float line = (1.0 - smoothstep(0.3, 1.1, abs(q.y - yl))) + glowR(abs(q.y - yl), 2.0) * 0.3;
        col = add(col, c, line * fade * lv);
        if (q.y > yl + 0.6) { col = add(col, c * 0.06, fade * lv); break; }
    }
    return col;
}
