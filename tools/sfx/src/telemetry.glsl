// Telemetry: a live lap trace scrolling past, with speed over a faint grid and throttle and brake bars
// beneath. The pointer is a cursor reading the trace, holding scrolls faster with a filled area, and the
// completed hold turns the trace purple for a personal best.
float spdAt(float u) { return 0.55 + 0.28 * sin(u * 0.9 + 1.0) + 0.12 * sin(u * 2.1 + 0.3) + 0.06 * sin(u * 4.7); }
float dspd(float u) { return 0.252 * cos(u * 0.9 + 1.0) + 0.252 * cos(u * 2.1 + 0.3) + 0.282 * cos(u * 4.7); }
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    float off = uClock * 30.0 + uHold * uHold * 420.0;
    float top = H * 0.1, gh = H * 0.58, by0 = H * 0.76, by1 = H * 0.94;
    float sc = 45.0;
    float u = (q.x + off) / sc;
    float s = spdAt(u), ds = dspd(u);
    float yT = top + (1.0 - s) * gh;
    float slope = -ds * gh / sc;
    float d = abs(q.y - yT) / sqrt(1.0 + slope * slope);
    float gx = abs(fract((q.x + off) / 30.0) - 0.5) * 30.0;
    float gy = abs(fract((q.y - top) / (gh / 4.0) + 0.5) - 0.5) * gh / 4.0;
    float grid = (1.0 - smoothstep(0.0, 0.8, min(gx, gy))) * step(top - 1.0, q.y) * step(q.y, top + gh + 1.0);
    col = add(col, cFg.rgb, grid * 0.08 * lv);
    float pb = doneFlash(1.8);
    vec3 lc = mix(mix(cAcc.rgb, cRed.rgb, smoothstep(-0.1, -0.35, ds)), cMag.rgb, pb);
    float area = step(yT, q.y) * step(q.y, top + gh) * (1.0 - (q.y - yT) / max(top + gh - yT, 1.0));
    col = add(col, lc, area * (0.06 + 0.16 * uHold + 0.2 * pb) * lv);
    col = add(col, mix(lc, vec3(1.0), 0.25), ((1.0 - smoothstep(0.4, 1.3, d)) + exp(-d / 2.5) * 0.3) * lv);
    if (q.y > by0 && q.y < by1) {
        float bin = floor((q.x + off) / 3.0) * 3.0;
        float bd = dspd((bin - 0.0) / sc);
        float thr = clamp(bd * 2.6 + 0.35, 0.0, 1.0), brk = clamp(-bd * 3.0 - 0.25, 0.0, 1.0);
        float colm = step(0.8, mod(q.x + off, 3.0));
        float hgt = (by1 - q.y) / (by1 - by0);
        col = add(col, cGrn.rgb, step(hgt, thr) * colm * 0.55 * lv);
        col = add(col, cRed.rgb, step(hgt, brk) * colm * 0.8 * lv);
    }
    vec2 fc = focus();
    float cl = (1.0 - smoothstep(0.3, 1.0, abs(q.x - fc.x))) * step(top, q.y) * step(q.y, by1) * uInside;
    col = add(col, cFg.rgb, cl * 0.45 * lv);
    float fy = top + (1.0 - spdAt((fc.x + off) / sc)) * gh;
    float dd = length(q - vec2(fc.x, fy));
    col = add(col, vec3(1.0), ((1.0 - smoothstep(1.8, 2.6, dd)) + exp(-dd / 3.0) * 0.4) * uInside * lv);
    return col;
}
