// Ocean Waves: layered waves roll across the control in theme colours, their crests curling and spraying
// foam, under a moonlit glint on the water. The pointer stirs a swell, clicks throw a splash, holding
// raises the sea left to right and the completed hold sends a big wave through.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    vec2 L = lightPos();
    col = over(col, deepBg() * 0.75, 0.9 * lv);
    col = add(col, mix(pal5(0.6), vec3(1.0), 0.5), glowR(length(q - vec2(L.x, H * 0.12)), H * 0.15) * 0.4 * lv);
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        float depth = fi / 4.0;
        float base = H * (0.3 + 0.15 * fi);
        float amp = H * (0.05 + 0.04 * depth) * (1.0 + 1.2 * uHold);
        float sp = 1.5 + depth * 1.5;
        float x = q.x;
        float h = sin(x * (0.06 - 0.008 * fi) - uClock * sp + fi * 1.7) * amp + sin(x * 0.13 + uClock * sp * 0.7 + fi) * amp * 0.4;
        float cres = pow(0.5 + 0.5 * sin(x * (0.06 - 0.008 * fi) - uClock * sp + fi * 1.7 + 0.9), 6.0) * amp * 0.8;
        h -= cres;
        h -= exp(-pow((x - fc.x) / (H * 0.8), 2.0)) * H * 0.18 * uInside * (1.0 - depth * 0.5);
        if (uDone < 2.0) h -= exp(-pow((x - uDone / 2.0 * W * 1.3) / (H * 0.6), 2.0)) * H * 0.35;
        float y = base + h;
        if (q.y < y - 2.0) continue;
        vec3 wc = mix(pal5(0.55 + depth * 0.3), cBg.rgb, 0.35 - depth * 0.3) * (0.35 + 0.5 * depth);
        float glint = pow(max(0.0, 1.0 - abs(q.x - L.x) / (W * 0.3)), 3.0) * step(0.6, vnoise(q * vec2(0.25, 1.2) + uClock * 2.0)) * 0.5;
        col = over(col, wc + vec3(glint), smoothstep(y - 0.8, y + 0.6, q.y) * lv);
        float foam = (1.0 - smoothstep(0.0, 1.8 + cres * 0.2, abs(q.y - y))) * (0.4 + 0.6 * smoothstep(0.3, 1.0, cres / max(amp, 0.01) + vnoise(q * 0.4 - uClock)));
        col = add(col, mix(wc, vec3(1.0), 0.75), foam * lv);
    }
    if (uK0.w > 0.5 && uK0.z < 1.0) {
        for (int k = 0; k < 10; k++) {
            float fk = float(k);
            float a = -1.5708 + (hash1(fk) - 0.5) * 1.6;
            vec2 p = uK0.xy + vec2(cos(a), sin(a)) * H * 1.2 * uK0.z * (0.6 + 0.4 * hash1(fk + 3.0)) + vec2(0.0, uK0.z * uK0.z * H * 1.5);
            col = add(col, vec3(1.0), dotR(length(q - p), 1.2) * (1.0 - uK0.z) * lv);
        }
    }
    return col;
}
