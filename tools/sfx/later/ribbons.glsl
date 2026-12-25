// Ribbons: three translucent ribbons of theme colour flow across the control, twisting in 3D so their
// faces turn light and dark as they roll, with a glint along the edge as they turn. They lean toward the
// pointer, holding widens and brightens them left to right, and the completed hold flicks a wave along them.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y, W = uSize.x;
    vec2 fc = focus();
    float lean = (fc.y - H * 0.5) * 0.5 * exp(-pow((q.x - fc.x) / (W * 0.35), 2.0)) * uInside;
    float wave = uDone < 1.2 ? exp(-pow((q.x - uDone * W * 1.4) / 24.0, 2.0)) * H * 0.25 * (1.0 - uDone / 1.2) : 0.0;
    float hc = hcov(q);
    float t = uClock + uHold * uHold * 1.5;
    for (int i = 0; i < 3; i++) {
        float fi = float(i);
        float k = 0.018 + 0.006 * fi;
        float ph = q.x * k + t * (0.6 + 0.2 * fi) + fi * 2.1;
        float y = H * (0.5 + 0.26 * sin(ph)) + lean + wave;
        float slope = H * 0.26 * k * cos(ph);
        float tw = q.x * 0.022 - t * (0.9 + 0.3 * fi) + fi * 1.3;
        float ct = cos(tw);
        float w = H * (0.16 + 0.1 * hc) * (0.08 + 0.92 * abs(ct));
        float v = (q.y - y) / sqrt(1.0 + slope * slope) / max(w, 0.01);
        if (abs(v) > 1.0) continue;
        vec3 front = pal5(fi * 0.27 + 0.05), back = mix(front, cBg.rgb, 0.55);
        vec3 c = ct > 0.0 ? front : back;
        c *= 0.62 + 0.38 * (1.0 - v * v) + 0.25 * hc;
        c += vec3(1.0) * pow(1.0 - abs(ct), 6.0) * 0.6;
        c += vec3(1.0) * exp(-pow((v + 0.45 * sign(ct)) / 0.18, 2.0)) * 0.22 * abs(ct);
        float a = (1.0 - smoothstep(0.85, 1.0, abs(v))) * (0.78 + 0.15 * hc);
        col = over(col, c, a * lv);
    }
    return col;
}
