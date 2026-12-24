// Mesh Gradient: five theme colours drift as soft control points of a mesh gradient, warped organically
// and finished with fine film grain. One point follows the pointer, holding saturates the colours left to
// right and the completed hold swirls the points around.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float asp = uSize.x / uSize.y;
    vec2 uv = q / uSize.y;
    vec2 w = uv + 0.22 * vec2(snoise(uv * 1.4 + uClock * 0.12), snoise(uv * 1.4 + 5.0 - uClock * 0.1));
    float sw = doneFlash(1.6) * 2.5;
    vec3 acc = vec3(0.0); float ws = 0.0;
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        vec2 pt = vec2((0.5 + 0.48 * sin(uClock * (0.21 + 0.06 * fi) + fi * 1.7 + sw)) * asp, 0.5 + 0.5 * cos(uClock * (0.17 + 0.05 * fi) + fi * 2.3 + sw));
        if (i == 0) pt = mix(pt, focus() / uSize.y, 0.8 * uInside);
        float d = length(w - pt);
        float wt = exp(-d * d * 2.2) + 1e-4;
        vec3 c = i == 0 ? cAcc.rgb : (i == 1 ? cMag.rgb : (i == 2 ? cCyn.rgb : (i == 3 ? cYel.rgb : cBlu.rgb)));
        acc += c * wt; ws += wt;
    }
    vec3 c = acc / ws;
    float hc = hcov(q);
    c = mix(vec3(luma(c)), c, 1.1 + 0.5 * hc);
    c *= 0.72 + 0.25 * hc;
    c += grainOf(q) * 0.06;
    col = over(col, max(c, 0.0), lv * 0.96);
    return col;
}
