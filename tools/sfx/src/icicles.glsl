// Icicles: icicles grow down from the top edge around the entry point and drip; hold grows them along
// the whole edge, left to right; a click shakes loose a puff of snow.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float cell = 9.0;
    float ci = floor(q.x / cell);
    for (int j = -1; j <= 1; j++) {
        float id = ci + float(j);
        float cx = (id + 0.5) * cell + (hash1(id + uSeed) - 0.5) * 3.0;
        float g = max(cov(vec2(cx, 0.0)), holdOf(uHold, cx, uSize.x, 0.5, 0.06));
        float L = uSize.y * (0.15 + 0.5 * pow(hash1(id * 1.37 + uSeed), 2.0)) * eout(g) * (0.85 + 0.35 * uHold);
        float w = 2.2 + 2.0 * hash1(id * 2.1);
        if (L > 0.5) {
            float t = clamp(q.y / L, 0.0, 1.0);
            float d = abs(q.x - cx) - w * (1.0 - t);
            float ins = fill(d) * (1.0 - aastep(L, q.y));
            vec3 ice = mix(vec3(0.96, 0.99, 1.0), cCyn.rgb, 0.3 + 0.45 * t);
            float hl = 1.0 - smoothstep(0.0, 1.1, abs(q.x - (cx - w * 0.4 * (1.0 - t))));
            col = over(col, mix(ice, vec3(1.0), hl * 0.7), ins * 0.92);
            if (L > uSize.y * 0.28) {   // drip
                float per = 1.4 + 2.0 * hash1(id * 5.7);
                float ph = fract(uClock / per + hash1(id));
                vec2 dp = vec2(cx, L + ph * ph * uSize.y * 1.3);
                float dd = length((q - dp) * vec2(1.0, 0.7));
                col = over(col, ice, (1.0 - smoothstep(0.7, 1.7, dd)) * (1.0 - ph * 0.6) * g);
            }
        }
    }
    float rim = max(cov(vec2(q.x, 0.0)), hcov(vec2(q.x, 0.0)));
    col = over(col, vec3(0.93, 0.97, 1.0), (1.0 - smoothstep(1.0, 3.0, q.y)) * rim);
    col = over(col, cBlu.rgb * 0.35, 0.16 * lvl(q) * smoothstep(uSize.y * 0.2, uSize.y, q.y));
    col = add(col, vec3(0.95, 0.98, 1.0), bursts(q, 1.0, 45.0, 80.0, 1.5));
    return col;
}
