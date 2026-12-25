// Field Lines: the magnetic field between two poles drawn as glowing lines with charge flowing along
// them in dashes, coloured through the theme palette. The pointer carries the north pole, the south
// pole drifts on its own; holding strengthens the field and speeds the flow left to right, clicks flip
// the polarity for a moment and the completed hold flashes the lines.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg(), 0.78 * lv);
    vec2 p1 = uInside > 0.5 ? uCursor : vec2(W * (0.3 + 0.12 * sin(uClock * 0.5)), H * (0.5 + 0.25 * cos(uClock * 0.7)));
    vec2 p2 = vec2(W * (0.7 + 0.15 * sin(uClock * 0.37 + 1.0)), H * (0.5 + 0.3 * sin(uClock * 0.61)));
    vec2 d1 = q - p1, d2 = q - p2;
    float psi = atan(d1.y, d1.x) - atan(d2.y, d2.x);
    float N = 14.0;
    float fl = abs(fract(psi / 6.2832 * N) - 0.5);
    float line = 1.0 - smoothstep(0.05, 0.16, fl);
    float pot = log(length(d1) + 1.0) - log(length(d2) + 1.0);
    float dir = 1.0 - 2.0 * step(0.05, clickFlash(0.6));
    float dash = smoothstep(0.55, 0.85, fract(pot * 2.5 - uClock * (1.2 + 2.5 * uHold) * dir));
    float hc = hcov(q);
    vec3 c = mix(pal5(psi / 6.2832 + 0.5), cAcc.rgb, hc * 0.7);
    col = add(col, c, line * (0.25 + 0.9 * dash + 0.4 * hc + doneFlash(1.0)) * lv);
    col = add(col, c, glowR(fl * 6.0, 0.4) * 0.12 * lv);
    col = add(col, mix(cRed.rgb, vec3(1.0), 0.3), glowR(length(d1), H * 0.1) * lv);
    col = add(col, mix(cBlu.rgb, vec3(1.0), 0.3), glowR(length(d2), H * 0.1) * lv);
    return col;
}
