// Neon Snake: a glowing snake of light beads slithers round the control on a smooth wandering path, its
// body shading through the theme palette from head to tail. It chases the pointer when it's inside,
// clicks make it lunge faster, holding grows it longer and the completed hold makes it flash.
vec2 path(float t) {
    vec2 c = uSize * 0.5;
    vec2 p = c + vec2(sin(t * 0.9) * uSize.x * 0.38 + sin(t * 0.37 + 1.0) * uSize.x * 0.08, sin(t * 1.4 + 0.5) * uSize.y * 0.32);
    return mix(p, uCursor + vec2(sin(t * 1.6) * 1.8, cos(t * 1.6)) * uSize.y * 0.55, 0.55 * uInside);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.75, 0.88 * lv);
    vec2 g = fract(q / 6.0) - 0.5;
    col = add(col, cFg.rgb, dotR(length(g) * 6.0, 0.45) * 0.08 * lv);
    float spd = 1.0 + 1.2 * clickFlash(1.0);
    float n = 14.0 + floor(uHold * 12.0);
    float rb = max(1.6, H * 0.08);
    float tt = uClock * spd;
    for (int k = 25; k >= 0; k--) {
        float fk = float(k);
        if (fk >= n) continue;
        vec2 p = path(tt - fk * 0.07);
        float r = rb * (1.0 - fk / (n + 4.0));
        float d = length(q - p);
        vec3 c = mix(pal5(fk / n * 0.8 + uClock * 0.05), vec3(1.0), doneFlash(0.8) * 0.6);
        col = add(col, c, glowR(d - r, r * 1.2) * 0.25 * lv);
        col = over(col, mix(c, vec3(1.0), 0.15 + 0.2 * (1.0 - fk / n)), dotR(d, r) * lv);
    }
    vec2 h0 = path(tt), h1 = path(tt - 0.02);
    vec2 fw = normalize(h0 - h1 + 1e-4), sd = vec2(-fw.y, fw.x);
    for (int e = 0; e < 2; e++) {
        vec2 ep = h0 + fw * rb * 0.35 + sd * rb * 0.45 * (e == 0 ? 1.0 : -1.0);
        col = over(col, cBg.rgb, dotR(length(q - ep), rb * 0.22) * lv);
    }
    return col;
}
