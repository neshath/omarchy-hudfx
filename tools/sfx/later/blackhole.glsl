// Black Hole: a black hole sits under the pointer, bending the star field round it into an Einstein ring
// while a hot accretion disk in theme colours swirls about it, brighter on the side spinning toward you.
// Holding feeds it (the disk flares and spins faster), clicks fling flares off the disk and the
// completed hold erupts twin jets.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 c = uInside > 0.5 ? uCursor : vec2(W * (0.5 + 0.28 * sin(uClock * 0.3)), H * 0.5);
    vec2 d = q - c;
    float r = length(d);
    float Rs = max(3.0, H * 0.15);
    col = over(col, deepBg() * 0.8, 0.85 * lv);
    vec2 ql = q - d / max(r, 1.0) * min(Rs * Rs * 1.8 / max(r, 1.0), r * 0.95);
    col = add(col, cFg.rgb, starsAt(ql + vec2(uClock * 2.0, 0.0), 7.0, 0.16) * 0.9 * lv);
    vec2 e = d * vec2(1.0, 3.0);
    float re = length(e);
    float ang = atan(e.y, e.x);
    float spin = uClock * (3.0 + 5.0 * uHold);
    float band = smoothstep(Rs * 1.15, Rs * 1.5, re) * (1.0 - smoothstep(Rs * 2.2, Rs * (3.6 + 1.5 * uHold), re));
    float streak = 0.55 + 0.45 * sin(ang * 3.0 - spin + log(re + 1.0) * 7.0);
    float dop = 0.55 + 0.45 * cos(ang);
    vec3 dc = mix(vec3(1.0), pal5(re / (Rs * 5.0) - uClock * 0.05), smoothstep(Rs * 1.2, Rs * 2.4, re));
    float disk = band * streak * dop * (1.0 + 0.8 * uHold + kick(q, H * 1.2, 0.8));
    col = add(col, dc, disk * 1.1 * lv);
    col = over(col, vec3(0.0), dotR(r, Rs) * lv);
    col = add(col, dc, band * streak * dop * step(0.0, d.y) * step(Rs, r) * 0.6 * lv);
    col = add(col, mix(pal5(0.1), vec3(1.0), 0.6), glowR(abs(r - Rs * 1.06), 1.0) * 0.9 * lv);
    col = add(col, pal5(0.3), glowR(abs(r - Rs * 1.45), 1.6) * step(d.y, 0.0) * 0.45 * lv);
    col = add(col, mix(cAcc.rgb, vec3(1.0), 0.4), glowR(abs(d.x) - 0.5, 1.5 + 2.0 * doneFlash(1.2)) * doneFlash(1.2) * step(Rs, r) * lv);
    return col;
}
