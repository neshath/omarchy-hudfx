// Moiré: two sets of fine glowing rings, one centred on the pointer and one orbiting on its own, ripple
// outward through each other so interference patterns bloom and swim in two theme colours. Holding
// tightens the rings left to right, clicks fire a third set from the click and the completed hold
// flashes the pattern.
float ringsAt(vec2 q, vec2 c, float sp, float t) { return 1.0 - smoothstep(0.18, 0.5, abs(fract(length(q - c) / sp - t) - 0.5) * sp * 0.5); }
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg(), 0.8 * lv);
    float hc = hcov(q);
    float sp = 4.0 - 1.2 * hc;
    vec2 c1 = uInside > 0.5 ? uCursor : vec2(W * (0.35 + 0.15 * sin(uClock * 0.45)), H * 0.5);
    vec2 c2 = uSize * 0.5 + vec2(cos(uClock * 0.6) * W * 0.3, sin(uClock * 0.9) * H * 0.4);
    float l1 = ringsAt(q, c1, sp, uClock * 0.8), l2 = ringsAt(q, c2, sp, -uClock * 0.6);
    vec3 a = mix(pal5(0.1), cAcc.rgb, hc), b = pal5(0.55);
    col = add(col, a, l1 * 0.4 * lv);
    col = add(col, b, l2 * 0.4 * lv);
    col = add(col, mix(a, b, 0.5) + 0.3, l1 * l2 * 0.25 * lv);
    if (uK0.w > 0.5 && uK0.z < 1.5) col = add(col, pal5(0.8), ringsAt(q, uK0.xy, sp, uK0.z * 3.0) * (1.0 - uK0.z / 1.5) * 0.6 * lv);
    col = add(col, vec3(1.0), doneFlash(0.8) * (l1 + l2) * 0.4 * lv);
    return col;
}
