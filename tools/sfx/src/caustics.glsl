// Caustics: sunlight focuses through rippling water into a dancing net of bright caustic lines over a
// deep pool floor in theme colours. The net gathers into a hot spot under the pointer, clicks splash
// rings through it, holding brightens it into accent left to right and the completed hold flashes.
float cweb(vec2 p, float t) {
    vec2 ip = floor(p), fp = fract(p);
    float d1 = 9.0, d2 = 9.0;
    for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
        vec2 g = vec2(float(x), float(y));
        vec2 o = vec2(hash2(ip + g), hash2(ip + g + 31.0));
        o = 0.5 + 0.42 * sin(t + 6.2832 * o);
        float d = length(g + o - fp);
        if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) d2 = d;
    }
    return d2 - d1;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    vec2 d = q - fc;
    float near = exp(-dot(d, d) / (H * H * 1.0)) * uInside;
    vec2 p = q / (H * 0.55);
    p += vec2(fbm(p * 0.5 + uClock * 0.15), fbm(p * 0.5 - uClock * 0.12 + 7.0)) * 0.9;
    p -= d / (H * 0.55) * 0.18 * near;
    if (uK0.w > 0.5 && uK0.z < 1.2) { float r = length(q - uK0.xy); p += normalize(q - uK0.xy + 1e-3) * 0.4 * sin(r * 0.25 - uK0.z * 12.0) * exp(-pow((r - uK0.z * H * 2.0) / H, 2.0)) * (1.0 - uK0.z / 1.2); }
    float e1 = cweb(p, uClock * 0.9), e2 = cweb(p * 1.7 + 3.1, uClock * 1.2);
    float net = exp(-e1 * 9.0) + 0.55 * exp(-e2 * 11.0);
    float hc = holdOf(uHold, q.x, W, 0.5, 0.05);
    vec3 floorc = mix(cBg.rgb, pal5(0.55 + q.y / H * 0.2), 0.22);
    col = over(col, floorc * 0.75, 0.9 * lv);
    vec3 lc = mix(pal5(0.05 + q.x / W * 0.5 + uClock * 0.02), cAcc.rgb, hc);
    col = add(col, lc, net * 0.42 * (1.0 + 1.2 * near + 0.6 * hc + doneFlash(1.0)) * lv);
    col = add(col, mix(lc, vec3(1.0), 0.6), pow(net, 4.0) * 0.35 * lv);
    return col;
}
