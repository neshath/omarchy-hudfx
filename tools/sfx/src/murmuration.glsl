// Murmuration: a flock of tiny birds against a dusk sky, sweeping in a cloud whose density folds and turns
// like starlings. The flock wheels toward the pointer, holding draws more birds in left to right and
// clicks scatter them.
float flock(vec2 q) {
    float H = uSize.y, W = uSize.x;
    vec2 c = vec2(W * (0.5 + 0.32 * sin(uClock * 0.23)), H * (0.5 + 0.2 * sin(uClock * 0.41)));
    c = mix(c, focus(), 0.55 * uInside);
    vec2 d = q - c;
    float ang = uClock * 0.3 + sin(uClock * 0.17) * 1.5;
    d = rot(ang) * d;
    d.x /= 2.2;
    vec2 w = d / H + 0.5 * vec2(snoise(q * 0.01 + uClock * 0.15), snoise(q * 0.012 - uClock * 0.12 + 4.0));
    float body = exp(-dot(w, w) * 2.6);
    float fold = 0.5 + 0.5 * sin(w.x * 5.0 + w.y * 3.0 + uClock * 1.1);
    return body * (0.55 + 0.45 * fold);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    float t = q.y / H;
    vec3 sky = mix(mix(cBlu.rgb * 0.35, cMag.rgb * 0.55, smoothstep(0.0, 0.6, t)), mix(cOra.rgb, vec3(1.0, 0.75, 0.5), 0.3) * 0.75, smoothstep(0.55, 1.0, t));
    col = over(col, sky, lv * 0.9);
    float hc = hcov(q);
    vec2 cell = floor(q / 3.0);
    vec2 jit = vec2(hash2(cell + uSeed), hash2(cell * 1.3 + 9.0)) * 2.0 + 0.5;
    vec2 bp = cell * 3.0 + jit + vec2(sin(uClock * 3.0 + jit.x * 9.0), cos(uClock * 2.6 + jit.y * 7.0)) * 0.6;
    float sc = 0.0;
    for (int k = 0; k < 3; k++) {
        vec4 kk = k == 0 ? uK0 : (k == 1 ? uK1 : uK2);
        if (kk.w > 0.5 && kk.z < 1.5) sc += exp(-pow((length(bp - kk.xy) - kk.z * 90.0) / 20.0, 2.0) * 0.5) * 0.0 + (1.0 - smoothstep(0.0, kk.z * 90.0 + 4.0, length(bp - kk.xy))) * (1.0 - kk.z / 1.5);
    }
    float dens = clamp(flock(bp) * (1.0 + 0.9 * hc) - sc, 0.0, 1.0);
    float show = step(hash2(cell * 2.1 + 5.0), smoothstep(0.12, 0.85, dens) * 0.95);
    vec2 fl = normalize(vec2(1.0, 0.35 * sin(bp.x * 0.05 + uClock)));
    vec2 lp = q - bp;
    float along = dot(lp, fl), across = dot(lp, vec2(-fl.y, fl.x));
    float bird = (1.0 - smoothstep(0.35, 0.8, abs(across))) * (1.0 - smoothstep(0.6, 1.2, abs(along)));
    col = over(col, vec3(0.02, 0.02, 0.03), bird * show * lv);
    return col;
}
