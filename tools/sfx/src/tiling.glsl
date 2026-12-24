// Tiling: a tiling window manager in miniature. Windows split in as you hover, each new one halving the
// newest along its longer side with an eased slide, and the window under the pointer wears the gradient
// isAct border. Holding spawns more windows, clicks flash the focused border and the completed hold
// pulses them all.
bool inR(vec2 p, vec4 r) { return p.x >= r.x && p.x < r.z && p.y >= r.y && p.y < r.w; }
float splitAge(float k) {
    if (k < 2.5) return clamp((uSince * 2.2 - (k - 1.0)) * 2.5, 0.0, 1.0) * step(0.02, uP);
    return clamp((uHold * 4.6 - (k - 3.0)) * 2.5, 0.0, 1.0);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float gap = 3.0;
    vec4 rem = vec4(gap * 0.5, gap * 0.5, uSize.x - gap * 0.5, uSize.y - gap * 0.5);
    vec4 win = rem, fwin = rem;
    vec2 fc = focus();
    bool found = false, ffound = false;
    float wid = 0.0, age = 1.0;
    for (int k = 1; k < 7; k++) {
        float a = splitAge(float(k));
        if (a <= 0.0) break;
        bool vert = (rem.z - rem.x) > (rem.w - rem.y) * 1.6;
        float f = mix(1.0, 0.5, eout(a));
        vec4 A, B;
        if (vert) { float xm = mix(rem.x, rem.z, f); A = vec4(rem.xy, xm, rem.w); B = vec4(xm, rem.y, rem.zw); }
        else { float ym = mix(rem.y, rem.w, f); A = vec4(rem.xy, rem.z, ym); B = vec4(rem.x, ym, rem.zw); }
        if (!found && inR(q, A)) { win = A; found = true; wid = float(k - 1); }
        if (!ffound && inR(fc, A)) { fwin = A; ffound = true; }
        rem = B;
        if (!found) { win = rem; wid = float(k); age = a; }
        if (!ffound) fwin = rem;
    }
    vec2 c = (win.xy + win.zw) * 0.5;
    vec2 hs = (win.zw - win.xy) * 0.5 - gap * 0.5;
    if (hs.x < 1.0 || hs.y < 1.0) return col;
    float d = sdRound(q - c, hs, min(4.0, min(hs.x, hs.y)));
    bool isAct = uInside > 0.5 && win == fwin;
    col = over(col, mix(cBg.rgb, cFg.rgb, 0.06), fill(d) * 0.7 * lv);
    // content: a prompt and a few lines of output
    vec2 lp = q - win.xy - vec2(gap + 2.0, gap + 2.0);
    float ln = floor(lp.y / 4.0);
    float llen = (ln == 0.0 ? 0.35 : 0.2 + 0.6 * hash1(ln * 3.7 + wid * 11.0 + uSeed)) * (hs.x * 2.0 - 8.0);
    float bar = step(0.0, lp.x) * step(lp.x, llen) * step(0.0, lp.y) * step(mod(lp.y, 4.0), 1.5) * step(lp.y, hs.y * 2.0 - 6.0);
    col = add(col, ln == 0.0 ? cGrn.rgb : cFg.rgb, bar * fill(d) * (ln == 0.0 ? 0.5 : 0.22) * age * lv);
    float bd = 1.0 - smoothstep(0.5, 1.3, abs(d + 0.8));
    float t = dot(q - win.xy, vec2(0.7071)) / max(length(win.zw - win.xy), 1.0);
    vec3 grad = mix(cAcc.rgb, cCyn.rgb, 0.5 + 0.5 * sin(t * 6.2832 - uClock * 1.5));
    float flash = clickFlash(0.45) + doneFlash(0.7);
    vec3 bc = isAct ? mix(grad, vec3(1.0), 0.3 * flash) : mix(vec3(0.38), cAcc.rgb, doneFlash(0.7));
    col = over(col, bc, bd * (isAct ? 1.0 : 0.65) * lv);
    if (isAct) col = add(col, grad, exp(-max(d, 0.0) / 3.0) * (1.0 - fill(d)) * 0.25 * lv);
    return col;
}
