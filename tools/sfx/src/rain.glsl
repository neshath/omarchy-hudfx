// Rain Glass: beads of rain sit on the glass and drops slide down leaving trails; the pointer wipes a
// clear patch; a click splashes; hold brings a downpour left to right.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002 && uK0.w < 0.5) return col;
    float wipe = uInside * (1.0 - smoothstep(uSize.y * 0.4, uSize.y * 0.9, length(q - uCursor)));
    vec3 glass = mix(cBlu.rgb, cBg.rgb, 0.55);
    col = over(col, glass, 0.35 * lv);
    // static beads
    vec2 cid = floor(q / 7.0);
    vec2 bp = (cid + 0.25 + 0.5 * vec2(hash2(cid + uSeed), hash2(cid + 5.0))) * 7.0;
    float br = 0.8 + 1.4 * hash2(cid * 3.0);
    if (hash2(cid * 1.3 + uSeed) > 0.5) {
        float d = length(q - bp);
        float bead = 1.0 - smoothstep(br - 0.6, br + 0.4, d);
        float hl = 1.0 - smoothstep(0.0, 0.8, length(q - bp + vec2(br * 0.35)));
        col = over(col, mix(glass * 0.6, vec3(0.85, 0.92, 1.0), 0.4), bead * lv * (1.0 - wipe) * 0.8);
        col = add(col, vec3(1.0), hl * bead * lv * (1.0 - wipe));
    }
    // sliding drops with trails
    float cols = 9.0 + 14.0 * uHold;
    float cw = uSize.x / cols;
    float ci = floor(q.x / cw);
    float hx = hash1(ci + uSeed);
    float x = (ci + 0.3 + 0.4 * hx) * cw + 1.5 * sin(q.y * 0.3 + ci);
    float sp = (0.25 + 0.35 * hash1(ci * 3.1)) * (1.0 + 2.5 * uHold);
    float dy = fract(uClock * sp + hx) * (uSize.y + 12.0) - 6.0;
    float on = max(cov(vec2(x, dy)), holdOf(uHold, x, uSize.x, 0.5, 0.08));
    float dd = length((q - vec2(x, dy)) * vec2(1.0, 0.75));
    float drop = 1.0 - smoothstep(1.4, 2.4, dd);
    float trail = (1.0 - smoothstep(0.3, 0.9, abs(q.x - x))) * step(q.y, dy) * exp(-(dy - q.y) / 10.0);
    col = over(col, vec3(0.86, 0.93, 1.0), (drop * 0.9 + trail * 0.35) * on * (1.0 - wipe * 0.7));
    col = add(col, vec3(0.9, 0.95, 1.0), (rings(q, 0.6, 50.0, 1.0) + bursts(q, 0.6, 50.0, 140.0, 1.0)) * 0.8);
    col = over(col, glass * 0.8, hcov(q) * 0.3);
    return col;
}
