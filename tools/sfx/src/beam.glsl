// Beam: two comets of light chase around the control's border over a faint dot grid, trailing a gradient
// from magenta through the accent to a white-hot head; the border also brightens where the pointer is
// nearest. Holding stretches the beams until they close the loop and the completed hold flashes the
// whole frame.
float perim(vec2 p, vec2 hs) {
    float ax = abs(p.x) / hs.x, ay = abs(p.y) / hs.y;
    if (ax > ay) return p.x > 0.0 ? 2.0 * hs.x + (p.y + hs.y) : 4.0 * hs.x + 2.0 * hs.y + (hs.y - p.y);
    return p.y < 0.0 ? p.x + hs.x : 2.0 * hs.x + 2.0 * hs.y + (hs.x - p.x);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    vec2 c = uSize * 0.5;
    vec2 hs = uSize * 0.5 - 1.5;
    vec2 p = q - c;
    float d = sdRound(p, hs, 5.0);
    float P = 4.0 * (hs.x + hs.y);
    float s = perim(p, hs);
    float ring = 1.0 - smoothstep(0.5, 1.4, abs(d));
    float glowO = exp(-abs(d) / 4.5);
    vec2 dg = fract(q / 8.0) - 0.5;
    col = add(col, cFg.rgb, (1.0 - smoothstep(0.08, 0.16, length(dg))) * 0.16 * step(d, -3.0) * lv);
    col = over(col, mix(cBg.rgb, cAcc.rgb, 0.05), 0.35 * lv * step(d, 0.0));
    col = add(col, cFg.rgb, ring * 0.12 * lv);
    float tail = P * (0.3 + 0.7 * uHold);
    float head = uClock * P * 0.35;
    float inten = 0.0; vec3 bc = vec3(0.0);
    for (int b = 0; b < 2; b++) {
        float back = mod(head + float(b) * P * 0.5 - s, P);
        float t = clamp(back / tail, 0.0, 1.0);
        float a = (1.0 - t) * step(back, tail);
        a = a * a;
        vec3 g = mix(vec3(1.0), mix(cAcc.rgb, cMag.rgb, smoothstep(0.2, 0.9, t)), smoothstep(0.0, 0.15, t));
        bc += g * a; inten += a;
    }
    bc /= max(inten, 1e-3);
    inten = min(inten, 1.0);
    float near = exp(-length(q - focus()) / (uSize.y * 0.8)) * uInside;
    float flash = doneFlash(0.8);
    col = add(col, bc, (ring * 1.6 + glowO * 0.8) * inten * lv);
    col = add(col, cAcc.rgb, (ring * 0.8 + glowO * 0.3) * near * lv);
    col = add(col, mix(cAcc.rgb, vec3(1.0), 0.4), (ring + glowO) * flash * lv);
    col = add(col, bc, exp(-max(-d, 0.0) / 9.0) * step(d, 0.0) * inten * 0.28 * lv);
    float dots = (1.0 - smoothstep(0.08, 0.2, length(dg))) * step(d, -3.0);
    col = add(col, bc, dots * inten * exp(-max(-d, 0.0) / 10.0) * 0.9 * lv);
    return col;
}
