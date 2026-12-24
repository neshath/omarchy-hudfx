// Bounce: glossy theme-coloured balls bounce off the floor with squash and stretch, ricocheting between
// the walls and casting soft shadows. Balls near the pointer jump higher, clicks launch them all,
// holding turns them accent left to right and pumps them higher, and the completed hold sends them flying.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg(), 0.72 * lv);
    float fy = H - 1.5;
    col = add(col, cAcc.rgb, exp(-abs(q.y - fy) / 1.4) * 0.22 * lv);
    for (int i = 0; i < 9; i++) {
        float fi = float(i);
        float h1 = hash1(fi * 3.7 + uSeed), h2 = hash1(fi * 7.1 + 1.3 + uSeed);
        float r = max(2.5, H * (0.08 + 0.06 * h1));
        float Tb = 0.5 + 0.45 * h2;
        float xr = fract(h2 + uClock * (0.04 + 0.06 * h1) * (h1 > 0.5 ? 1.0 : -1.0)) * 2.0;
        float x = r + (W - 2.0 * r) * (xr < 1.0 ? xr : 2.0 - xr);
        float near = exp(-pow((x - fc.x) / (H * 1.2), 2.0)) * uInside;
        float hc = holdOf(uHold, x, W, 0.5, 0.05);
        float hj = (fy - 2.0 * r - 1.0) * clamp(0.4 + 0.3 * h1 + 0.4 * near + 0.5 * hc + 0.7 * kick(vec2(x, H * 0.6), W, 1.0) + 0.6 * doneFlash(1.2), 0.0, 1.0);
        float u = fract(uClock / Tb + h1);
        float y = fy - r - hj * 4.0 * u * (1.0 - u);
        float u2 = fract((uClock - 0.03) / Tb + h1);
        float y2 = fy - r - hj * 4.0 * u2 * (1.0 - u2);
        float sq = smoothstep(0.1, 0.0, min(u, 1.0 - u));
        vec3 bc = mix(pal5(fi / 9.0 + 0.05), cAcc.rgb, hc);
        float sh = exp(-pow((q.x - x) / (r * (1.6 - 0.5 * (y - (fy - hj)) / max(hj, 1.0))), 2.0)) * exp(-pow((q.y - fy) / 1.3, 2.0));
        col = over(col, vec3(0.0), sh * 0.45 * lv);
        col = add(col, bc, glowR(sdSegment(q, vec2(x, y), vec2(x, y2)) - r * 0.6, 1.5) * 0.25 * lv);
        vec2 p = q - vec2(x, y + r * 0.3 * sq);
        p.x /= 1.0 + 0.4 * sq; p.y /= 1.0 - 0.3 * sq;
        float d = length(p);
        col = add(col, bc, glowR(d - r, r * 0.8) * 0.4 * lv);
        col = over(col, bc * (0.75 + 0.35 * (1.0 - (q.y - y + r) / (2.0 * r))), dotR(d, r) * lv);
        col = add(col, vec3(1.0), dotR(length(p + vec2(r * 0.35, r * 0.4)), r * 0.32) * 0.55 * lv);
    }
    return col;
}
