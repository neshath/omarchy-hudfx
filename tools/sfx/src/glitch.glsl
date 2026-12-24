// Glitch: the revealed area turns into a corrupted signal. Torn horizontal slices of cyan and magenta
// jitter with RGB-split edges, datamosh blocks flicker and a tear bar rolls down; more of it near the
// pointer and when it moves fast. A click bursts across the whole control; hold corrupts it left to right.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    float burst = clickFlash(0.35);
    float a = max(lv, burst);
    if (a < 0.002 && uHold < 0.002) return col;
    float tt = floor(uClock * 14.0);
    col = over(col, mix(cBg.rgb, cBlu.rgb, 0.12), 0.55 * a);
    vec2 bk = floor(q / vec2(14.0, 4.0));
    float bh0 = hash2(bk + tt * 0.13);
    if (bh0 > 0.86) col = over(col, mix(cCyn.rgb, cMag.rgb, step(0.93, bh0)) * 0.45, 0.6 * a);
    float bh = 2.0 + 5.0 * hash1(floor(q.y / 3.0) + tt * 0.37);
    float band = floor(q.y / bh);
    float near = 1.0 - smoothstep(0.0, uSize.y * 2.0, abs(q.x - focus().x));
    float rate = clamp(0.55 + near * 0.3 + uSpeed * 0.0006 + burst + uHold * 0.4, 0.0, 0.97);
    float h = hash1(band * 1.31 + tt);
    if (h < rate) {
        float off = (hash1(band + tt * 2.1) - 0.5) * 30.0 * (0.5 + burst);
        float x0 = hash1(band * 3.7 + tt) * uSize.x, len = 12.0 + 70.0 * hash1(band * 5.1 + tt);
        float sx = q.x - off;
        float seg = step(x0, sx) * step(sx, x0 + len);
        float segM = step(x0 + 2.5, sx) * step(sx, x0 + len + 2.5);
        float segW = step(x0 - 2.0, sx) * step(sx, x0 + len - 2.0);
        col = over(col, cMag.rgb, segM * 0.85 * a);
        col = over(col, cCyn.rgb, seg * 0.85 * a);
        col = add(col, vec3(1.0), seg * segW * step(0.7, hash1(band * 7.3 + tt)) * 0.35 * a);
    }
    float ty = fract(uClock * 0.6) * (uSize.y + 12.0) - 6.0;
    float tear = exp(-pow((q.y - ty) / 1.6, 2.0));
    col = add(col, mix(cCyn.rgb, vec3(1.0), 0.5), tear * 0.5 * a);
    float noise = step(0.982 - 0.05 * burst, hash2(floor(q / 2.0) + tt));
    col = add(col, vec3(1.0), noise * a * 0.7);
    col = over(col, cBg.rgb, 0.22 * a * step(0.5, fract(q.y / 2.0)));
    float hc = hcov(q);
    float blk = hash2(floor(q / vec2(8.0, 4.0)) + floor(uClock * 8.0));
    col = over(col, mix(cMag.rgb, cCyn.rgb, step(0.5, blk)) * (0.4 + 0.6 * blk), hc * 0.85);
    return col;
}
