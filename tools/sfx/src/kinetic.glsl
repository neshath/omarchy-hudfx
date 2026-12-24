// Kinetic Type: giant letters in a blocky display face roll past behind the label, alternating solid and
// outline and skewing with the pointer's speed. Holding speeds the line up and floods the outlines with
// the accent left to right.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    float px = max(2.0, floor(H / 6.0));
    float gw = 4.0 * px;
    float y0 = floor((H - 5.0 * px) * 0.5);
    float skew = clamp(uVel.x / 1400.0, -0.6, 0.6) * uInside;
    float off = uClock * 22.0 + uHold * uHold * 520.0;
    vec2 p = vec2(q.x + (q.y - H * 0.5) * skew + off, q.y - y0);
    float ci = floor(p.x / gw);
    vec2 lp = vec2(p.x - ci * gw, p.y);
    vec2 gp = floor(lp / px);
    float bits = letterOf(hash1(ci * 0.37 + uSeed));
    float on = gly(bits, gp);
    if (on < 0.5) return col;
    vec2 f = lp / px - gp - 0.5;
    float t = min(0.45, 1.3 / px);
    float edge = 0.0;
    if (gly(bits, gp + vec2(-1.0, 0.0)) < 0.5) edge = max(edge, step(f.x, -0.5 + t));
    if (gly(bits, gp + vec2(1.0, 0.0)) < 0.5) edge = max(edge, step(0.5 - t, f.x));
    if (gly(bits, gp + vec2(0.0, -1.0)) < 0.5) edge = max(edge, step(f.y, -0.5 + t));
    if (gly(bits, gp + vec2(0.0, 1.0)) < 0.5) edge = max(edge, step(0.5 - t, f.y));
    bool outline = mod(ci, 2.0) > 0.5;
    float hc = hcov(q);
    vec3 fg = mix(cFg.rgb, vec3(1.0), 0.2);
    if (outline) {
        col = over(col, cAcc.rgb, (1.0 - edge) * hc * 0.65 * lv);
        col = over(col, mix(fg, cAcc.rgb, hc), edge * 0.75 * lv);
    } else {
        col = over(col, mix(fg, cAcc.rgb, hc * 0.5), 0.34 * lv);
    }
    return col;
}
