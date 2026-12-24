// Statusline: a Neovim-style status bar along the bottom edge, with mode, branch, file, diagnostics,
// progress and cursor position between slanted dividers, and "~" for the empty lines above. Holding
// switches NORMAL to INSERT and runs the progress up; the completed hold flashes DONE.
const float T_NORMAL[6] = float[](27501.0, 11114.0, 27565.0, 24557.0, 11245.0, 18727.0);
const float T_INSERT[6] = float[](29847.0, 27501.0, 14478.0, 31143.0, 27565.0, 29842.0);
const float T_DONE[6] = float[](27502.0, 11114.0, 27501.0, 31143.0, 0.0, 0.0);
const float T_FILE[6] = float[](27565.0, 31143.0, 11245.0, 27502.0, 24557.0, 31143.0);
const float T_MAIN[6] = float[](24557.0, 11245.0, 29847.0, 27501.0, 0.0, 0.0);
float word6(vec2 p, int which, float s) {
    if (p.y < 0.0 || p.y >= 5.0 * s || p.x < 0.0) return 0.0;
    float ci = floor(p.x / (4.0 * s));
    if (ci > 5.0) return 0.0;
    int i = int(ci);
    float bits = which == 0 ? T_NORMAL[i] : (which == 1 ? T_INSERT[i] : (which == 2 ? T_DONE[i] : (which == 3 ? T_FILE[i] : T_MAIN[i])));
    return gly(bits, floor(vec2(p.x - ci * 4.0 * s, p.y) / s));
}
float num3(vec2 p, float v, float s) {   // right-aligned up to 3 digits ending at p.x = 0
    float ci = floor(-p.x / (4.0 * s));
    if (p.x > 0.0 || ci > 2.0 || p.y < 0.0 || p.y >= 5.0 * s) return 0.0;
    float dgt = mod(floor(v / pow(10.0, ci)), 10.0);
    if (ci > 0.0 && v < pow(10.0, ci)) return 0.0;
    return gly(digitOf(dgt), floor(vec2(p.x + (ci + 1.0) * 4.0 * s, p.y) / s));
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y, W = uSize.x;
    float barH = clamp(floor(H * 0.34), 9.0, 15.0);
    float s = barH >= 14.0 ? 2.0 : 1.0;
    float y0 = H - barH, yc = y0 + barH * 0.5, ty = y0 + floor((barH - 5.0 * s) * 0.5);
    if (q.y < y0) {
        float ln = floor(q.y / 8.0);
        vec2 tp = vec2(q.x - 3.0, q.y - ln * 8.0 - 3.5);
        float tl = (1.0 - smoothstep(0.35, 0.9, abs(tp.y - sin(tp.x * 1.4) * 0.8))) * step(0.0, tp.x) * step(tp.x, 4.0);
        col = add(col, cBlu.rgb, tl * 0.5 * lv);
        return col;
    }
    float done = step(uDone, 1.5) * (1.0 - uHolding);
    int mode = done > 0.5 ? 2 : (uHold > 0.02 ? 1 : 0);
    vec3 mc = mode == 2 ? cMag.rgb : (mode == 1 ? cGrn.rgb : cAcc.rgb);
    float slant = (barH * 0.5 - abs(q.y - yc)) * 0.6;
    float u = 4.0 * s;
    float x0 = 6.0 * u + 10.0;
    float x1 = x0 + 4.0 * u + 18.0;
    float x2 = x1 + 6.0 * u + 18.0;
    col = over(col, mix(cBg.rgb, cFg.rgb, 0.07), lv * 0.95);
    if (q.x < x0 + slant) {
        col = over(col, mc, lv);
        col = over(col, cBg.rgb, word6(q - vec2(5.0, ty), mode, s) * lv);
    } else if (q.x < x1 + slant) {
        col = over(col, mix(cBg.rgb, cFg.rgb, 0.2), lv);
        float br = (1.0 - smoothstep(0.4, 1.0, abs(length(q - vec2(x0 + 8.0, yc)) - 1.8)));
        col = add(col, cFg.rgb, br * 0.8 * lv);
        col = add(col, cFg.rgb, word6(q - vec2(x0 + 14.0, ty), 4, s) * 0.85 * lv);
    } else if (q.x < x2) {
        col = add(col, cFg.rgb, word6(q - vec2(x1 + 10.0, ty), 3, s) * 0.8 * lv);
        float mod_ = 1.0 - smoothstep(1.2, 1.9, length(q - vec2(x1 + 12.0 + 6.0 * u, yc)));
        col = add(col, cOra.rgb, mod_ * step(0.02, uHold) * lv);
        float dr = 1.0 - smoothstep(1.2, 1.9, length(q - vec2(x2 - 2.0, yc)));
        col = add(col, cRed.rgb, dr * lv);
    }
    // right side: progress block, then the cursor position
    float rw = 3.0 * u + 12.0;
    float rx0 = W - rw;
    if (q.x > rx0 - slant) {
        col = over(col, mc, lv);
        float pct = floor(clamp(uHold + done, 0.0, 1.0) * 100.0 + 0.5);
        col = over(col, cBg.rgb, num3(q - vec2(W - 6.0, ty), pct, s) * lv);
        float pb = step(q.y, y0 + 1.5) * step(q.x, rx0 + rw * clamp(uHold + done, 0.0, 1.0));
        col = add(col, vec3(1.0), pb * 0.6 * lv);
    } else if (q.x > rx0 - rw - 6.0 - slant) {
        col = over(col, mix(cBg.rgb, cFg.rgb, 0.2), lv);
        float cx = floor(clamp(focus().x / 5.0, 0.0, 999.0));
        col = add(col, cFg.rgb, num3(q - vec2(rx0 - 10.0, ty), cx + 1.0, s) * 0.85 * lv);
    }
    return col;
}
