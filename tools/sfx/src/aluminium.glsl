// Brushed Aluminium: brushed metal whose fine streaks catch an anisotropic highlight that slides with the
// pointer, with a machined spot-face swirl under it. Holding anodises the panel in the accent colour left
// to right and clicks leave a bright ring.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    vec2 fc = focus();
    float row = floor(q.y);
    float streak = vnoise(vec2(q.x * 0.012 + hash1(row * 1.37) * 40.0, row * 0.9));
    float fine = hash2(vec2(floor(q.x * 0.3), row)) - 0.5;
    float base = 0.5 + 0.14 * (streak - 0.5) + 0.05 * fine;
    float dx = q.x - fc.x;
    float hl = (exp(-dx * dx / (H * H * 1.6)) * 0.22 + exp(-dx * dx / (H * H * 0.08)) * 0.2) * (0.6 + 0.8 * streak);
    vec2 d = q - fc;
    float r = length(d);
    float R = H * 0.48;
    float spot = (1.0 - smoothstep(R - 1.0, R, r)) * uInside;
    float lobes = pow(abs(cos(atan(d.y, d.x) - uClock * 0.4)), 10.0);
    float rings_ = 0.5 + 0.5 * sin(r * 2.2 + hash1(floor(r * 0.7)) * 6.0);
    float sv = 0.48 + 0.1 * rings_ + 0.3 * lobes;
    float v = mix(base + hl, sv, spot * 0.9);
    v += (1.0 - smoothstep(0.0, 1.2, abs(r - R))) * spot * 0.2;
    float hc = hcov(q);
    vec3 c = mix(vec3(v) * vec3(0.97, 0.98, 1.0), v * mix(cAcc.rgb, vec3(1.0), 0.15) * 1.25, hc * 0.9);
    c += vec3(1.0) * rings(q, 0.9, 120.0, 4.0) * 0.4;
    col = over(col, c, lv * 0.97);
    return col;
}
