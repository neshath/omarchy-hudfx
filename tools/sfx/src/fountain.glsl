// Fountain: sparks arc up out of the pointer (or a roaming source on the floor) and fall back under
// gravity, streaking in theme colours. Holding opens the valve wider, clicks burst a ring of sparks
// where you click and the completed hold erupts.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002 && uK0.w < 0.5) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg(), 0.72 * lv);
    vec2 src = uInside > 0.5 ? uCursor : vec2(W * (0.5 + 0.35 * sin(uClock * 0.6)), H);
    float g = H * 7.0;
    float pw = 1.0 + 0.7 * uHold + 1.0 * doneFlash(1.0);
    col = add(col, mix(cAcc.rgb, vec3(1.0), 0.3), glowR(length(q - src), H * 0.12) * 0.45 * lv);
    for (int i = 0; i < 34; i++) {
        float fi = float(i);
        float h = hash1(fi * 1.31 + uSeed);
        float life = 0.8 + 0.5 * h;
        float age = fract(uClock / life + hash1(fi * 7.7)) * life;
        float ang = -1.5708 + (hash1(fi * 3.3) - 0.5) * (1.1 + 0.4 * uHold);
        float sp = H * (2.1 + 1.5 * hash1(fi * 5.9)) * pw;
        vec2 v = vec2(cos(ang), sin(ang)) * sp;
        float a0 = max(age - 0.075, 0.0);
        vec2 p1 = src + v * age + vec2(0.0, 0.5 * g * age * age);
        vec2 p0 = src + v * a0 + vec2(0.0, 0.5 * g * a0 * a0);
        float fade = 1.0 - age / life;
        vec3 c = pal5(h + uClock * 0.08);
        col = add(col, c, glowR(sdSegment(q, p0, p1), 1.4) * fade * 1.5 * lv);
        col = add(col, vec3(1.0), dotR(length(q - p1), 1.1) * fade * 0.9 * lv);
    }
    col = add(col, pal5(uClock * 0.1), bursts(q, 0.9, H * 3.0, H * 5.0, 1.3) * 1.2);
    return col;
}
