// Equalizer: segmented LED bars bounce to a steady beat with floating peak caps, glowing from the accent
// at the floor to the theme's warm colours at the top. Bars under the pointer jump, clicks hit a drop,
// holding pins the bars to the top left to right and the completed hold flashes the whole rack.
float barLv(float i, float t, float bx, float px, float ins) {
    float beat = pow(1.0 - fract(t * 2.1), 3.0);
    float v = 0.22 + 0.32 * (0.5 + 0.5 * sin(t * 3.1 + i * 0.7)) * (0.5 + 0.5 * sin(t * 1.7 - i * 0.31));
    v += 0.38 * beat * (0.4 + 0.6 * hash1(i + floor(t * 2.1) * 13.0));
    v += 0.4 * exp(-pow((bx - px) / (uSize.y * 1.1), 2.0)) * ins;
    return v;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg(), 0.75 * lv);
    float bw = max(4.0, floor(H * 0.16));
    float i = floor(q.x / bw);
    float bx = (i + 0.5) * bw;
    float hc = holdOf(uHold, bx, W, 0.5, 0.04);
    float v = barLv(i, uClock, bx, fc.x, uInside) + 0.6 * clickFlash(0.6) + doneFlash(0.8);
    v = clamp(max(v, hc), 0.0, 1.0);
    float cap = max(v, max(barLv(i, uClock - 0.15, bx, fc.x, uInside) * 0.93, barLv(i, uClock - 0.3, bx, fc.x, uInside) * 0.86));
    cap = clamp(max(cap, hc), 0.0, 1.0);
    float top = H - 1.0 - v * (H - 3.0);
    float inX = step(1.0, q.x - i * bw) * step(q.x - i * bw, bw - 1.0);
    float seg = step(0.35, fract(q.y / 3.0));
    float fy = (H - q.y) / H;
    vec3 c = mix(pal5(0.0 + fy * 0.75 + i * 0.01), cAcc.rgb, hc * 0.6);
    col = over(col, c * (0.85 + 0.5 * fy), inX * seg * step(top, q.y) * lv);
    col = add(col, c, inX * glowR(top - q.y, 3.0) * step(q.y, top) * 0.35 * lv);
    float cy = H - 2.0 - cap * (H - 4.0);
    col = over(col, mix(c, vec3(1.0), 0.6), inX * (1.0 - smoothstep(0.4, 1.0, abs(q.y - cy))) * lv);
    return col;
}
