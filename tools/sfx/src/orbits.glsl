// Orbits: a small star system circles the pointer. Planets in theme colours sweep round tilted
// elliptical orbits leaving glowing trails, inner ones faster. Holding spins the system up and widens
// it, clicks flare the star and the completed hold sends a pulse out through every orbit.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 c = uInside > 0.5 ? uCursor : vec2(W * (0.5 + 0.25 * sin(uClock * 0.35)), H * 0.5);
    col = over(col, deepBg(), 0.72 * lv);
    vec2 sg = fract(q / 9.0 + uSeed * 0.1) - 0.5;
    col = add(col, cFg.rgb, dotR(length(sg) * 9.0, 0.5) * step(0.8, hash2(floor(q / 9.0))) * 0.25 * lv);
    float r0 = length(q - c);
    vec3 star = mix(cYel.rgb, vec3(1.0), 0.45);
    col = add(col, star, glowR(r0, H * (0.1 + 0.08 * clickFlash(0.8))) * 1.0 * lv);
    col = add(col, star, dotR(r0, max(1.5, H * 0.06)) * lv);
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        float a = H * (0.28 + 0.26 * fi) * (1.0 + 0.3 * uHold);
        float b = a * 0.42;
        float tilt = 0.25 * fi - 0.4;
        float w = (1.7 / (1.0 + fi * 0.55)) * (1.0 + 2.0 * uHold);
        float th = uClock * w + hash1(fi + uSeed) * 6.28;
        vec2 e = rot(-tilt) * (q - c);
        float dE = abs(length(e / vec2(a, b)) - 1.0) * b;
        float ph = atan(e.y / b, e.x / a);
        float behind = mod(th - ph, 6.2832);
        vec3 pc = pal5(fi / 5.0 + 0.1);
        col = add(col, pc, (1.0 - smoothstep(0.3, 1.2, dE)) * (0.08 + 0.9 * exp(-behind * 1.4) + doneFlash(1.0) * exp(-pow(behind - uDone * 6.0, 2.0))) * lv);
        vec2 pp = c + rot(tilt) * vec2(cos(th) * a, sin(th) * b);
        float pr = max(1.4, H * (0.045 + 0.02 * hash1(fi * 3.0)));
        float d = length(q - pp);
        col = add(col, pc, glowR(d - pr, pr * 1.2) * 0.6 * lv);
        col = over(col, mix(pc, vec3(1.0), 0.2), dotR(d, pr) * lv);
    }
    return col;
}
