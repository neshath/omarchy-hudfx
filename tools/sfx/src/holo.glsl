// Holographic Foil: iridescent foil whose rainbow shifts with the angle to the pointer, with a fine
// diffraction grating, a crinkle in the foil and scattered glints. Holding pulls the colours toward the
// theme palette left to right and clicks scatter sparkles.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    vec2 fc = focus();
    float cr = fbm(q * 0.035 + uSeed * 0.01);
    vec2 d = (q - fc) / uSize.y;
    float t = d.x * 0.35 + d.y * 0.55 + cr * 1.1 + sin(q.x * 1.9 + q.y * 0.6) * 0.025 + uClock * 0.03;
    vec3 c = iri(t);
    float hc = hcov(q);
    c = mix(c, pal5(t), hc * 0.85);
    c = mix(vec3(0.78, 0.8, 0.84), c, 0.62);
    float bump = cr - fbm(q * 0.035 + uSeed * 0.01 + vec2(0.03));
    c *= 0.86 + bump * 3.0;
    float hh = hash2(floor(q * 0.7) + uSeed);
    float tw = step(0.992, hh) * (0.5 + 0.5 * sin(uClock * 6.0 + hh * 50.0 + fc.x * 0.05));
    c += vec3(1.0) * tw;
    c += vec3(1.0) * bursts(q, 0.8, 70.0, 0.0, 1.2) * 0.8;
    c *= 0.9;
    col = over(col, c, lv * 0.96);
    return col;
}
