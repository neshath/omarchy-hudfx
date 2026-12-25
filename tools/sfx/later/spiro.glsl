// Spirograph: two glowing pens trace hypotrochoid curves around the pointer, each line fading behind its
// pen in theme colours while the curves slowly morph their ratios. Holding grows the figures and speeds
// the pens, clicks swap the pens' direction for a moment and the completed hold flashes every loop.
vec2 hypo(float s, float R, float r, float d) {
    float k = (R - r) / r;
    return vec2((R - r) * cos(s) + d * cos(k * s), (R - r) * sin(s) - d * sin(k * s)) / (R - r + d);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg(), 0.72 * lv);
    vec2 c = mix(uSize * 0.5, uCursor, 0.5 * uInside);
    vec2 sc = vec2(min(W * 0.45, H * 1.8), H * 0.44) * (1.0 + 0.25 * uHold);
    float spd = (1.6 + 1.6 * uHold) * (1.0 - 2.0 * clickFlash(0.5));
    for (int p = 0; p < 2; p++) {
        float fp = float(p);
        float R = 5.0 + fp * 2.0, r = 3.0 - fp * 0.5 + 0.0, d = 0.65 + 0.3 * sin(uClock * 0.23 + fp * 2.0);
        float head = uClock * spd * (fp > 0.5 ? -0.8 : 1.0);
        vec2 prev = c + hypo(head, R, r, d) * sc;
        float best = 1e9, bk = 0.0;
        for (int k = 1; k <= 26; k++) {
            float s = head - float(k) * 0.28 * (fp > 0.5 ? -1.0 : 1.0);
            vec2 pt = c + hypo(s, R, r, d) * sc;
            float dd = sdSegment(q, prev, pt);
            if (dd < best) { best = dd; bk = float(k); }
            prev = pt;
        }
        float fade = 0.12 + 0.88 * pow(1.0 - bk / 27.0, 1.2);
        vec3 pc = pal5(fp * 0.45 + bk / 60.0 + uClock * 0.05);
        col = add(col, pc, (glowR(best, 2.0) * 0.6 + (1.0 - smoothstep(0.3, 1.0, best))) * (fade + doneFlash(1.0) * 0.6) * lv);
        vec2 hp = c + hypo(head, R, r, d) * sc;
        col = add(col, mix(pc, vec3(1.0), 0.6), glowR(length(q - hp), 2.5) * lv);
    }
    return col;
}
