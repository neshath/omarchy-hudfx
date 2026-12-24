// Asteroid Belt: lumpy rocks tumble past in layers of depth, lit hard from one side by a light that
// follows the pointer, tinted by the theme, with dust glinting between them. Clicks knock nearby rocks
// spinning away, holding speeds the belt up and tints it accent left to right and the completed hold
// flashes them.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.8, 0.85 * lv);
    col = add(col, cFg.rgb, starsAt(q + vec2(uClock * 3.0, 0.0), 6.0, 0.12) * 0.6 * lv);
    vec2 lp = uInside > 0.5 ? uCursor : vec2(W * (0.5 + 0.5 * cos(uClock * 0.3)), -H * 0.3);
    for (int i = 0; i < 10; i++) {
        float fi = float(i);
        float h = hash1(fi * 4.7 + uSeed), h2 = hash1(fi * 1.9 + 3.0);
        float depth = 0.4 + 0.6 * h;
        float R = H * (0.1 + 0.2 * depth);
        float span = W + 4.0 * R;
        float x = mod(h2 * span + uClock * H * (0.5 + 0.8 * depth) * (1.0 + 1.5 * uHold), span) - 2.0 * R;
        float y = H * (0.15 + 0.7 * hash1(fi * 7.3)) + sin(uClock * 0.5 + fi) * H * 0.05;
        vec2 kd = vec2(x, y) - uK0.xy;
        float kk = clickFlash(1.0) * exp(-dot(kd, kd) / (H * H * 2.0));
        vec2 cpos = vec2(x, y) + normalize(kd + 1e-3) * H * 0.6 * kk;
        vec2 p = rot(uClock * (0.4 + h) * (h2 > 0.5 ? 1.0 : -1.0) + kk * 6.0) * (q - cpos);
        float a = atan(p.y, p.x);
        float rr = R * (0.85 + 0.25 * vnoise(vec2(cos(a), sin(a)) * 1.8 + fi * 7.0));
        float rl = length(p);
        if (rl > rr + 1.0) continue;
        vec2 n2 = p / rr;
        vec3 n = normalize(vec3(n2 + (vnoise(p * 0.5 + fi) - 0.5) * 0.5, sqrt(max(1.0 - dot(n2, n2), 0.05))));
        vec3 L = normalize(vec3((lp - cpos) / H, 0.6));
        L.xy = rot(-(uClock * (0.4 + h) * (h2 > 0.5 ? 1.0 : -1.0) + kk * 6.0)) * L.xy;
        float lam = clamp(dot(n, L), 0.0, 1.0);
        float hc = holdOf(uHold, x, W, 0.5, 0.05);
        vec3 rock = mix(mix(cFg.rgb * 0.45, pal5(h), 0.35), cAcc.rgb, hc * 0.6) * (0.3 + 1.2 * lam) * (0.6 + 0.4 * depth);
        rock += pal5(h + 0.3) * pow(1.0 - n.z, 2.0) * 0.5;
        rock *= 0.8 + 0.4 * vnoise(p * 0.7 + fi * 3.0);
        rock += vec3(1.0) * doneFlash(0.8) * 0.4;
        col = over(col, rock, (1.0 - smoothstep(rr - 0.8, rr + 0.6, rl)) * lv);
    }
    return col;
}
