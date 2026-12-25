// Wireframe: glowing vector cubes turn in space like an early 3D demo, edges depth-cued so the far side is
// dimmer. The pointer steers the rotation, clicks spin them round hard, holding grows an inner octahedron
// left to right and the completed hold blows the edges apart and snaps them back.
vec3 cubeV(int i) { return vec3(float(i & 1), float((i >> 1) & 1), float((i >> 2) & 1)) * 2.0 - 1.0; }
vec3 octV(int i) { vec3 v = vec3(0.0); v[i / 2] = float(i % 2) * 2.0 - 1.0; return v; }
vec2 wproj(vec3 v, float sc, vec2 c) { return c + v.xy * sc * 3.2 / (v.z + 3.2); }
vec3 wturn(vec3 v, float ay, float ax) { v.xz = rot(ay) * v.xz; v.yz = rot(ax) * v.yz; return v; }
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg(), 0.88 * lv);
    float n = clamp(floor(W / (H * 1.5)), 1.0, 4.0);
    float cw = W / n;
    float ci = clamp(floor(q.x / cw), 0.0, n - 1.0);
    vec2 c = vec2((ci + 0.5) * cw, H * 0.5);
    float sc = min(cw, H) * 0.25;
    float spin = 0.0;
    for (int k = 0; k < 3; k++) {
        vec4 kk = k == 0 ? uK0 : (k == 1 ? uK1 : uK2);
        if (kk.w > 0.5 && kk.z < 1.1) spin += 6.2832 * eout(kk.z / 1.1);
    }
    vec2 m = (uCursor - c) / H * uInside;
    float ay = uClock * 0.7 + ci * 1.3 + spin + m.x * 1.6;
    float ax = uClock * 0.45 + ci * 0.7 + m.y * 1.6;
    float boom = uDone < 1.0 ? sin(uDone * 3.14159) * 0.9 : 0.0;
    vec3 cc = vec3(0.0);
    for (int i = 0; i < 8; i++) {
        for (int b = 0; b < 3; b++) {
            int bit = 1 << b;
            if ((i & bit) != 0) continue;
            vec3 a = cubeV(i), e = cubeV(i | bit);
            vec3 mid = (a + e) * 0.5;
            a = wturn(a + mid * boom, ay, ax); e = wturn(e + mid * boom, ay, ax);
            float d = sdSegment(q, wproj(a, sc, c), wproj(e, sc, c));
            float depth = 0.45 + 0.55 * clamp(0.5 - (a.z + e.z) * 0.25, 0.0, 1.0);
            vec3 ec = pal5(float(i) * 0.11 + float(b) * 0.2 + uClock * 0.05);
            cc += ec * (dotR(d, 0.7) + glowR(d, 2.2) * 0.35) * depth;
        }
    }
    float hc = hcov(vec2(c.x, q.y));
    if (hc > 0.01) {
        for (int i = 0; i < 6; i++) for (int j = 0; j < 6; j++) {
            if (j <= i || i / 2 == j / 2) continue;
            vec3 a = wturn(octV(i) * 0.75 * hc, -ay * 1.5, ax), e = wturn(octV(j) * 0.75 * hc, -ay * 1.5, ax);
            float d = sdSegment(q, wproj(a, sc, c), wproj(e, sc, c));
            cc += mix(cAcc.rgb, vec3(1.0), 0.3) * (dotR(d, 0.6) + glowR(d, 2.0) * 0.4) * hc;
        }
    }
    col = add(col, cc, lv);
    col = add(col, cAcc.rgb, exp(-length(q - focus()) / (H * 0.8)) * 0.08 * uInside * lv);
    return col;
}
