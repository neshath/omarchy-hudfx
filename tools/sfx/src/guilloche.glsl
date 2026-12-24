// Guilloche: banknote engraving, two families of fine interweaving wave lines whose crossings make the
// classic rosette moire, in a gold-to-accent ink. The pointer swells the pattern beneath it, holding
// inks the lines in left to right and the completed hold runs a shimmer across.
float fam(vec2 q, float k, float dlt, float A, float sp, float ph) {
    float i = q.y / sp;
    for (int n = 0; n < 3; n++) i = (q.y - A * sin(q.x * k + i * dlt + ph)) / sp;
    float slope = A * k * cos(q.x * k + i * dlt + ph);
    return abs(i - floor(i + 0.5)) * sp / sqrt(1.0 + slope * slope);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    vec2 fc = focus();
    float sw = 1.0 + 0.6 * exp(-dot(q - fc, q - fc) / (H * H * 0.6)) * uInside;
    float A = H * 0.22 * sw;
    float e1 = fam(q, 0.045, 0.15, A, 3.2, uClock * 0.35);
    float e2 = fam(q + vec2(0.0, 1.6), 0.07, -0.13, A * 0.8, 3.2, -uClock * 0.3 + 1.0);
    float l1 = 1.0 - smoothstep(0.25, 0.85, e1);
    float l2 = 1.0 - smoothstep(0.25, 0.85, e2);
    float hc = hcov(q);
    vec3 gold = mix(vec3(0.85, 0.7, 0.38), cYel.rgb, 0.3);
    vec3 ink1 = mix(gold * 0.55, mix(gold, vec3(1.0), 0.2), hc);
    vec3 ink2 = mix(cAcc.rgb * 0.5, mix(cAcc.rgb, vec3(1.0), 0.2), hc);
    float shim = uDone < 1.0 ? exp(-pow((q.x - q.y * 0.5 - uDone * uSize.x * 1.4) / 14.0, 2.0)) * (1.0 - uDone) : 0.0;
    col = add(col, ink1, l1 * (0.45 + 0.45 * hc + shim) * lv);
    col = add(col, ink2, l2 * (0.4 + 0.45 * hc + shim) * lv);
    return col;
}
