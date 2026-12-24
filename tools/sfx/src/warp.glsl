// Warp Speed: stars stream out of the pointer like a jump to light speed; hold stretches them into
// long streaks; finishing the hold or a click flashes the jump.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002 && uK0.w < 0.5 && uDone > 1.0) return col;
    vec2 c = focus();
    vec2 d = q - c;
    float r = length(d);
    float ang = atan(d.y, d.x);
    float N = 70.0;
    float bin = floor((ang + 3.1416) / 6.2832 * N);
    float maxR = length(uSize);
    float spd = 0.35 + 1.6 * uHold;
    for (int L = 0; L < 2; L++) {
        float fl = float(L);
        float b = bin + fl * 0.5;
        float h = hash1(b * 1.37 + fl * 9.1 + uSeed);
        float pos = fract(h + uClock * spd * (0.6 + 0.6 * hash1(b + fl)));
        float sr = pos * pos * maxR;
        float len = 2.0 + sr * (0.08 + 0.6 * uHold);
        float ca = (bin + 0.5) / N * 6.2832 - 3.1416;
        float perp = abs(sin(ang - ca)) * r;
        float on = step(sr - len, r) * step(r, sr) * (1.0 - smoothstep(0.3, 1.0, perp));
        col = add(col, mix(vec3(1.0), cCyn.rgb, h * 0.6), on * lv * (0.4 + pos));
    }
    col = add(col, mix(cCyn.rgb, vec3(1.0), 0.5), 0.6 * max(clickFlash(0.3), doneFlash(0.45)));
    col = add(col, cBlu.rgb, 0.25 * lv * exp(-r / uSize.y));
    return col;
}
