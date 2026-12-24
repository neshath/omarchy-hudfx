// Glitch: torn horizontal slices of cyan and magenta jitter around the pointer, more as it moves fast;
// a click bursts across the whole control; hold corrupts it left to right.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    float tt = floor(uClock * 14.0);
    float bh = 2.0 + 5.0 * hash1(floor(q.y / 3.0) + tt * 0.37);
    float band = floor(q.y / bh);
    float burst = clickFlash(0.35);
    float near = 1.0 - smoothstep(0.0, uSize.y * 2.0, abs(q.x - focus().x));
    float rate = clamp(0.4 + near * 0.35 + uSpeed * 0.0006 + burst + uHold * 0.5, 0.0, 0.95);
    float h = hash1(band * 1.31 + tt);
    if (h < rate) {
        float off = (hash1(band + tt * 2.1) - 0.5) * 30.0 * (0.5 + burst);
        float x0 = hash1(band * 3.7 + tt) * uSize.x, len = 10.0 + 60.0 * hash1(band * 5.1 + tt);
        float sx = q.x - off;
        float seg = step(x0, sx) * step(sx, x0 + len);
        float segC = step(x0 + 2.0, sx) * step(sx, x0 + len + 2.0);
        float a = max(lv, burst);
        col = over(col, cMag.rgb, segC * 0.8 * a);
        col = over(col, cCyn.rgb, seg * 0.85 * a);
    }
    float noise = step(0.985 - 0.05 * burst, hash2(floor(q / 2.0) + tt));
    col = add(col, vec3(1.0), noise * max(lv, burst) * 0.7);
    col = over(col, cBg.rgb, 0.25 * lv * step(0.5, fract(q.y / 2.0)));   // scanlines
    float hc = hcov(q);
    float blk = hash2(floor(q / vec2(8.0, 4.0)) + floor(uClock * 8.0));
    col = over(col, mix(cMag.rgb, cCyn.rgb, step(0.5, blk)) * (0.4 + 0.6 * blk), hc * 0.85);
    return col;
}
