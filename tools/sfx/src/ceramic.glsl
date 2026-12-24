// Ceramic: a glossy celadon glaze with fine crackle. The glaze pools darker in the crazing, a sharp window
// highlight slides across the gloss with the pointer and holding floods a second glaze in left to right.
float crack(vec2 q, float cs, float sd) {
    vec2 g = q / cs, gi = floor(g);
    float d1 = 9.0, d2 = 9.0;
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
        vec2 c = gi + vec2(float(i), float(j));
        vec2 pt = c + vec2(hash2(c + sd), hash2(c * 1.31 + 7.0 + sd));
        float d = length(g - pt);
        if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) d2 = d;
    }
    return (d2 - d1) * cs;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    float e1 = crack(q, 26.0, uSeed), e2 = crack(q + 3.0, 9.0, uSeed + 5.0);
    float cr = max(1.0 - smoothstep(0.0, 1.1, e1), (1.0 - smoothstep(0.0, 0.7, e2)) * 0.55);
    float th = vnoise(q * 0.04) * 0.6 + vnoise(q * 0.13) * 0.4;
    vec3 glazeA = mix(vec3(0.56, 0.68, 0.6), cGrn.rgb, 0.25);
    vec3 glazeB = mix(vec3(0.3, 0.38, 0.6), cAcc.rgb, 0.45);
    float hc = hcov(q);
    vec3 c = mix(glazeA, glazeB, hc) * (0.82 + 0.25 * th);
    c *= 1.0 - cr * 0.45;
    vec2 fc = focus();
    vec2 w = q - (fc + vec2(-H * 0.3, -H * 0.15)) + vec2(th - 0.5, vnoise(q * 0.09) - 0.5) * H * 0.12;
    float win = fill(sdRound(w, vec2(H * 0.22, H * 0.14), H * 0.05)) * 0.0 + exp(-pow(max(sdRound(w, vec2(H * 0.2, H * 0.11), H * 0.08), 0.0) / 3.5, 2.0));
    float mull = 1.0 - (1.0 - smoothstep(0.4, 1.0, abs(w.x))) * step(abs(w.y), H * 0.12);
    c += vec3(1.0) * win * mull * 0.3 * (0.4 + 0.6 * uInside);
    vec2 dd = q - fc;
    c += vec3(1.0) * exp(-dot(dd, dd) / (H * H * 2.0)) * 0.12;
    col = over(col, c, lv * 0.97);
    return col;
}
