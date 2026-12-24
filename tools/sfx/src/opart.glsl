// Op Art: fine white wave lines on black that swell and pinch around the pointer like a lens while a slow
// current runs through them. Holding tightens the waves left to right into a shimmering moire, clicks
// ripple through and the completed hold sends one wave across.
float V(vec2 q) {
    vec2 fc = focus();
    vec2 d = q - fc;
    float r = length(d) / uSize.y;
    float lens = exp(-r * r * 2.5) * (0.85 * uInside + 0.15);
    float hc = hcov(q);
    float y = q.y + sin(q.x * 0.035 + uClock * 0.8) * uSize.y * 0.12 * (1.0 + hc) + sin(q.x * 0.12 - uClock * 1.6) * 2.2 * hc;
    y -= d.y * lens * 0.75;
    y += rings(q, 1.2, 120.0, 18.0) * 5.0;
    if (uDone < 1.2) y += exp(-pow((q.x - uDone * uSize.x * 1.3) / 20.0, 2.0)) * 6.0 * (1.0 - uDone / 1.2);
    return y / 3.6;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float v = V(q);
    float gv = max(length(vec2(V(q + vec2(1.0, 0.0)) - v, V(q + vec2(0.0, 1.0)) - v)), 1e-3);
    float e = abs(v - floor(v + 0.5)) / gv;
    vec2 d = q - focus();
    float lens = exp(-dot(d, d) / (uSize.y * uSize.y * 0.4)) * uInside;
    float w = 0.45 + 0.7 * lens;
    float ln = 1.0 - smoothstep(w - 0.5, w + 0.5, e);
    col = over(col, vec3(0.02), lv * 0.92);
    col = over(col, mix(vec3(0.92), cFg.rgb, 0.2), ln * lv);
    return col;
}
