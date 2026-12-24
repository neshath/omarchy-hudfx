// Hologram: a wireframe cube with a counter-rotating crystal inside spins in mid-air, projected in
// flickering theme-coloured light with scanlines and the odd glitch, over a glowing emitter. The pointer
// turns it, clicks glitch it, holding brightens it into accent left to right and the completed hold
// pulses it.
vec3 vtx(int i) {
    if (i < 8) return vec3(float(i & 1) * 2.0 - 1.0, float((i >> 1) & 1) * 2.0 - 1.0, float((i >> 2) & 1) * 2.0 - 1.0);
    int k = i - 8;
    vec3 v = vec3(0.0); v[k / 2] = (k % 2 == 0 ? 1.0 : -1.0) * 0.9;
    return v;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.75, 0.88 * lv);
    float gl = clickFlash(0.5);
    vec2 qq = q;
    qq.x += (hash1(floor(q.y / 3.0) + floor(uClock * 20.0)) - 0.5) * 12.0 * gl;
    vec2 c = vec2(W * 0.5, H * 0.46);
    float S = H * 0.27 * (1.0 + 0.15 * doneFlash(1.0));
    float ay = uClock * 0.9 + (uInside > 0.5 ? (uCursor.x / W - 0.5) * 2.5 : 0.0);
    float ax = 0.5 + (uInside > 0.5 ? (uCursor.y / H - 0.5) * 1.5 : sin(uClock * 0.5) * 0.3);
    vec2 P[14];
    for (int i = 0; i < 14; i++) {
        vec3 v = vtx(i);
        float sgn = i < 8 ? 1.0 : -1.6;
        v.xz = rot(ay * sgn) * v.xz;
        v.yz = rot(ax) * v.yz;
        P[i] = c + v.xy * S * (3.0 / (3.6 + v.z));
    }
    float best = 1e9;
    for (int i = 0; i < 8; i++) for (int b = 0; b < 3; b++) {
        int j = i ^ (1 << b);
        if (j > i) best = min(best, sdSegment(qq, P[i], P[j]));
    }
    float best2 = 1e9;
    for (int i = 8; i < 14; i++) for (int j = i + 1; j < 14; j++) if ((i - 8) / 2 != (j - 8) / 2) best2 = min(best2, sdSegment(qq, P[i], P[j]));
    float hc = hcov(q);
    float fl = 0.8 + 0.2 * step(0.1, hash1(floor(uClock * 15.0))) ;
    float scan = 0.75 + 0.25 * step(0.5, fract(q.y / 2.0 - uClock * 4.0));
    vec3 c1 = mix(pal5(0.1 + uClock * 0.03), cAcc.rgb, hc), c2 = mix(pal5(0.55), cAcc.rgb, hc);
    col = add(col, c1, ((1.0 - smoothstep(0.3, 1.0, best)) + glowR(best, 2.5) * 0.35) * fl * scan * (1.0 + hc) * lv);
    col = add(col, c2, ((1.0 - smoothstep(0.3, 1.0, best2)) * 0.8 + glowR(best2, 2.0) * 0.3) * fl * scan * lv);
    vec2 ed = (q - vec2(c.x, H - 2.0)) / vec2(S * 1.4, 2.0);
    col = add(col, c1, glowR(length(ed) - 1.0, 0.4) * 0.8 * lv);
    col = add(col, c1, glowR(abs(q.x - c.x) - S * (1.0 - (H - q.y) / H * 0.3), 3.0) * smoothstep(c.y, H, q.y) * 0.08 * lv);
    return col;
}
