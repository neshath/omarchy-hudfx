// Circuit: printed-circuit traces etch in from the entry point and pulses of current run along them;
// hold powers every trace left to right; a click sends a surge out through the copper.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float S = 10.0;
    vec2 cid = floor(q / S), f = q - cid * S;
    float hH = hash2(cid + uSeed), hV = hash2(cid + uSeed + 31.0);
    float trace = 0.0, along = 0.0;
    if (hH > 0.45) { float d = abs(f.y - S * 0.5); float t = 1.0 - smoothstep(0.5, 1.2, d); if (t > trace) { trace = t; along = q.x + cid.y * 37.0; } }
    if (hV > 0.6) { float d = abs(f.x - S * 0.5); float t = 1.0 - smoothstep(0.5, 1.2, d) ; if (t > trace) { trace = t; along = q.y + cid.x * 23.0; } }
    float pad = 0.0;
    if (hash2(cid * 1.9 + uSeed) > 0.8) pad = 1.0 - smoothstep(1.4, 2.2, length(f - S * 0.5));
    float ring = (1.0 - smoothstep(1.0, 1.8, length(f - S * 0.5))) * pad;
    float lv = lvl(q);
    float hc = hcov(q);
    vec3 copper = mix(cYel.rgb, cOra.rgb, 0.4);
    vec3 live = mix(cGrn.rgb, cCyn.rgb, 0.4);
    float pulse = pow(0.5 + 0.5 * sin(along * 0.12 - uClock * 9.0), 12.0);
    float surge = rings(q, 0.9, 160.0, 6.0);
    vec3 tc = mix(copper * 0.7, live, max(hc, surge));
    col = over(col, cBg.rgb * 0.6 + live * 0.08, hc * 0.7);
    col = over(col, tc, max(trace, pad) * lv * 0.85);
    col = add(col, live, trace * (pulse * lv + surge) * 0.9);
    col = add(col, vec3(1.0), ring * hc * 0.5);
    return col;
}
