// Obsidian: black volcanic glass broken into conchoidal facets. Each facet throws a sharp glint from the
// pointer and the facets carry a faint purple sheen; holding fills the fractures with molten accent light
// left to right and clicks crack a ring of fresh glints.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float cs = 18.0;
    vec2 g = q / cs, gi = floor(g);
    float d1 = 9.0, d2 = 9.0; vec2 id = vec2(0.0), fp = vec2(0.0);
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
        vec2 c = gi + vec2(float(i), float(j));
        vec2 pt = c + vec2(hash2(c + uSeed), hash2(c * 1.31 + 7.0 + uSeed));
        float d = length(g - pt);
        if (d < d1) { d2 = d1; d1 = d; id = c; fp = pt; } else if (d < d2) d2 = d;
    }
    float edge = (d2 - d1) * cs;
    vec2 tilt = vec2(hash2(id * 3.1) - 0.5, hash2(id * 5.7) - 0.5) * 1.8;
    vec2 rad = g - fp;
    tilt += normalize(rad + 1e-4) * sin(length(rad) * cs * 0.7) * 0.08;
    vec3 n = normalize(vec3(tilt, 1.0));
    vec3 L = lightAt(q);
    float sp = specOf(n, L, 220.0);
    float fres = 1.0 - n.z;
    vec3 c = vec3(0.012, 0.01, 0.018) + mix(cMag.rgb, cBlu.rgb, 0.4) * fres * 0.6 + mix(cAcc.rgb, cBlu.rgb, 0.5) * 0.025;
    c += vec3(1.0) * sp * 1.1 + vec3(0.8, 0.85, 1.0) * specOf(n, L, 12.0) * 0.14 + vec3(1.0) * specOf(n, L, 60.0) * 0.25;
    float crack = 1.0 - smoothstep(0.0, 1.3, edge);
    float hc = hcov(q);
    c = mix(c, vec3(0.0), crack * 0.7);
    c += mix(cOra.rgb, cAcc.rgb, 0.4) * (crack + exp(-edge / 3.0) * 0.4) * hc * 1.2;
    c += vec3(1.0) * rings(q, 0.8, 130.0, 6.0) * sp * 2.0;
    col = over(col, c, lv * 0.97);
    return col;
}
