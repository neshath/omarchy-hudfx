// Seven-Segment: a lab instrument readout of glowing segments over faint unlit ghosts, a counter running
// through values. Inside, it reads out where the pointer is, clicks zero it with a flash, holding spins
// the digits left to right and the completed hold blinks a row of eights.
const int SEG7[10] = int[](63, 6, 91, 79, 102, 109, 125, 7, 127, 111);
float segD(vec2 p, int s, float w, float h) {
    float m = h * 0.5, g = h * 0.07;
    vec2 a, b;
    if (s == 0) { a = vec2(g, 0.0); b = vec2(w - g, 0.0); }
    else if (s == 1) { a = vec2(w, g); b = vec2(w, m - g); }
    else if (s == 2) { a = vec2(w, m + g); b = vec2(w, h - g); }
    else if (s == 3) { a = vec2(g, h); b = vec2(w - g, h); }
    else if (s == 4) { a = vec2(0.0, m + g); b = vec2(0.0, h - g); }
    else if (s == 5) { a = vec2(0.0, g); b = vec2(0.0, m - g); }
    else { a = vec2(g, m); b = vec2(w - g, m); }
    return sdSegment(p, a, b);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.75, 0.9 * lv);
    float dh = H * 0.56, dw = dh * 0.5;
    float pitch = dw + dh * 0.34;
    float n = max(1.0, floor((W - 6.0) / pitch));
    float x0 = (W - n * pitch) * 0.5 + dh * 0.17;
    float ti = floor((q.x - x0 + dh * 0.17) / pitch);
    if (ti >= 0.0 && ti <= n - 1.0) {
        vec2 p = q - vec2(x0 + ti * pitch, (H - dh) * 0.5);
        p.x -= (dh * 0.5 - p.y) * 0.12;
        float val = floor(uClock * 7.0 + 4096.0 + uSeed * 13.0);
        if (uInside > 0.5) val = floor(uCursor.x) * 1000.0 + floor(uCursor.y);
        if (clickFlash(0.7) > 0.0) val = 0.0;
        float dig = mod(floor(val / pow(10.0, n - 1.0 - ti)), 10.0);
        float hd = holdOf(uHold, x0 + (ti + 0.5) * pitch, W, 0.5, 0.05);
        if (hd > 0.5) dig = mod(floor(uClock * 24.0 + ti * 3.0), 10.0);
        bool blink = uDone < 1.4;
        if (blink) dig = 8.0;
        int mask = SEG7[int(dig)];
        float on = 1e3, ghost = 1e3;
        for (int s = 0; s < 7; s++) {
            float d = segD(p, s, dw, dh);
            ghost = min(ghost, d);
            if (((mask >> s) & 1) == 1) on = min(on, d);
        }
        float th = max(0.8, dh * 0.065);
        float lit = blink ? step(0.5, fract(uDone * 4.0)) : 1.0;
        vec3 sc = mix(cAcc.rgb, cRed.rgb, 0.25);
        col = add(col, sc * 0.1, dotR(ghost, th) * lv);
        col = add(col, mix(sc, vec3(1.0), 0.45), dotR(on, th) * lit * lv);
        col = add(col, sc, glowR(on, 2.6) * 0.45 * lit * lv);
        col = add(col, vec3(1.0), clickFlash(0.3) * 0.15 * lv);
    }
    return col;
}
