// Fireworks: shells rise on faint trails and burst into falling, twinkling sparks in theme colours,
// one after another across the control. Shells launch toward the pointer, clicks burst one on the spot,
// holding speeds up the show and the completed hold sets off a finale.
vec3 shell(vec2 q, float id, vec2 at, float age, float sz) {
    vec3 o = vec3(0.0);
    vec3 c = pal5(hash1(id * 3.3));
    for (int k = 0; k < 16; k++) {
        float fk = float(k);
        float a = fk / 16.0 * 6.2832 + hash1(id) * 2.0;
        float sp = sz * (0.8 + 0.3 * hash1(id + fk));
        vec2 p = at + vec2(cos(a), sin(a)) * sp * (1.0 - exp(-age * 3.0)) + vec2(0.0, age * age * sz * 0.5);
        float tw = 0.6 + 0.4 * sin(uClock * 30.0 + fk * 7.0);
        float d = length(q - p);
        vec2 tail = vec2(cos(a), sin(a)) * sz * 0.15;
        float dl = sdSegment(q, p, p - tail);
        o += mix(c, vec3(1.0), 0.25) * (dotR(d, 1.4) * tw * 1.3 + glowR(dl, 1.4) * 0.7 + glowR(d, 3.0) * 0.15);
    }
    return o * clamp(1.0 - age, 0.0, 1.0);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002 && uK0.w < 0.5) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.75, 0.88 * lv);
    float rate = 1.0 + 1.5 * uHold;
    vec3 acc = vec3(0.0);
    for (int i = 0; i < 4; i++) {
        float fi = float(i);
        float T = 1.6;
        float t = uClock * rate + fi * T / 4.0;
        float cyc = floor(t / T);
        float u = fract(t / T) * T;
        float id = cyc * 4.0 + fi + uSeed;
        float x = W * (0.15 + 0.7 * hash1(id));
        if (uInside > 0.5) x = mix(x, uCursor.x, 0.5);
        float yb = H * (0.2 + 0.3 * hash1(id + 9.0));
        float rise = 0.45;
        if (u < rise) {
            float y = mix(H + 2.0, yb, eout(u / rise));
            acc += pal5(hash1(id * 3.3)) * (glowR(sdSegment(q, vec2(x, y), vec2(x, y + H * 0.25)), 0.6) * 0.5 + dotR(length(q - vec2(x, y)), 1.0));
        } else {
            acc += shell(q, id, vec2(x, yb), (u - rise) / (T - rise), H * 0.5);
        }
    }
    if (uK0.w > 0.5 && uK0.z < 1.2) acc += shell(q, 77.0 + floor(uK0.x), uK0.xy, uK0.z / 1.2, H * 0.6) * 1.3;
    if (uDone < 2.0) for (int j = 0; j < 3; j++) acc += shell(q, 50.0 + float(j), vec2(W * (0.25 + 0.25 * float(j)), H * 0.35), uDone / 2.0, H * 0.8);
    col = add(col, acc, lv);
    return col;
}
