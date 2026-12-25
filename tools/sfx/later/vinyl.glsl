// Vinyl: a record spins on the platter, its grooves catching a sweeping sheen and its label printed in
// theme colours. The pointer scratches it back and forth, clicks drop the needle with a flash, holding
// spins it up to speed left to right and the completed hold makes the label pulse to a beat.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.8, 0.88 * lv);
    float R = min(W * 0.45, H * 1.1);
    vec2 c = vec2(W * 0.5, H * 0.5 + R * 0.62);
    vec2 p = q - c;
    float r = length(p);
    float spin = uClock * (2.0 + 4.0 * uHold);
    if (uInside > 0.5) spin += sin(uClock * 6.0) * 1.2 * (uCursor.x / W - 0.5) * 4.0;
    float a = atan(p.y, p.x);
    float ar = a + spin;
    float groove = 0.5 + 0.5 * sin(r * 2.2 + vnoise(vec2(r * 0.3, 0.0)) * 3.0);
    vec2 L = lightPos();
    float la = atan(L.y - c.y, L.x - c.x);
    float sheen = pow(abs(cos(a - la)), 24.0) + pow(abs(cos(a - la + 3.1416 * 0.5)), 60.0) * 0.4;
    float disc = 1.0 - smoothstep(R - 1.0, R, r);
    vec3 vc = vec3(0.04) + vec3(0.06) * groove;
    vc += mix(pal5(r / R + uClock * 0.05), vec3(1.0), 0.4) * sheen * (0.25 + 0.35 * groove);
    col = over(col, vc, disc * lv);
    float lr = R * 0.32 * (1.0 + 0.05 * (uDone < 3.0 ? pow(1.0 - fract(uDone * 2.1), 3.0) : 0.0));
    float label = 1.0 - smoothstep(lr - 0.8, lr, r);
    vec3 lc = mix(cAcc.rgb, pal5(0.6), step(0.0, sin(ar * 2.0))) ;
    lc = mix(lc, pal5(0.3), smoothstep(lr * 0.55, lr * 0.5, r) * (1.0 - smoothstep(lr * 0.15, lr * 0.1, r)));
    col = over(col, lc * (0.75 + 0.35 * sheen), label * lv);
    col = over(col, cBg.rgb, dotR(r, max(1.2, lr * 0.08)) * lv);
    float cf = clickFlash(0.6);
    col = add(col, vec3(1.0), cf * glowR(abs(r - R * 0.8), 2.0) * lv);
    return col;
}
