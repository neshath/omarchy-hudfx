// Mandala: rings of petals, polygons and dotted circles turn against each other in theme colours,
// blooming open and closed like a living mandala. Its centre follows the pointer, clicks bloom it outward,
// holding lights the rings accent left to right and the completed hold makes the whole thing flare.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 c = uInside > 0.5 ? mix(uSize * 0.5, uCursor, 0.6) : uSize * 0.5;
    vec2 d = q - c;
    float r = length(d) / H;
    float a = atan(d.y, d.x);
    float bloom = 0.85 + 0.15 * sin(uClock * 1.2) + 0.5 * clickFlash(1.0) + 0.4 * doneFlash(1.2);
    col = over(col, deepBg() * 0.75, 0.9 * lv);
    float hc = holdOf(uHold, q.x, W, 0.5, 0.05);
    for (int i = 0; i < 6; i++) {
        float fi = float(i);
        float rr = (0.12 + 0.17 * fi) * bloom;
        float n = 6.0 + 2.0 * fi;
        float sgn = mod(fi, 2.0) < 0.5 ? 1.0 : -1.0;
        float aa = a + sgn * uClock * (0.3 - 0.03 * fi);
        vec3 c1 = mix(pal5(fi / 6.0 + uClock * 0.03), cAcc.rgb, hc * 0.7);
        float sector = mod(aa, 6.2832 / n) - 3.1416 / n;
        if (mod(fi, 3.0) < 1.0) {
            vec2 pp = vec2(r * cos(sector), r * sin(sector)) - vec2(rr, 0.0);
            float pet = length(pp / vec2(0.07 + 0.02 * fi, 0.03 + 0.008 * fi)) - 1.0;
            col = add(col, c1, (glowR(abs(pet) * 0.04 * H, 0.8) * 0.9 + (1.0 - smoothstep(-0.2, 0.0, pet)) * 0.12) * lv);
        } else if (mod(fi, 3.0) < 2.0) {
            float poly = r * cos(sector) - rr;
            col = add(col, c1, glowR(abs(poly) * H, 0.7) * smoothstep(rr * 1.3, rr, r) * lv);
        } else {
            vec2 pp = vec2(r * cos(sector), r * sin(sector)) - vec2(rr, 0.0);
            col = add(col, c1, (dotR(length(pp) * H, 1.4) + glowR(abs(r - rr) * H, 0.4) * 0.3) * lv);
        }
    }
    col = add(col, mix(cAcc.rgb, vec3(1.0), 0.5), glowR(r * H, H * 0.06) * lv);
    return col;
}
