// Radial Visualizer: a ring of spectrum bars pulses round the pointer to a steady beat, glowing through
// the theme palette around a throbbing bass circle. Clicks hit a drop, holding pumps the levels up left
// to right and the completed hold blows the ring outward.
float lvAt(float i, float t) {
    float beat = pow(1.0 - fract(t * 2.1), 3.0);
    float v = 0.2 + 0.3 * (0.5 + 0.5 * sin(t * 3.3 + i * 0.9)) * (0.5 + 0.5 * sin(t * 1.9 - i * 0.37));
    return v + 0.45 * beat * (0.4 + 0.6 * hash1(i + floor(t * 2.1) * 7.0));
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 c = uInside > 0.5 ? uCursor : vec2(W * (0.5 + 0.3 * sin(uClock * 0.3)), H * 0.5);
    col = over(col, deepBg() * 0.75, 0.88 * lv);
    vec2 d = q - c;
    float r = length(d), ang = atan(d.y, d.x);
    float beat = pow(1.0 - fract(uClock * 2.1), 3.0);
    float N = 40.0;
    float bi = floor((ang + 3.1416) / 6.2832 * N);
    float mi = min(bi, N - 1.0 - bi);
    float ba = (bi + 0.5) / N * 6.2832 - 3.1416;
    float hc = holdOf(uHold, q.x, W, 0.5, 0.05);
    float lvb = clamp(lvAt(mi, uClock) + 0.5 * clickFlash(0.6) + hc * 0.5, 0.0, 1.2);
    float R0 = H * (0.2 + 0.05 * beat) * (1.0 + 1.5 * doneFlash(1.0));
    float R1 = R0 + lvb * H * 0.55;
    float aw = abs(sin(ang - ba)) * r;
    float bar = step(R0, r) * step(r, R1) * (1.0 - smoothstep(0.35 * 6.2832 * r / N - 0.6, 0.35 * 6.2832 * r / N + 0.4, aw));
    vec3 bc = mix(pal5(mi / N * 1.4 + (r - R0) / (H * 0.6) * 0.3 + uClock * 0.03), cAcc.rgb, hc * 0.6);
    col = add(col, bc, bar * 1.0 * lv);
    col = add(col, bc, glowR(r - R1, 3.0) * step(R0, r) * (1.0 - smoothstep(0.0, 3.0, aw)) * 0.4 * lv);
    col = add(col, mix(cAcc.rgb, vec3(1.0), 0.3), (glowR(abs(r - R0 * 0.85), 1.2) * 0.9 + dotR(r, R0 * 0.7) * (0.15 + 0.4 * beat)) * lv);
    return col;
}
