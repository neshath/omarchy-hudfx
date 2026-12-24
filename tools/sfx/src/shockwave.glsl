// Shockwave: a fine dot lattice that a click blasts outward as a refracting shock ring with chromatic
// fringes. The lattice bulges like a lens under the pointer, holding draws it in toward the press point
// and the completed hold releases one big wave across the control.
vec2 disp(vec2 q, float s) {
    vec2 o = vec2(0.0);
    vec2 fc = focus();
    vec2 d = q - fc;
    float H = uSize.y;
    o -= d * 0.28 * exp(-dot(d, d) / (H * H * 0.35)) * uInside;
    o += d * 0.22 * uHold * exp(-dot(d, d) / (H * H * 1.5));
    for (int k = 0; k < 3; k++) {
        vec4 kk = k == 0 ? uK0 : (k == 1 ? uK1 : uK2);
        if (kk.w < 0.5 || kk.z > 1.0) continue;
        vec2 dk = q - kk.xy;
        float r = length(dk);
        o -= dk / max(r, 1.0) * 7.0 * s * exp(-pow((r - kk.z * 160.0) / 9.0, 2.0)) * (1.0 - kk.z);
    }
    float it = fract(uClock * 0.42);
    float ir = length(d);
    o -= d / max(ir, 1.0) * 3.5 * s * exp(-pow((ir - it * uSize.x * 0.7) / 10.0, 2.0)) * (1.0 - it) * uP;
    if (uDone < 1.4) {
        float r = length(d);
        o -= d / max(r, 1.0) * 10.0 * s * exp(-pow((r - uDone * uSize.x * 0.9) / 14.0, 2.0)) * (1.0 - uDone / 1.4);
    }
    return o;
}
float lattice(vec2 p) { return 1.0 - smoothstep(0.55, 1.15, length(fract(p / 6.0) - 0.5) * 6.0); }
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    vec2 o = disp(q, 1.0);
    float r = lattice(q + o * 1.0), g = lattice(q + o * 1.18), b = lattice(q + o * 1.36);
    float energy = clamp(length(o) / 6.0, 0.0, 1.0);
    vec3 base = mix(cFg.rgb * 0.7, cAcc.rgb * 1.3, energy);
    vec3 c = vec3(r, g, b) * (0.7 + 1.1 * energy) * mix(vec3(1.0), base * 1.4, 0.65);
    col = over(col, mix(cBg.rgb, cAcc.rgb, 0.06), 0.45 * lv);
    col = add(col, c, lv);
    col = add(col, mix(cAcc.rgb, vec3(1.0), 0.3), energy * energy * 0.5 * lv);
    col = add(col, cAcc.rgb, exp(-length(q - focus()) / (uSize.y * 0.6)) * 0.12 * uInside * lv);
    return col;
}
