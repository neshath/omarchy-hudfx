// Boot Log: a Linux boot scrolling up the panel, "[  OK  ]" in green before each service line and the odd
// "[FAILED]" in red. Holding races the boot along and the completed hold lands on a highlighted
// "reached target" line.
const float T_OK[6] = float[](0.0, 0.0, 11114.0, 23861.0, 0.0, 0.0);
const float T_FAIL[6] = float[](31140.0, 11245.0, 29847.0, 18727.0, 31143.0, 27502.0);
const float T_BR[2] = float[](0.0, 0.0);
const float T_START[7] = float[](14478.0, 29842.0, 11245.0, 27565.0, 29842.0, 31143.0, 27502.0);
const float T_REACH[7] = float[](27565.0, 31143.0, 11245.0, 14627.0, 23533.0, 31143.0, 27502.0);
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float lh = 8.0;
    float off = uClock * 9.0 + uHold * uHold * 360.0 + (1.0 - exp(-4.0 * min(uDone, 3.0))) * 640.0;
    float y = q.y + off;
    float line = floor(y / lh);
    float fy = y - line * lh;
    float cx = floor((q.x - 3.0) / 4.0);
    vec2 fp = vec2(q.x - 3.0 - cx * 4.0, fy - 1.5);
    vec2 gp = floor(fp);
    float h = hash1(line * 1.37 + uSeed);
    bool fail = h < 0.05;
    float lastLine = floor((uSize.y - 1.0 + off) / lh);
    bool reach = uDone < 1.6 && line == lastLine;
    float g = 0.0; vec3 c = cFg.rgb; float a = 0.4;
    if (cx == 0.0) { g = gly(T_BR[0], gp); c = cFg.rgb; a = 0.6; }
    else if (cx >= 1.0 && cx <= 6.0) { int i = int(cx - 1.0); g = gly(fail ? T_FAIL[i] : T_OK[i], gp); c = fail ? cRed.rgb : cGrn.rgb; a = 1.0; }
    else if (cx == 7.0) { g = gly(T_BR[1], gp); a = 0.6; }
    else if (cx >= 9.0 && cx <= 15.0) { int i = int(cx - 9.0); g = gly(reach ? T_REACH[i] : T_START[i], gp); a = reach ? 1.0 : 0.55; c = reach ? cAcc.rgb : cFg.rgb; }
    else {
        float k = cx - 17.0;
        float len = 6.0 + floor(hash1(line * 5.3) * 30.0);
        float wl = 3.0 + floor(hash1(line * 2.1) * 6.0);
        float isCh = step(0.0, k) * step(k, len) * step(mod(k, wl + 1.0), wl - 0.5);
        g = gly(letterOf(hash2(vec2(cx, line))), gp) * isCh;
        float svc = step(k, wl - 0.5);
        c = svc > 0.5 ? mix(cFg.rgb, vec3(1.0), 0.4) : cFg.rgb;
        a = svc > 0.5 ? 0.75 : 0.32;
    }
    float age = 0.35 + 0.65 * smoothstep(0.0, uSize.y * 0.8, q.y);
    if (reach) col = over(col, cAcc.rgb * 0.35, (1.0 - uDone / 1.6) * lv);
    col = add(col, c, g * a * age * lv);
    return col;
}
