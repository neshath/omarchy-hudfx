// Eclipse: a dark moon slides across a blazing star while the corona streams out in theme-coloured
// filaments that shimmer and twist, strongest at totality. The pointer drags the moon, clicks flare the
// corona, holding draws the moon into totality and the completed hold fires a diamond ring.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 sc = uSize * 0.5;
    float R = H * 0.3;
    float mx = sc.x + R * 2.4 * sin(uClock * 0.45);
    if (uInside > 0.5) mx = uCursor.x;
    mx = mix(mx, sc.x, eio(uHold));
    if (uDone < 3.0) mx = sc.x + R * 0.04;
    vec2 mc = vec2(mx, sc.y + (uInside > 0.5 ? (uCursor.y - sc.y) * 0.3 : 0.0));
    float tot = 1.0 - smoothstep(0.0, R * 1.2, length(mc - sc));
    col = over(col, deepBg() * mix(0.9, 0.5, tot), 0.85 * lv);
    col = add(col, cFg.rgb, starsAt(q, 7.0, 0.14) * tot * 0.8 * lv);
    vec2 d = q - sc;
    float r = length(d), ang = atan(d.y, d.x);
    float st = vnoise(vec2(ang * 4.0 + sin(uClock * 0.3) * 0.5, uClock * 0.35)) * 0.7 + vnoise(vec2(ang * 11.0, uClock * 0.6)) * 0.3;
    float cor = exp(-max(r - R, 0.0) / (H * (0.12 + 0.45 * st) * (1.0 + clickFlash(1.0)))) * step(R * 0.98, r);
    vec3 cc = mix(pal5(st * 0.8 + 0.1 + uClock * 0.02), vec3(1.0), 0.35);
    col = add(col, cc, cor * (0.25 + 0.95 * tot) * lv);
    vec3 sun = mix(cYel.rgb, vec3(1.0), 0.6);
    col = over(col, sun, dotR(r, R) * lv);
    col = add(col, sun, glowR(r - R, H * 0.2) * (1.0 - tot) * 0.6 * lv);
    float md = length(q - mc);
    col = over(col, cBg.rgb * 0.35, dotR(md, R * 1.02) * lv);
    col = add(col, cc, glowR(abs(md - R * 1.02), 1.0) * tot * 0.6 * lv);
    if (uDone < 3.0) {
        float f = doneFlash(1.5);
        vec2 dp = sc + vec2(R * 0.72, -R * 0.7);
        vec2 dd = abs(q - dp);
        col = add(col, vec3(1.0), (glowR(length(dd), 2.5 + 4.0 * f) + glowR(dd.x, 0.6) * glowR(dd.y, H * 0.4 * f) + glowR(dd.y, 0.6) * glowR(dd.x, H * 0.8 * f)) * (0.4 + f) * lv);
    }
    return col;
}
