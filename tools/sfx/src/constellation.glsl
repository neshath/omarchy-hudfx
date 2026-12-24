// Constellation: drifting stars link up with fine lines whenever they pass close, so constellations form
// and dissolve in theme colours. Stars near the pointer wire themselves to it, clicks light every link,
// holding brightens the network left to right and the completed hold flashes it.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg() * 0.85, 0.85 * lv);
    float cs = max(16.0, H * 0.5);
    vec2 ci = floor(q / cs);
    vec2 P[9];
    for (int j = 0; j < 3; j++) for (int i = 0; i < 3; i++) {
        vec2 cc = ci + vec2(float(i - 1), float(j - 1));
        float h = hash2(cc + uSeed), h2 = hash2(cc * 1.9 + 2.0);
        P[j * 3 + i] = (cc + 0.5 + 0.38 * vec2(sin(uClock * (0.4 + 0.5 * h) + h * 6.28), cos(uClock * (0.35 + 0.4 * h2) + h2 * 6.28))) * cs;
    }
    float hc = hcov(q);
    float boost = 1.0 + 1.5 * clickFlash(0.8) + doneFlash(1.0) + hc;
    for (int a = 0; a < 9; a++) {
        for (int b = a + 1; b < 9; b++) {
            float L = length(P[a] - P[b]);
            float on = 1.0 - smoothstep(cs * 0.9, cs * 1.35, L);
            if (on <= 0.0) continue;
            float d = sdSegment(q, P[a], P[b]);
            vec3 c = mix(pal5((P[a].x + P[b].x) / (2.0 * W) * 0.7 + 0.1), cAcc.rgb, hc);
            col = add(col, c, (1.0 - smoothstep(0.2, 0.9, d)) * on * 0.45 * boost * lv);
        }
        float pd = length(P[a] - fc);
        if (uInside > 0.5 && pd < H * 1.4) col = add(col, cAcc.rgb, (1.0 - smoothstep(0.2, 0.9, sdSegment(q, P[a], fc))) * (1.0 - pd / (H * 1.4)) * 0.7 * lv);
        float sd = length(q - P[a]);
        col = add(col, mix(pal5(P[a].x / W * 0.7 + 0.1), vec3(1.0), 0.6), (dotR(sd, 1.1) + glowR(sd, 2.5) * 0.4) * lv);
    }
    col = add(col, cFg.rgb, starsAt(q, 5.0, 0.08) * 0.4 * lv);
    col = add(col, vec3(1.0), glowR(length(q - fc), 3.0) * 0.6 * uInside * lv);
    return col;
}
