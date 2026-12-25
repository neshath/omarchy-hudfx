// Pulsar: stacked glowing ridgelines like a pulsar plot, the near ones hiding the far, rolling and
// spiking in theme colours from back to front. The pointer raises a peak beneath it, clicks fire a
// pulse through every line, holding swells the signal and turns it accent left to right and the
// completed hold spikes the whole plot.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg(), 0.85 * lv);
    float n = clamp(floor(H / 5.0), 4.0, 10.0);
    float cx = mix(W * (0.5 + 0.2 * sin(uClock * 0.3)), fc.x, 0.7 * uInside);
    float hc = hcov(q);
    for (int j = 0; j < 10; j++) {
        float fj = float(j);
        if (fj >= n) break;
        float yj = H * (0.3 + 0.66 * fj / max(n - 1.0, 1.0));
        float env = exp(-pow((q.x - cx) / (W * 0.2 + H), 2.0));
        float nz = vnoise(vec2(q.x * 0.07 + fj * 7.3, uClock * 1.2 + fj * 0.37));
        nz = nz * 0.7 + 0.3 * vnoise(vec2(q.x * 0.21 - uClock * 0.8, fj * 3.1));
        float amp = H * (0.18 + 0.2 * uHold + 0.25 * doneFlash(1.0) + 0.2 * clickFlash(0.8));
        amp += H * 0.25 * exp(-pow((q.x - fc.x) / (H * 0.6), 2.0)) * uInside;
        float y = yj - pow(nz, 2.2) * amp * env * 2.0;
        vec3 c = mix(pal5(fj / n + 0.05), cAcc.rgb, hc);
        col = over(col, deepBg(), step(y + 0.8, q.y) * lv);
        float d = abs(q.y - y);
        col = add(col, c, (glowR(d, 1.8) * 0.35 + (1.0 - smoothstep(0.3, 1.0, d))) * (0.55 + 0.6 * fj / n) * lv);
    }
    return col;
}
