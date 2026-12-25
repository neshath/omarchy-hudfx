// Hypno Spiral: a deep spiral of theme-coloured bands winds endlessly inward, its arms breathing in and
// out. The spiral's eye follows the pointer, clicks send a bright band rushing inward, holding speeds the
// twist left to right and the completed hold reverses it in a flash.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 c = uInside > 0.5 ? uCursor : uSize * 0.5 + vec2(sin(uClock * 0.4) * W * 0.15, cos(uClock * 0.3) * H * 0.1);
    vec2 d = q - c;
    float r = length(d) / H;
    float a = atan(d.y, d.x);
    float dirn = uDone < 1.2 ? -1.0 : 1.0;
    float t = uClock * (1.2 + 2.5 * uHold) * dirn;
    float arms = 3.0;
    float s = fract((a * arms / 6.2832) + log(r + 0.02) * (1.6 + 0.3 * sin(uClock * 0.7)) + t * 0.5);
    float band = smoothstep(0.0, 0.08, s) * (1.0 - smoothstep(0.42, 0.5, s));
    float hc = holdOf(uHold, q.x, W, 0.5, 0.05);
    vec3 c1 = mix(pal5(log(r + 0.05) * 0.3 + uClock * 0.04), cAcc.rgb, hc * 0.7);
    col = over(col, deepBg() * 0.7, 0.9 * lv);
    float fade = smoothstep(0.0, 0.12, r);
    col = add(col, c1, band * (0.25 + 0.35 * fade) * lv);
    if (uK0.w > 0.5 && uK0.z < 1.0) col = add(col, vec3(1.0), (1.0 - smoothstep(0.0, 0.08, abs(r - (1.0 - uK0.z) * 1.5))) * band * lv);
    col = add(col, mix(c1, vec3(1.0), 0.5), glowR(r * H, H * 0.12) * (0.6 + doneFlash(1.0)) * lv);
    return col;
}
