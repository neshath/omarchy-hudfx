// Strings: glowing taut strings stretched across the control. Sweeping the pointer across plucks them
// where it crosses (harder the faster you move), clicks strum every string, holding tightens them into
// accent light left to right and the completed hold rings them all.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg(), 0.72 * lv);
    float ns = H < 30.0 ? 3.0 : 5.0;
    for (int j = 0; j < 5; j++) {
        float fj = float(j);
        if (fj >= ns) break;
        float yj = H * (0.5 + (fj - (ns - 1.0) * 0.5) / ns);
        float px = clamp(uInside > 0.5 ? fc.x : (uK0.w > 0.5 ? uK0.x : W * 0.5), W * 0.05, W * 0.95);
        float e = uInside * exp(-pow((fc.y - yj) / (H * 0.18), 2.0)) * clamp(uSpeed / 700.0, 0.0, 1.0);
        e += clickFlash(1.4) * 0.9 + doneFlash(1.6) + 0.12 * uP;
        float tri = q.x < px ? q.x / px : (W - q.x) / (W - px);
        float om = 19.0 + 6.0 * fj;
        float A = H * 0.11 * min(e, 1.3);
        float disp = A * tri * sin(om * uClock) + A * 0.3 * sin(6.2832 * q.x / W * 2.0) * sin(2.0 * om * uClock + 1.0);
        disp += sin(q.x * 0.06 - uClock * 3.0 + fj) * 0.5 * uP;
        float d = abs(q.y - yj - disp);
        float hc = hcov(q);
        vec3 c = mix(pal5(fj / ns + 0.1), cAcc.rgb, hc);
        float br = 0.45 + 1.0 * min(e, 1.0) + 0.6 * hc;
        col = add(col, c, glowR(d, 1.5 + 3.0 * min(e, 1.0)) * 0.35 * br * lv);
        col = add(col, mix(c, vec3(1.0), 0.4), (1.0 - smoothstep(0.3, 1.1, d)) * br * lv);
        col = add(col, c, exp(-max(abs(q.y - yj) - abs(A * tri), 0.0) / 1.5) * 0.1 * min(e, 1.0) * lv);
    }
    return col;
}
