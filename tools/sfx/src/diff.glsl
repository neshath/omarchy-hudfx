// Diff: a unified diff scrolling by, with dim context, red removals and green additions behind +/- gutters
// and cyan hunk headers. Holding applies it left to right, striking through removals and lighting the
// additions; the completed hold flashes the whole patch applied.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float lh = 8.0;
    float y = q.y + uClock * 7.0;
    float line = floor(y / lh);
    float fy = y - line * lh;
    float blk = floor(line / 3.0);
    float h = hash1(blk * 1.37 + uSeed), h2 = hash1(line * 2.11 + uSeed);
    float kind = h2 < 0.08 ? 3.0 : (h < 0.35 ? 0.0 : (h < 0.65 ? 1.0 : (h < 0.85 ? 2.0 : (h2 < 0.5 ? 1.0 : 2.0))));
    vec3 kc = kind == 1.0 ? cRed.rgb : (kind == 2.0 ? cGrn.rgb : (kind == 3.0 ? cCyn.rgb : cFg.rgb));
    float applied = max(hcov(q), step(uDone, 1.2) * (1.0 - uDone / 1.2) * (1.0 - uHolding));
    float bgA = (kind == 1.0 || kind == 2.0) ? 0.17 : 0.0;
    bgA *= kind == 1.0 ? 1.0 - 0.6 * applied : 1.0 + 1.3 * applied;
    col = over(col, kc * 0.65, bgA * lv);
    float cx = floor(q.x / 5.0);
    vec2 fp = vec2(q.x - cx * 5.0, fy);
    float gs = 0.0;
    float hbar = (1.0 - smoothstep(0.35, 0.85, abs(fp.y - 4.0))) * step(1.0, fp.x) * step(fp.x, 4.0);
    float vbar = (1.0 - smoothstep(0.35, 0.85, abs(fp.x - 2.5))) * step(2.5, fp.y) * step(fp.y, 5.5);
    if (cx == 0.0 && kind == 1.0) gs = hbar;
    if (cx == 0.0 && kind == 2.0) gs = max(hbar, vbar);
    col = add(col, kc, gs * lv);
    float ind = kind == 3.0 ? 2.0 : 2.0 + floor(hash1(line * 3.3) * 3.0) * 2.0;
    float len = kind == 3.0 ? 14.0 : ind + 6.0 + floor(hash1(line * 7.1) * 40.0);
    float wl = 2.0 + floor(hash1(line * 1.9) * 5.0);
    float k = cx - ind;
    float isCh = step(ind, cx) * step(cx, len) * step(mod(k, wl + 1.0), wl - 0.5);
    float gp = glyIn(fp, letterOf(hash2(vec2(cx, line))), vec2(1.0, 1.5), vec2(1.0)) * isCh;
    float ta = kind == 0.0 ? 0.32 : 0.8;
    if (kind == 1.0) ta *= 1.0 - 0.55 * applied;
    if (kind == 2.0) ta = min(1.0, ta + 0.4 * applied);
    col = add(col, mix(kc, vec3(1.0), kind == 0.0 ? 0.0 : 0.25), gp * ta * lv);
    if (kind == 1.0) col = add(col, cRed.rgb, (1.0 - smoothstep(0.3, 0.8, abs(fy - 4.0))) * step(ind * 5.0, q.x) * step(q.x, len * 5.0 + 4.0) * applied * 0.75 * lv);
    return col;
}
