// Bubbles: soap bubbles drift upward and wobble, their thin films swirling with iridescent theme colours
// and catching a highlight from the light. Bubbles near the pointer are pushed aside, clicks pop the
// ones nearby in a spray, holding blows more left to right and the completed hold pops them all.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.8, 0.88 * lv);
    vec2 L = lightPos();
    vec2 fc = focus();
    for (int i = 0; i < 12; i++) {
        float fi = float(i);
        float h = hash1(fi * 5.3 + uSeed), h2 = hash1(fi * 2.1 + 1.0);
        float R = H * (0.12 + 0.2 * h);
        float span = H + 2.0 * R;
        float T = (5.0 + 4.0 * h2) / (1.0 + 0.8 * uHold);
        float u = fract(uClock / T + h2);
        float y = H + R - u * span;
        float x = W * fract(h * 3.7 + fi * 0.137) + sin(uClock * 1.3 + fi) * R * 0.6;
        vec2 c = vec2(x, y);
        vec2 dp = c - fc;
        c += normalize(dp + 1e-3) * exp(-dot(dp, dp) / (H * H * 0.5)) * H * 0.35 * uInside;
        float hc = holdOf(uHold, x, W, 0.5, 0.05);
        if (fi >= 8.0 && hc < 0.5) continue;
        float pop = max(uK0.w > 0.5 ? step(length(c - uK0.xy), H * 0.9) * smoothstep(0.0, 0.05, uK0.z) * step(uK0.z, 0.6) : 0.0, uDone < 0.6 ? 1.0 : 0.0);
        vec2 p = q - c;
        float wob = 1.0 + 0.05 * sin(atan(p.y, p.x) * 3.0 + uClock * 4.0 + fi);
        float r = length(p) / (R * wob);
        if (pop > 0.5) {
            float age = uDone < 0.6 ? uDone / 0.6 : uK0.z / 0.6;
            float a = atan(p.y, p.x);
            float spray = step(0.7, hash1(floor(a * 8.0) + fi)) * (1.0 - smoothstep(0.0, 0.15, abs(r - 1.0 - age * 1.2)));
            col = add(col, pal5(h), spray * (1.0 - age) * lv);
            continue;
        }
        if (r > 1.1) continue;
        float rim = pow(clamp(r, 0.0, 1.0), 6.0) * (1.0 - smoothstep(0.97, 1.02, r));
        vec3 film = pal5(r * 0.6 + vnoise(p / R * 2.0 + uClock * 0.5) * 0.8 + h);
        col = add(col, film, (rim * 0.9 + 0.06 * (1.0 - smoothstep(0.97, 1.0, r))) * lv);
        vec2 hl = c + normalize(L - c + 1e-3) * R * 0.5;
        col = add(col, vec3(1.0), glowR(length(q - hl), R * 0.12) * 0.6 * step(r, 1.0) * lv);
    }
    return col;
}
