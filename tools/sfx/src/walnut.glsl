// Walnut: oiled walnut veneer, warm figured grain with darker growth rings and open pores, and a soft
// satin sheen that follows the pointer. Holding rubs fresh oil in left to right, deepening the colour and
// raising the shine.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    float warp = fbm(vec2(q.x * 0.004, q.y * 0.025) + uSeed * 0.01) * H * 1.3 + sin(q.x * 0.012) * 5.0;
    float v = (q.y + warp) * 0.32;
    float fr = fract(v);
    float ring = smoothstep(0.0, 0.65, fr) * (1.0 - smoothstep(0.82, 1.0, fr));
    float fig = fbm(q * vec2(0.02, 0.08));
    vec3 light = vec3(0.44, 0.28, 0.16), dark = vec3(0.16, 0.09, 0.05);
    vec3 c = mix(dark, light, 0.25 + 0.5 * ring + 0.25 * fig);
    float pore = step(0.94, hash2(floor(q * vec2(0.18, 1.0)) + floor(v) * 3.0)) * (0.6 + 0.4 * ring);
    c *= 1.0 - 0.45 * pore;
    float hc = hcov(q);
    c = mix(c, c * vec3(1.0, 0.86, 0.75) * 0.82, hc);
    c = mix(vec3(luma(c)), c, 1.0 + 0.4 * hc);
    vec2 d = q - focus();
    float sheen = exp(-dot(d, d) / (H * H * 1.4)) * (0.1 + 0.18 * hc) * (0.6 + 0.6 * ring);
    sheen += exp(-pow((d.x + d.y * 0.4) / (H * 0.25), 2.0)) * 0.06 * (0.5 + hc);
    c += vec3(1.0, 0.9, 0.8) * sheen;
    col = over(col, c, lv * 0.97);
    return col;
}
