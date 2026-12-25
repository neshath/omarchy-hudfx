// Kaleidoscope: an eight-fold mirror spins over drifting shards of the theme's colours, so the pattern
// constantly folds into new symmetric blooms. The pointer moves the centre of the mirror, holding spins
// it faster and floods it with accent left to right, clicks shatter it into a new pattern and the
// completed hold blooms it outward.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 cc = uSize * 0.5 + (uCursor - uSize * 0.5) * 0.45 * uInside;
    vec2 p = q - cc;
    float r = length(p);
    float a = atan(p.y, p.x) + uClock * (0.35 + 1.2 * uHold);
    float seg = 6.2832 / 8.0;
    a = abs(mod(a, seg) - seg * 0.5);
    vec2 pp = vec2(cos(a), sin(a)) * r * (1.0 - 0.3 * doneFlash(1.0));
    pp += vec2(uClock * 9.0, uClock * 3.0) + floor(uK0.z < 0.4 ? 1.0 : 0.0) * 37.0;
    float v = vnoise(pp * 0.07) * 0.65 + vnoise(pp * 0.19 + 3.0) * 0.35;
    float b = fract(v * 4.0 + uClock * 0.25);
    float shard = smoothstep(0.08, 0.14, b) * (1.0 - smoothstep(0.82, 0.9, b));
    float edge = 1.0 - smoothstep(0.0, 0.06, min(b, 1.0 - b));
    float hc = hcov(q);
    vec3 c = mix(pal5(v * 2.2 + r * 0.004 + uClock * 0.03), cAcc.rgb, hc * 0.6);
    col = over(col, deepBg(), 0.7 * lv);
    col = over(col, c * (0.45 + 0.45 * shard), 0.85 * lv);
    col = add(col, mix(c, vec3(1.0), 0.5), edge * 0.6 * lv);
    col = add(col, vec3(1.0), glowR(r, H * 0.15) * 0.25 * lv);
    return col;
}
