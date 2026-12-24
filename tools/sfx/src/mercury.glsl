// Mercury: beads of liquid metal that drift, merge and split as metaballs, mirroring a dark studio with a
// bright strip light. They gather toward the pointer, clicks drop new beads and holding pours more metal
// in left to right.
vec3 env(vec3 r) {
    float t = r.y + 0.1;
    vec3 c = t < 0.0 ? mix(vec3(0.85, 0.88, 0.94), vec3(0.22, 0.24, 0.3), smoothstep(-0.8, -0.02, t)) : mix(vec3(0.02), vec3(0.1, 0.1, 0.12), smoothstep(0.6, 0.0, t));
    c += vec3(1.0) * exp(-t * t / 0.0008) * 0.7;
    c += vec3(1.0) * step(t, 0.0) * exp(-pow((r.x - 0.3) / 0.08, 6.0));
    return c;
}
float bead(vec2 q, vec2 c, float r) { vec2 d = q - c; return r * r / (dot(d, d) + 1.0); }
float field(vec2 q) {
    float H = uSize.y, W = uSize.x;
    vec2 fc = focus();
    float f = 0.0;
    for (int i = 0; i < 6; i++) {
        float fi = float(i);
        vec2 c = vec2(W * (0.1 + 0.16 * fi) + sin(uClock * (0.4 + 0.13 * fi) + fi * 2.0) * W * 0.06, H * (0.5 + 0.3 * sin(uClock * (0.5 + 0.11 * fi) + fi)));
        c = mix(c, fc, 0.35 * uInside * exp(-abs(c.x - fc.x) / (H * 2.5)));
        f += bead(q, c, H * (0.16 + 0.06 * hash1(fi * 3.3)) * clamp(cov(c) * 1.5, 0.0, 1.0));
    }
    for (int k = 0; k < 5; k++) {
        float x = (float(k) + 0.5) / 5.0;
        f += bead(q, vec2(x * W, H * 0.5 + sin(x * 9.0 + uClock) * H * 0.15), H * 0.2 * smoothstep(x, x + 0.12, uHold));
    }
    if (uK0.w > 0.5) f += bead(q, uK0.xy, H * 0.17 * min(uK0.z * 5.0, 1.0) * (1.0 - smoothstep(2.0, 3.0, uK0.z)));
    if (uK1.w > 0.5) f += bead(q, uK1.xy, H * 0.17 * min(uK1.z * 5.0, 1.0) * (1.0 - smoothstep(2.0, 3.0, uK1.z)));
    return f;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = max(lvl(q), step(0.01, uHold));
    if (lv < 0.002) return col;
    float f = field(q);
    if (f < 0.6) return col;
    vec2 g = vec2(field(q + vec2(1.0, 0.0)) - f, field(q + vec2(0.0, 1.0)) - f);
    float gl = max(length(g), 1e-4);
    float a = smoothstep(-0.7, 0.7, (f - 1.0) / gl);
    float hgt = sqrt(clamp(f - 1.0, 0.0, 3.0));
    vec3 n = normalize(vec3(-g / gl * (1.0 - smoothstep(0.0, 1.2, hgt)) * 1.6, 0.3 + hgt));
    vec3 r = reflect(vec3(0.0, 0.0, -1.0), n);
    vec3 c = env(r) * mix(vec3(1.0), mix(cAcc.rgb, vec3(1.0), 0.5), 0.25);
    c *= 0.45 + 0.55 * n.z;
    col = over(col, c, a * 0.98);
    return col;
}
