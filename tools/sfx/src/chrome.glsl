// Chrome: a liquid-chrome surface. A slowly flowing height field mirrors a studio of bright softboxes
// over a dark horizon; the pointer presses a dimple into it, clicks send ripples and holding tints the
// reflection with the accent left to right.
vec3 env(vec3 r) {
    float t = r.y + 0.3;
    vec3 sky = mix(vec3(0.82, 0.86, 0.92), vec3(0.3, 0.33, 0.4), smoothstep(-0.9, -0.05, t));
    vec3 flo = mix(vec3(0.3, 0.31, 0.34), vec3(0.42, 0.43, 0.47), smoothstep(0.7, 0.05, t));
    sky = mix(sky, sky * mix(vec3(1.0), cBlu.rgb * 1.4, 0.2), smoothstep(-0.9, 0.0, t));
    flo = mix(flo, flo * mix(vec3(1.0), cOra.rgb * 1.3, 0.15), 0.6);
    vec3 c = mix(sky, flo, smoothstep(-0.025, 0.025, t));
    c += vec3(1.0) * exp(-t * t / 0.0012) * 0.55;
    float box = exp(-pow((r.x - 0.38) / 0.09, 4.0)) + exp(-pow((r.x + 0.5) / 0.06, 4.0)) * 0.7;
    c += vec3(1.0) * smoothstep(0.03, -0.05, t) * box * 0.85;
    return c;
}
float hgt(vec2 q) {
    vec2 uv = q / uSize.y;
    float h = (vnoise(uv * 0.9 + vec2(uClock * 0.07, -uClock * 0.04)) * 0.7 + vnoise(uv * 2.1 - vec2(uClock * 0.05, 0.0)) * 0.2);
    vec2 d = q - focus();
    h -= 0.45 * exp(-dot(d, d) / (uSize.y * uSize.y * 0.15)) * uInside;
    h += rings(q, 1.2, 90.0, 10.0) * 0.1;
    return h;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float h = hgt(q);
    vec2 g = vec2(hgt(q + vec2(1.0, 0.0)) - h, hgt(q + vec2(0.0, 1.0)) - h) * uSize.y;
    vec3 n = normalize(vec3(-g * 0.42 / (1.0 + length(g) * 0.35), 1.0));
    vec3 r = reflect(vec3(0.0, 0.0, -1.0), n);
    vec3 c = env(vec3(r.x, r.y - (q.y / uSize.y - 0.5) * 0.6, r.z));
    float hc = hcov(q);
    c = mix(c, c * mix(cAcc.rgb, vec3(1.0), 0.3) * 1.3, 0.12 + 0.7 * hc);
    c *= 0.78 + 0.22 * n.z;
    c = 1.0 - exp(-c * 1.25);   // soft shoulder: highlights roll off instead of clipping to white
    col = over(col, c, lv * 0.97);
    return col;
}
