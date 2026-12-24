// Glass: a frosted glass pane over drifting colour blobs, with a bevelled rim lit from the pointer, a soft
// diagonal glare that follows it and fine frost grain. Holding enlarges and brightens the blobs left to
// right, and clicks press a ripple into the glass.
float edgeD(vec2 q) { return min(min(q.x, uSize.x - q.x), min(q.y, uSize.y - q.y)); }
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    float hc = hcov(q);
    vec2 rq = q + vec2(snoise(q * 0.15), snoise(q * 0.15 + 9.0)) * 1.5 + rings(q, 1.0, 90.0, 12.0) * vec2(4.0, 2.0);
    vec3 c = vec3(0.035, 0.04, 0.06);
    for (int i = 0; i < 4; i++) {
        float fi = float(i);
        vec2 bc = vec2(W * (0.15 + 0.25 * fi) + sin(uClock * (0.3 + 0.1 * fi) + fi * 2.0) * W * 0.1, H * (0.5 + 0.45 * sin(uClock * (0.25 + 0.07 * fi) + fi)));
        float r = H * (0.55 + 0.35 * hc) * (0.8 + 0.4 * hash1(fi * 3.1));
        vec3 bcol = i == 0 ? cAcc.rgb : (i == 1 ? cMag.rgb : (i == 2 ? cCyn.rgb : cOra.rgb));
        c += bcol * exp(-dot(rq - bc, rq - bc) / (r * r)) * (0.6 + 0.4 * hc);
    }
    c += (vnoise(q * 0.8) - 0.5) * 0.04 + grainOf(q) * 0.03;
    c = mix(c, vec3(0.85, 0.9, 1.0), 0.05);
    float e = edgeD(q);
    vec2 n = -vec2(edgeD(q + vec2(1.0, 0.0)) - edgeD(q - vec2(1.0, 0.0)), edgeD(q + vec2(0.0, 1.0)) - edgeD(q - vec2(0.0, 1.0)));
    n = length(n) > 0.0 ? normalize(n) : vec2(0.0);
    float facing = dot(n, normalize(fc - q + 0.001));
    float bevel = 1.0 - smoothstep(0.0, 3.5, e);
    c += vec3(1.0) * bevel * (0.06 + 0.4 * max(facing, 0.0));
    c -= vec3(0.04) * bevel * max(-facing, 0.0);
    float diag = (q.x - fc.x) + (q.y - fc.y) * 1.4;
    c += vec3(1.0) * (exp(-diag * diag / (H * H * 0.5)) * 0.07 + exp(-pow(diag - H * 0.5, 2.0) / 6.0) * 0.06) * (0.4 + 0.6 * uInside);
    col = over(col, c, lv * 0.95);
    return col;
}
