// Burnout: holding spins up the rear tyres. Twin rubber streaks with tread texture lay down on the
// asphalt left to right while lit tyre smoke billows off them and drifts back; the completed hold
// launches out in a final puff.
float smokeD(vec2 q) {
    vec2 p = q * 0.045 + vec2(uClock * 0.6, -uClock * 0.35);
    p += vec2(fbm(p + 3.1), fbm(p + 7.7)) * 1.2;
    return fbm(p);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y, W = uSize.x;
    float grain = hash2(floor(q)) * 0.05 + vnoise(q * 0.3) * 0.04;
    vec2 fc0 = focus();
    float pool = exp(-dot(q - fc0, q - fc0) / (H * H * 2.5));
    col = over(col, vec3(0.16 + grain) + mix(cOra.rgb, cAcc.rgb, 0.3) * pool * 0.08, lv * 0.9);
    float hc = hcov(q);
    float xs = uHold * W;
    float w = max(3.0, H * 0.13);
    float tread = 0.55 + 0.45 * step(0.5, fract(q.x / 3.0 + floor(q.y / 1.5) * 0.37));
    for (int t = 0; t < 2; t++) {
        float yt = H * (t == 0 ? 0.32 : 0.7);
        float m = 1.0 - smoothstep(w * 0.5 - 1.0, w * 0.5 + 1.0, abs(q.y - yt + sin(q.x * 0.05) * 0.8));
        float age = 0.18 + 0.82 * hc;
        col = over(col, vec3(0.0), m * age * (0.6 + 0.35 * tread) * lv);
    }
    for (int d = 0; d < 2; d++) {
        vec2 dc = vec2(W * (d == 0 ? 0.28 : 0.74) + uSeed * 0.3, H * 0.5);
        float rr = H * (d == 0 ? 0.62 : 0.85);
        float ring = 1.0 - smoothstep(w * 0.35, w * 0.6, abs(length(q - dc) - rr));
        float arc = smoothstep(-0.3, 0.6, sin(atan(q.y - dc.y, q.x - dc.x) * 1.0 + float(d) * 2.0));
        col = over(col, vec3(0.0), ring * arc * 0.38 * (0.6 + 0.4 * tread) * lv);
    }
    col = add(col, mix(cRed.rgb, cOra.rgb, 0.35), exp(-pow((q.x - xs) / (H * 0.9), 2.0)) * uHolding * 0.35 * lv);
    float behind = max(xs - q.x, 0.0);
    float sm = exp(-behind / (W * 0.4)) * smoothstep(xs + 14.0, xs - 4.0, q.x) * uHold + 0.22 * uP;
    vec2 fc = focus();
    sm += exp(-dot(q - fc, q - fc) / (H * H * 0.5)) * clamp(uSpeed / 1500.0, 0.0, 0.6) * uInside;
    sm += doneFlash(1.6) * exp(-pow((q.x - W) / (W * 0.45), 2.0)) * 1.2;
    float dens = smoothstep(0.25, 0.72, smokeD(q)) * min(sm * 2.2, 1.0);
    if (dens > 0.002) {
        vec2 Ld = normalize(fc - q + vec2(0.001));
        float lit = 0.7 + 0.6 * (smokeD(q) - smokeD(q + Ld * 3.0)) * 8.0;
        vec3 sc = mix(vec3(0.74, 0.74, 0.78), cFg.rgb, 0.15) * clamp(lit, 0.5, 1.3);
        sc += mix(cOra.rgb, cRed.rgb, 0.4) * exp(-pow((q.x - xs) / (H * 1.2), 2.0)) * uHolding * 0.25;
        col = over(col, sc, dens * 0.88 * lv);
    }
    return col;
}
