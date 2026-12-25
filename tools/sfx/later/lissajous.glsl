// Lissajous: a glowing XY trace sweeps a Lissajous figure across the control with a long phosphor tail
// shifting through the theme palette, its phase drifting so the figure turns in 3D. The pointer bends
// the phase, holding steps up the frequency ratio, clicks flare the trace and the completed hold traces
// the whole figure at once.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg(), 0.8 * lv);
    vec2 g = abs(fract(q / vec2(W / 8.0, H / 4.0) + 0.5) - 0.5) * vec2(W / 8.0, H / 4.0);
    col = add(col, cFg.rgb, (1.0 - smoothstep(0.0, 0.8, min(g.x, g.y))) * 0.05 * lv);
    vec2 c = uSize * 0.5;
    vec2 A = vec2(W * 0.44, H * 0.4);
    float fa = 3.0, fb = 2.0 + floor(uHold * 2.99);
    float del = uClock * 0.45 + (uCursor.x / W - 0.5) * 2.0 * uInside;
    float head = uClock * 2.6;
    float span = 6.2832 / 30.0;
    vec2 prev = c + vec2(sin(fa * head + del), sin(fb * head)) * A;
    float best = 1e9, bk = 0.0;
    for (int k = 1; k <= 30; k++) {
        float s = head - float(k) * span;
        vec2 pt = c + vec2(sin(fa * s + del), sin(fb * s)) * A;
        float dd = sdSegment(q, prev, pt);
        if (dd < best) { best = dd; bk = float(k); }
        prev = pt;
    }
    float fade = (0.15 + 0.85 * pow(1.0 - bk / 31.0, 1.2) + doneFlash(1.2) * 0.6) * (1.0 + clickFlash(0.6));
    vec3 pc = pal5(bk / 50.0 + uClock * 0.08);
    col = add(col, pc, (glowR(best, 2.2) * 0.6 + (1.0 - smoothstep(0.3, 1.0, best))) * fade * lv);
    vec2 hp = c + vec2(sin(fa * head + del), sin(fb * head)) * A;
    col = add(col, vec3(1.0), glowR(length(q - hp), 2.5) * lv);
    return col;
}
