// Solar Flare: the boiling surface of a star in the theme's warm colours rises along the bottom, its
// granules churning, while loops of glowing plasma arch off it and flow. The pointer stirs a sunspot into
// the surface, clicks launch a flare, holding heats it toward white left to right and the completed
// hold erupts a burst.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg() * 0.8, 0.85 * lv);
    float ys = H * 0.62 + pow((q.x - W * 0.5) / W, 2.0) * H * 0.8;
    vec3 hot = mix(cOra.rgb, cYel.rgb, 0.4), deep = mix(cRed.rgb, cMag.rgb, 0.25);
    for (int i = 0; i < 4; i++) {
        float fi = float(i);
        float cx = W * (0.15 + 0.24 * fi) + sin(uClock * 0.25 + fi * 2.0) * W * 0.05;
        float hw = H * (0.35 + 0.2 * hash1(fi + uSeed));
        float hh = H * (0.4 + 0.15 * sin(uClock * 0.9 + fi * 1.7)) * (1.0 + 0.6 * doneFlash(1.2));
        vec2 lp = q - vec2(cx, H * 0.62 + pow((cx - W * 0.5) / W, 2.0) * H * 0.8);
        float er = length(lp / vec2(hw, hh));
        float arch = step(lp.y, 0.0) * glowR(abs(er - 1.0) * min(hw, hh), 1.2);
        float flow = 0.5 + 0.5 * sin(atan(-lp.y / hh, lp.x / hw) * 10.0 - uClock * 6.0 * (mod(fi, 2.0) > 0.5 ? 1.0 : -1.0));
        col = add(col, mix(deep, hot, flow), arch * (0.45 + 0.6 * flow) * lv);
    }
    if (uK0.w > 0.5 && uK0.z < 1.2) {
        vec2 kd = q - vec2(uK0.x, ys);
        col = add(col, mix(hot, vec3(1.0), 0.5), glowR(abs(kd.x) - 1.0, 2.0) * step(kd.y, 0.0) * step(-kd.y, uK0.z * H * 2.5) * (1.0 - uK0.z / 1.2) * lv);
    }
    if (q.y > ys - 1.0) {
        vec2 g = q * 0.22 + vec2(0.0, uClock * 0.4);
        float gr = vnoise(g) * 0.6 + vnoise(g * 2.3 - uClock * 0.3) * 0.4;
        float cell = smoothstep(0.35, 0.75, gr);
        float hc = hcov(q);
        vec3 s = mix(deep, hot, cell) * (0.75 + 0.45 * cell);
        s = mix(s, mix(hot, vec3(1.0), 0.6), hc * 0.7);
        vec2 sd = q - vec2(fc.x, max(fc.y, ys + 3.0));
        float spot = exp(-dot(sd, sd) / (H * H * 0.03)) * uInside;
        s *= 1.0 - 0.8 * spot;
        float limb = smoothstep(ys - 1.0, ys + 1.5, q.y);
        col = over(col, s, limb * lv);
        col = add(col, hot, glowR(abs(q.y - ys), 2.5) * 0.6 * lv);
    }
    col = add(col, hot, glowR(ys - q.y, H * 0.25) * step(q.y, ys) * 0.25 * lv);
    return col;
}
