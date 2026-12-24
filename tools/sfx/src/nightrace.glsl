// Night Race: a long exposure of a curving track after dark: white headlight trails one way and red tail
// lights the other. The lanes lean toward the pointer, holding brings out more traffic with longer
// trails, and the completed hold sends one blazing streak through.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    col = over(col, vec3(0.015, 0.02, 0.045), lv * 0.6);
    float lanes = clamp(floor(uSize.y / 7.0), 4.0, 8.0);
    vec2 fc = focus();
    float traffic = 0.45 + 0.55 * uHold;
    float bend = (fc.y - uSize.y * 0.5) * 0.35 * exp(-pow((q.x - fc.x) / (uSize.x * 0.3), 2.0)) * uInside;
    for (int k = 0; k < 8; k++) {
        float fk = float(k);
        if (fk >= lanes) break;
        float t = (fk + 0.5) / lanes;
        float dir = fk < lanes * 0.5 ? 1.0 : -1.0;
        float y = uSize.y * (0.1 + 0.8 * t) + sin(q.x * 0.012 + uSeed + fk * 0.15) * uSize.y * 0.12 + bend;
        float dy = abs(q.y - y);
        if (dy > 7.0) continue;
        float spacing = 60.0 + 70.0 * hash1(fk * 3.1 + uSeed);
        float v = 110.0 + 90.0 * hash1(fk * 1.7);
        float u = (dir * q.x - v * uClock) / spacing;
        float show = step(hash2(vec2(floor(u), fk + uSeed)), traffic);
        float back = (1.0 - fract(u)) * spacing;
        float trail = exp(-back / (25.0 + 55.0 * uHold)) * show;
        float head = exp(-back * back / 5.0) * show;
        vec3 c = dir > 0.0 ? vec3(1.0, 0.93, 0.8) : mix(vec3(1.0, 0.07, 0.04), cRed.rgb, 0.3);
        if (hash1(fk * 9.1 + uSeed) > 0.78) c = mix(cOra.rgb, vec3(1.0, 0.7, 0.2), 0.5);
        float core = exp(-dy * dy / 0.7);
        float glow = exp(-dy / 2.0) * 0.4;
        col = add(col, c, (trail * (core + glow) + head * (core * 1.6 + glow * 2.0)) * lv);
    }
    if (uDone < 1.0) {
        float back = uDone * uSize.x * 2.6 - q.x;
        float dy = abs(q.y - uSize.y * 0.5 - sin(q.x * 0.012 + uSeed) * uSize.y * 0.12);
        float s = (back > 0.0 ? exp(-back / (uSize.x * 0.5)) : exp(-back * back * 0.1)) * (1.0 - uDone);
        col = add(col, mix(cAcc.rgb, vec3(1.0), 0.6), s * (exp(-dy * dy / 2.0) * 1.6 + exp(-dy / 4.0) * 0.6));
    }
    return col;
}
