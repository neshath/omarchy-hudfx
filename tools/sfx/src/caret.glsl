// Caret: an editor buffer of dim, syntax-coloured code with relative line numbers. A block cursor snaps to
// the character grid under the pointer and smears between cells as it moves, the way modern Neovim
// front-ends animate it. Holding makes a visual selection through the buffer, the completed hold flashes
// the yank highlight, and clicks throw a spray of cursor particles.
vec3 tokCol(float h) {
    if (h < 0.22) return cMag.rgb;
    if (h < 0.38) return cGrn.rgb;
    if (h < 0.48) return cOra.rgb;
    if (h < 0.62) return cBlu.rgb;
    return cFg.rgb;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    vec2 cs = vec2(5.0, 8.0);
    float rows = max(1.0, floor((uSize.y - 2.0) / cs.y));
    float cols = floor((uSize.x - 4.0) / cs.x);
    vec2 pad = vec2(3.0, floor((uSize.y - rows * cs.y) * 0.5));
    vec2 cell = floor((q - pad) / cs);
    vec2 fp = q - pad - cell * cs;
    if (cell.y < 0.0 || cell.y >= rows || cell.x < 0.0 || cell.x >= cols) return col;
    vec2 fc = focus();
    vec2 lo = vec2(4.0, 0.0), hi = vec2(cols - 1.0, rows - 1.0);
    vec2 cur = clamp(floor((fc - pad) / cs), lo, hi);
    vec2 tail = clamp(floor((fc - uVel * 0.08 - pad) / cs), lo, hi);
    float line = cell.y + floor(uSeed * 7.0);
    if (cell.x < 3.0) {
        float rel = abs(cell.y - cur.y);
        float num = rel < 0.5 ? cell.y + 1.0 + floor(uSeed * 3.0) : rel;
        float digit = cell.x == 2.0 ? mod(num, 10.0) : (cell.x == 1.0 && num >= 10.0 ? floor(num / 10.0) : -1.0);
        float gl = digit >= 0.0 ? glyIn(fp, digitOf(digit), vec2(1.0, 1.5), vec2(1.0)) : 0.0;
        col = add(col, rel < 0.5 ? cYel.rgb : cFg.rgb * 0.5, gl * 0.75 * lv);
    }
    float ind = floor(hash1(line * 3.1) * 3.0) * 2.0 + 4.0;
    float len = ind + 5.0 + floor(hash1(line * 5.7) * max(cols - ind - 4.0, 1.0) * 0.9);
    float wl = 2.0 + floor(hash1(line * 1.3) * 5.0);
    float k = cell.x - ind;
    float wi = floor(k / (wl + 1.0));
    float isCh = step(ind, cell.x) * step(cell.x, len - 1.0) * step(mod(k, wl + 1.0), wl - 0.5);
    float gp = glyIn(fp, letterOf(hash2(cell + vec2(0.0, line * 13.0))), vec2(1.0, 1.5), vec2(1.0)) * isCh;
    vec3 tc = tokCol(hash2(vec2(wi, line)));
    float idx = cell.y * cols + cell.x;
    float selP = max(uHold, step(uDone, 0.6));
    float sel = step(idx, selP * rows * cols) * step(0.01, selP) * step(3.0, cell.x);
    float yank = doneFlash(0.6);
    col = over(col, mix(cAcc.rgb, vec3(1.0), 0.1) * 0.5, sel * (0.35 + 0.45 * yank) * lv);
    col = add(col, tc, gp * (0.5 + 0.35 * sel) * lv);
    vec2 a = (tail + 0.5) * cs + pad, b = (cur + 0.5) * cs + pad;
    vec2 ab = b - a;
    float t = clamp(dot(q - a, ab) / max(dot(ab, ab), 1e-3), 0.0, 1.0);
    float dcur = sdBox(q - mix(a, b, t), cs * 0.5 - 0.3);
    float blink = uSpeed < 40.0 ? 0.6 + 0.4 * cos(uClock * 5.0) : 1.0;
    float cm = fill(dcur) * mix(0.4, 1.0, t) * blink * uInside;
    vec3 cc = mix(cAcc.rgb, vec3(1.0), 0.2);
    col = over(col, cc, cm * lv);
    if (cell.x == cur.x && cell.y == cur.y) col = over(col, cBg.rgb, gp * cm * lv);
    col = add(col, cc, exp(-max(dcur, 0.0) / 3.0) * 0.3 * uInside * lv);
    col = add(col, cc, bursts(q, 0.6, 110.0, 120.0, 1.6) * 0.9);
    return col;
}
