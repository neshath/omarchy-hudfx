// Neon Tube: two bent glass neon tubes run round the control's edge, buzzing and stuttering on like a real
// sign, their gas glowing in theme colours that flow slowly round the tubes. The pointer warms the stretch
// of tube nearest it, clicks make the sign stutter, holding fills the tubes with accent gas left to right
// and the completed hold blinks the whole sign.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.7, 0.88 * lv);
    vec2 cc = uSize * 0.5, p = q - cc;
    float warm = uSince < 0.6 ? step(0.45, hash1(floor(uSince * 25.0))) : 1.0;
    float stut = clickFlash(0.5) > 0.0 ? step(0.4, hash1(floor(uClock * 30.0))) : 1.0;
    float blink = uDone < 1.2 ? step(0.5, fract(uDone * 4.0)) : 1.0;
    float flick = 0.92 + 0.08 * sin(uClock * 120.0) * step(0.97, hash1(floor(uClock * 6.0)));
    float on = warm * stut * blink * flick;
    float near = exp(-length(q - focus()) / (H * 0.9)) * uInside;
    float hc = hcov(q);
    for (int t = 0; t < 2; t++) {
        float ft = float(t);
        float ins = 2.5 + ft * max(4.0, H * 0.16);
        float d = abs(sdRound(p, cc - ins, max(2.0, H * 0.22 - ft * 3.0)));
        float flow = (q.x + q.y * 2.0) / (W + H * 2.0);
        vec3 gc = mix(pal5(flow * 0.6 + ft * 0.45 + uClock * 0.04), cAcc.rgb, hc);
        float core = 1.0 - smoothstep(0.4, 1.1, d);
        float tube = 1.0 - smoothstep(1.2, 2.0, d);
        col = add(col, gc, glowR(d, 3.0 + 2.0 * near) * (0.35 + 0.4 * near) * on * lv);
        col = add(col, gc * 0.15, tube * lv);
        col = add(col, mix(gc, vec3(1.0), 0.65), core * (0.8 + 0.6 * near) * on * lv);
    }
    return col;
}
