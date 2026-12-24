// Grid Warp: a fine grid is pulled toward the pointer like a gravity well; a click sends a shockwave
// through it; hold lights the cells left to right.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    vec2 c = focus();
    vec2 d = c - q;
    float r2 = dot(d, d);
    float well = exp(-r2 / (uSize.y * uSize.y * 0.9)) * (0.35 + 0.25 * uInside);
    vec2 w = q + d * well;
    for (int i = 0; i < 3; i++) {
        vec4 k = i == 0 ? uK0 : (i == 1 ? uK1 : uK2);
        if (k.w > 0.5 && k.z < 0.9) {
            vec2 kd = q - k.xy; float kl = length(kd) + 0.001;
            float wave = sin((kl - k.z * 160.0) * 0.25) * exp(-abs(kl - k.z * 160.0) / 10.0) * (1.0 - k.z / 0.9);
            w += kd / kl * wave * 4.0;
        }
    }
    float sp = 10.0;
    vec2 gq = abs(fract(w / sp + 0.5) - 0.5) * sp;
    float line = max(1.0 - smoothstep(0.25, 1.0, gq.x), 1.0 - smoothstep(0.25, 1.0, gq.y));
    float node = 1.0 - smoothstep(0.6, 1.8, length(gq));
    float glow = 1.0 - smoothstep(0.0, uSize.y * 1.2, length(d));
    vec3 lc = mix(cAcc.rgb, cCyn.rgb, glow);
    float hc = hcov(q);
    col = over(col, mix(cAcc.rgb, cBg.rgb, 0.35), hc * 0.85);
    col = over(col, hc > 0.5 ? cBg.rgb : lc, line * lv * (0.35 + 0.55 * glow));
    col = add(col, vec3(1.0), node * lv * glow * 0.6);
    return col;
}
