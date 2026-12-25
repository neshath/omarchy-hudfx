// Glowsticks: glowing sticks in theme colours tumble and spin through the air, bouncing off the floor
// with a soft splash of light. The pointer bats nearby sticks up, clicks throw them all, holding cracks
// them brighter left to right and the completed hold flashes them.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg() * 0.7, 0.88 * lv);
    float fy = H - 2.0;
    for (int i = 0; i < 8; i++) {
        float fi = float(i);
        float h = hash1(fi * 2.9 + uSeed), h2 = hash1(fi * 6.1 + 2.0);
        float L = H * (0.3 + 0.15 * h);
        float Tb = 0.9 + 0.5 * h2;
        float u = fract(uClock / Tb + h);
        float xr = fract(h2 + uClock * (0.03 + 0.04 * h)) * 2.0;
        float x = L * 0.5 + (W - L) * (xr < 1.0 ? xr : 2.0 - xr);
        float near = exp(-pow((x - fc.x) / (H * 1.2), 2.0)) * uInside;
        float hj = (fy - L * 0.5) * clamp(0.45 + 0.3 * h + 0.4 * near + 0.6 * kick(vec2(x, H * 0.5), W, 1.0), 0.0, 1.0);
        float y = fy - L * 0.25 - hj * 4.0 * u * (1.0 - u);
        float a = uClock * (2.0 + 3.0 * h) * (h2 > 0.5 ? 1.0 : -1.0) + h * 6.0;
        vec2 dv = vec2(cos(a), sin(a)) * L * 0.5;
        float d = sdSegment(q, vec2(x, y) - dv, vec2(x, y) + dv);
        float hc = holdOf(uHold, x, W, 0.5, 0.05);
        vec3 c = pal5(h);
        float br = 0.7 + 0.8 * hc + doneFlash(1.0);
        float w = max(1.0, H * 0.035);
        col = add(col, c, glowR(d - w, H * 0.12) * 0.35 * br * lv);
        col = over(col, mix(c, vec3(1.0), 0.35 + 0.2 * hc), (1.0 - smoothstep(w - 0.5, w + 0.5, d)) * lv);
        float splash = smoothstep(0.08, 0.0, min(u, 1.0 - u));
        col = add(col, c, exp(-pow((q.x - x) / (L * 0.8), 2.0)) * glowR(fy - q.y, 2.5) * (0.3 + splash) * 0.5 * lv);
    }
    return col;
}
