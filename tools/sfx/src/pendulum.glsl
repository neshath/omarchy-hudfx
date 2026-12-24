// Pendulum Wave: a row of glowing bobs, each swinging a little faster than its neighbour, so the row
// weaves through snakes and braids and back into a line. The pointer swings nearby bobs wider, clicks
// kick them, holding damps them into a straight accent line left to right and the completed hold lets
// them all fly.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg(), 0.72 * lv);
    col = add(col, cAcc.rgb, exp(-abs(q.y - H * 0.5) / 1.2) * 0.07 * lv);
    float pitch = max(7.0, H * 0.2);
    float n = floor(W / pitch);
    float x0 = (W - n * pitch) * 0.5;
    float i0 = floor((q.x - x0) / pitch);
    float rb = max(1.8, pitch * 0.3);
    for (int k = -1; k <= 1; k++) {
        float i = i0 + float(k);
        if (i < 0.0 || i >= n) continue;
        float cx = x0 + (i + 0.5) * pitch;
        float om = 6.2832 * (9.0 + mod(i, 24.0)) / 18.0;
        float near = exp(-pow((cx - fc.x) / (H * 1.3), 2.0)) * uInside;
        float hc = holdOf(uHold, cx, W, 0.5, 0.05);
        float amp = clamp(0.5 + 0.4 * near + 0.7 * kick(vec2(cx, H * 0.5), H * 1.6, 1.4) + 0.6 * doneFlash(1.5), 0.0, 1.0);
        float A = (H * 0.5 - rb - 1.5) * amp * (1.0 - 0.92 * hc);
        vec3 bc = mix(pal5(i / max(n, 1.0) + uClock * 0.03), cAcc.rgb, hc);
        for (int s = 4; s >= 1; s--) {
            float y = H * 0.5 + A * sin(om * (uClock - float(s) * 0.035));
            col = add(col, bc, dotR(length(q - vec2(cx, y)), rb * (1.0 - float(s) * 0.15)) * 0.16 * lv);
        }
        float y = H * 0.5 + A * sin(om * uClock);
        float d = length(q - vec2(cx, y));
        col = add(col, bc, glowR(d - rb, rb * 0.9) * 0.55 * lv);
        col = over(col, mix(bc, vec3(1.0), 0.25), dotR(d, rb) * lv);
        col = add(col, vec3(1.0), dotR(length(q - vec2(cx - rb * 0.35, y - rb * 0.35)), rb * 0.35) * 0.5 * lv);
    }
    return col;
}
