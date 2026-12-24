// Silk: shot silk woven from two theme colours. Soft folds ripple slowly across the cloth and the sheen
// shifts from one colour to the other with each fold's angle to the pointer; holding smooths the folds
// out left to right into a polished panel.
float fold(vec2 q) {
    float hc = hcov(q);
    float k = 1.0 - 0.75 * hc;
    return (sin(q.x * 0.045 + sin(q.y * 0.06 + uClock * 0.35) * 1.6 + uClock * 0.3) * 0.7 + fbm(q * 0.014 + uClock * 0.05) * 1.1) * k;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float h = fold(q);
    vec2 g = vec2(fold(q + vec2(1.0, 0.0)) - h, fold(q + vec2(0.0, 1.0)) - h) * uSize.y * 0.7;
    vec3 n = normalize(vec3(-g, 1.0));
    vec3 L = lightAt(q);
    float ang = dot(n.xy, normalize(L.xy + 1e-4));
    vec3 ca = mix(cAcc.rgb, cBlu.rgb, 0.2), cb = mix(cMag.rgb, cRed.rgb, 0.2);
    vec3 base = mix(ca, cb, smoothstep(-0.25, 0.25, ang));
    float diff = 0.3 + 0.7 * max(dot(n, L), 0.0);
    float th = sin(q.x * 2.6) * sin(q.y * 2.6) * 0.04;
    vec3 c = base * (diff * 0.62 + th);
    c += mix(base, vec3(1.0), 0.5) * pow(max(dot(n, normalize(L + vec3(0.0, 0.0, 1.0))), 0.0), 26.0) * 0.45;
    col = over(col, c, lv * 0.96);
    return col;
}
