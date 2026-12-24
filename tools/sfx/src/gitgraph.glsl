// Git Graph: a branch history scrolling past like `git log --graph` laid on its side. Feature branches fork
// off main, collect commits and merge back on smooth curves. The commit under the pointer gets the HEAD
// ring, holding lights the commits left to right and the completed hold flashes every merge.
float bshape(float u, float s0, float s1) { return smoothstep(s0 - 1.0, s0, u) * (1.0 - smoothstep(s1, s1 + 1.0, u)); }
float laneAt(float u, float j) {
    float B = floor(u / 9.0), m = 0.0;
    for (int b = 0; b < 2; b++) {
        float BB = B - float(b);
        float h = hash2(vec2(BB, j + uSeed));
        float s0 = BB * 9.0 + 1.0 + floor(h * 3.0) + (j - 1.0) * 2.0;
        float s1 = s0 + 2.0 + floor(hash1(h * 91.0) * 3.0);
        m = max(m, bshape(u, s0, s1) * step(0.25, hash2(vec2(BB, j * 3.0 + 7.0))));
    }
    return m;
}
vec3 laneCol(int j) { return j == 0 ? cAcc.rgb : (j == 1 ? cMag.rgb : cGrn.rgb); }
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    float sp = max(16.0, H * 0.48);
    float off = uClock * 14.0 + uSeed * 3.0;
    float u = (q.x + off) / sp;
    float mid = H * 0.5, dy = H * 0.3;
    float hc = hcov(q);
    float bright = 0.5 + 0.5 * hc;
    float dm = abs(q.y - mid);
    col = add(col, laneCol(0), ((1.0 - smoothstep(0.6, 1.4, dm)) * 0.8 + exp(-dm / 2.0) * 0.15) * bright * lv);
    for (int j = 1; j < 3; j++) {
        float sg = j == 1 ? -1.0 : 1.0;
        float o = laneAt(u, float(j)), o2 = laneAt(u + 0.02, float(j));
        float y = mid + sg * dy * o;
        float slope = sg * dy * (o2 - o) / (0.02 * sp);
        float d = abs(q.y - y) / sqrt(1.0 + slope * slope);
        col = add(col, laneCol(j), ((1.0 - smoothstep(0.6, 1.4, d)) * 0.8 + exp(-d / 2.0) * 0.15) * step(0.001, o) * bright * lv);
    }
    float nC = floor(u + 0.5);
    float xc = nC * sp - off;
    float headN = floor((focus().x + off) / sp + 0.5);
    float lit = holdOf(uHold, xc, uSize.x, 0.5, 0.03);
    for (int j = 0; j < 3; j++) {
        float fj = float(j);
        float o = j == 0 ? 0.0 : laneAt(nC, fj);
        if (j > 0 && o < 0.999) continue;
        float sg = j == 1 ? -1.0 : 1.0;
        vec2 cp = vec2(xc, mid + sg * dy * o);
        float d = length(q - cp);
        float merge = 0.0;
        if (j == 0) merge = max(step(0.99, laneAt(nC - 1.0, 1.0)) * step(laneAt(nC, 1.0), 0.01), step(0.99, laneAt(nC - 1.0, 2.0)) * step(laneAt(nC, 2.0), 0.01));
        float r = 2.6 + merge * 1.0;
        vec3 lc = laneCol(j);
        col = over(col, mix(cBg.rgb, lc, 0.25 + 0.75 * lit), fill(d - r + 0.4) * lv);
        col = add(col, lc, (1.0 - smoothstep(0.4, 1.1, abs(d - r))) * lv);
        col = add(col, lc, exp(-d / 4.0) * (lit * 0.35 + merge * doneFlash(1.2) * 1.2) * lv);
        if (j == 0 && nC == headN && uInside > 0.5) col = add(col, cYel.rgb, (1.0 - smoothstep(0.4, 1.1, abs(d - r - 2.5))) * lv);
    }
    return col;
}
