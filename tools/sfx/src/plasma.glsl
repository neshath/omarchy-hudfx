// Plasma: interfering sine fields in theme colours, centred on the pointer; hold turns it up to a
// saturated boil left to right; a click sends a bright ring through it.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002 && uK0.w < 0.5) return col;
    float t = uClock;
    vec2 c = focus();
    float v = sin(q.x * 0.045 + t) + sin(q.y * 0.08 - t * 1.3) + sin((q.x + q.y) * 0.03 + t * 0.7) + sin(length(q - c) * 0.07 - t * 2.0);
    v = v * 0.25 + 0.5;
    float hc = hcov(q);
    vec3 tone = pal5(v + t * 0.05);
    float bands = 0.75 + 0.25 * sin(v * 30.0 + t * 3.0) * hc;
    col = over(col, tone * bands, lv * (0.55 + 0.35 * hc));
    col = add(col, vec3(1.0), rings(q, 0.7, 150.0, 3.0) * 0.8);
    return col;
}
