// Plasma Globe: plasma tendrils in theme colours writhe out from a glowing core to the edges of the
// control, forking and flickering. They lunge toward the pointer and pool where it touches, clicks fire
// extra arcs to the click, holding brightens the core and the completed hold floods the globe.
float tendril(vec2 q, vec2 a, vec2 b, float seed, float amp) {
    vec2 ab = b - a;
    float L = length(ab);
    vec2 dir = ab / max(L, 1.0), nrm = vec2(-dir.y, dir.x);
    float t = clamp(dot(q - a, dir) / max(L, 1.0), 0.0, 1.0);
    float off = (vnoise(vec2(t * 5.0 + seed, uClock * 3.0 + seed)) - 0.5) * 2.0 + (vnoise(vec2(t * 13.0 - seed, uClock * 5.0)) - 0.5) * 0.6;
    float dperp = dot(q - a, nrm) - off * amp * sin(t * 3.1416);
    float dl = dot(q - a, dir);
    return abs(dperp) + max(-dl, 0.0) + max(dl - L, 0.0);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 cc = uSize * 0.5;
    col = over(col, deepBg() * 0.7, 0.88 * lv);
    col = add(col, pal5(0.6), glowR(length((q - cc) / vec2(W / H, 1.0)) - H * 0.4, H * 0.3) * 0.12 * lv);
    for (int i = 0; i < 7; i++) {
        float fi = float(i);
        float a = fi / 7.0 * 6.2832 + sin(uClock * 0.6 + fi * 1.3) * 0.5;
        vec2 tgt = cc + vec2(cos(a) * W * 0.55, sin(a) * H * 0.6);
        if (uInside > 0.5 && i < 3) tgt = mix(tgt, uCursor, 0.85);
        if (i == 6 && uK0.w > 0.5 && uK0.z < 0.8) tgt = uK0.xy;
        float d = tendril(q, cc, tgt, fi * 7.1 + uSeed, H * 0.25);
        vec3 c = pal5(fi / 7.0 + uClock * 0.05);
        float fl = 0.7 + 0.3 * sin(uClock * 17.0 + fi * 3.0);
        col = add(col, c, (glowR(d, 2.0) * 0.4 + (1.0 - smoothstep(0.2, 0.9, d))) * fl * (1.0 + doneFlash(1.0)) * lv);
    }
    if (uInside > 0.5) col = add(col, mix(pal5(0.2), vec3(1.0), 0.5), glowR(length(q - uCursor), 4.0) * lv);
    col = add(col, mix(cAcc.rgb, vec3(1.0), 0.6), glowR(length(q - cc), H * (0.12 + 0.12 * uHold)) * 1.2 * lv);
    return col;
}
