// Warp Speed: stars stream out of the pointer like a jump to light speed, white-hot at the head and
// trailing cyan into magenta, around a soft core glow; hold stretches them into long streaks and
// finishing the hold or a click flashes the jump.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002 && uK0.w < 0.5 && uDone > 1.0) return col;
    vec2 c = focus();
    vec2 d = q - c;
    float r = length(d);
    float ang = atan(d.y, d.x);
    float maxR = length(uSize);
    float spd = 0.35 + 1.6 * uHold;
    col = over(col, mix(cBg.rgb, cBlu.rgb, 0.18) * 0.7, 0.55 * lv);
    col = add(col, mix(cBlu.rgb, cMag.rgb, 0.3), 0.22 * lv * smoothstep(uSize.y * 0.4, maxR * 0.7, r));
    for (int L = 0; L < 3; L++) {
        float fl = float(L);
        float N = 60.0 + 40.0 * fl;
        float bin = floor((ang + 3.1416) / 6.2832 * N);
        float h = hash1(bin * 1.37 + fl * 9.1 + uSeed);
        if (h < 0.25) continue;
        float pos = fract(h * 7.0 + uClock * spd * (0.5 + 0.7 * hash1(bin + fl * 3.0)));
        float sr = pos * pos * maxR;
        float len = 2.0 + sr * (0.1 + 0.7 * uHold);
        float ca = (bin + 0.5) / N * 6.2832 - 3.1416;
        float perp = abs(sin(ang - ca)) * r;
        float w = 0.45 + 0.5 * pos;
        float along = clamp((sr - r) / len, 0.0, 1.0);
        float on = step(sr - len, r) * step(r, sr) * (1.0 - smoothstep(w * 0.4, w, perp));
        vec3 sc = mix(vec3(1.0), mix(cCyn.rgb, cMag.rgb, along), smoothstep(0.0, 0.35, along));
        col = add(col, sc, on * lv * (0.35 + 1.1 * pos) * (1.0 - along * 0.7));
    }
    col = add(col, mix(cCyn.rgb, vec3(1.0), 0.6), lv * exp(-r / (uSize.y * 0.35)) * (0.25 + 0.5 * uHold));
    col = add(col, mix(cCyn.rgb, vec3(1.0), 0.5), 0.6 * max(clickFlash(0.3), doneFlash(0.45)));
    return col;
}
