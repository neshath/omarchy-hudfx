// Supernova: a star swells and bursts on a loop, throwing out an expanding shell of glowing filaments in
// theme colours behind a bright shock ring and leaving a glowing remnant. The star sits under the
// pointer, clicks detonate one on the spot, holding swells the star and the completed hold sets off
// the biggest blast.
float blast(vec2 q, vec2 c, float t, float size) {
    vec2 d = q - c;
    float r = length(d), ang = atan(d.y, d.x);
    float rs = pow(clamp(t, 0.0, 1.0), 0.55) * size;
    float fil = smoothstep(0.45, 0.8, vnoise(vec2(ang * 5.0, r * 0.08) + c * 0.01));
    float shell = exp(-pow((r - rs) / (2.0 + rs * 0.12), 2.0)) * (0.35 + 0.9 * fil) + glowR(abs(r - rs), 1.0) * 0.8;
    float inner = smoothstep(rs, 0.0, r) * fil * 0.35;
    return (shell + inner) * (1.0 - clamp(t, 0.0, 1.0));
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002 && uK0.w < 0.5) return col;
    float W = uSize.x, H = uSize.y;
    vec2 c = uInside > 0.5 ? uCursor : vec2(W * (0.5 + 0.25 * sin(uClock * 0.21)), H * 0.5);
    col = over(col, deepBg() * 0.8, 0.85 * lv);
    col = add(col, cFg.rgb, starsAt(q, 7.0, 0.1) * 0.5 * lv);
    float T = 3.2;
    float t = fract(uClock / T);
    float sw = smoothstep(0.0, 0.25, t) * step(t, 0.25);
    vec3 sc = mix(pal5(0.1), vec3(1.0), 0.5);
    float sr = H * (0.06 + 0.1 * sw + 0.12 * uHold);
    col = add(col, sc, glowR(length(q - c) - sr, H * 0.08) * (0.6 + sw) * lv);
    float bt = (t - 0.25) / 0.75;
    vec2 d = q - c;
    vec3 fcol = pal5(atan(d.y, d.x) / 6.2832 + length(d) / W * 0.5 + uClock * 0.05);
    if (t > 0.25) col = add(col, fcol, blast(q, c, bt, W * 0.55) * lv);
    if (uK0.w > 0.5 && uK0.z < 1.4) col = add(col, mix(fcol, vec3(1.0), 0.3), blast(q, uK0.xy, uK0.z / 1.4, H * 3.0) * 1.2);
    if (uDone < 2.0) col = add(col, mix(fcol, vec3(1.0), 0.2), blast(q, c, uDone / 2.0, W * 0.9) * 1.6 * lv);
    return col;
}
