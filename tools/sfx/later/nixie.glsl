// Nixie Tubes: a row of glass tubes with glowing wire numerals behind a fine mesh, counting away like a lab
// counter. Tubes near the pointer spin through digits like a slot machine, clicks scramble every tube,
// holding spins them left to right and the completed hold lights every segment and flashes.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.7, 0.9 * lv);
    float th = H * 0.82, tw = th * 0.6;
    float n = max(1.0, floor(W / (tw + 3.0)));
    float pitch = W / n;
    float ti = clamp(floor(q.x / pitch), 0.0, n - 1.0);
    vec2 tc = vec2((ti + 0.5) * pitch, H * 0.5);
    vec2 lp = q - tc;
    float env = sdRound(lp, vec2(tw * 0.5, th * 0.5), tw * 0.45);
    float glass = fill(env);
    vec3 warm = mix(cAcc.rgb, cOra.rgb, 0.35);
    float near = exp(-abs(uCursor.x - tc.x) / (H * 0.7)) * uInside;
    float hc = holdOf(uHold, tc.x, W, 0.5, 0.05);
    float spin = clamp(near + hc + clickFlash(0.9), 0.0, 1.0);
    float dig = mod(floor(floor(uClock * 3.0 + uSeed) / pow(10.0, n - 1.0 - ti)), 10.0);
    if (spin > 0.08) dig = floor(hash1(floor(uClock * (8.0 + 22.0 * spin)) + ti * 7.1) * 10.0);
    if (uDone < 1.2) dig = 8.0;
    vec2 gs = vec2(tw * 0.6 / 3.0, th * 0.62 / 5.0);
    vec2 gp = (lp + vec2(tw * 0.3, th * 0.31)) / gs;
    vec2 cell = floor(gp);
    float dmin = 1e3;
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
        vec2 c2 = cell + vec2(float(i), float(j));
        if (gly(DIG[int(dig)], c2) > 0.5) dmin = min(dmin, length((gp - c2 - 0.5) * gs));
    }
    float wire = dotR(dmin, max(0.8, gs.x * 0.24));
    float glow = glowR(dmin, gs.x * 0.7);
    float mesh = step(0.5, fract(q.x * 0.5)) * step(0.5, fract(q.y * 0.5));
    vec3 c = warm * 0.07 + mix(warm, vec3(1.0), 0.5) * wire * 1.1 + warm * glow * 0.55;
    c *= 1.0 - 0.2 * mesh;
    c += vec3(1.0) * 0.09 * fill(abs(lp.x + tw * 0.27) - 0.6) * smoothstep(th * 0.5, 0.0, abs(lp.y));
    c += cAcc.rgb * doneFlash(0.6) * 0.45;
    col = add(col, c * glass, lv);
    col = add(col, cFg.rgb * 0.22, (1.0 - smoothstep(0.0, 1.0, abs(env))) * lv);
    return col;
}
