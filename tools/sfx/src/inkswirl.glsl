// Ink Swirl: marbled inks in the theme's colours fold and swirl through each other on a slow current,
// veined with light. The pointer stirs a vortex into the inks, clicks drop a ring of fresh ink, holding
// pours accent ink in left to right and the completed hold swirls everything at once.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    vec2 d = q - fc;
    float sw = exp(-dot(d, d) / (H * H * 1.2)) * (1.6 * uInside + 0.4 + 2.5 * doneFlash(1.5));
    vec2 p = (fc + rot(sw * (1.0 + 0.6 * sin(uClock * 0.8))) * d) / H;
    vec2 w1 = vec2(fbm(p * 1.3 + vec2(uClock * 0.15, 0.0)), fbm(p * 1.3 + vec2(4.1, -uClock * 0.12)));
    float v = fbm(p * 1.1 + w1 * 2.4 + vec2(0.0, uClock * 0.05));
    float vein = 1.0 - smoothstep(0.0, 0.05, abs(fract(v * 7.0) - 0.5) - 0.42);
    float hc = hcov(q);
    vec3 c = mix(pal5(v * 1.7 + uClock * 0.03), cAcc.rgb, hc * 0.8);
    float k = kick(q, H * 0.9, 1.2);
    col = over(col, deepBg(), 0.6 * lv);
    col = over(col, c * (0.42 + 0.4 * length(w1)), 0.88 * lv);
    col = add(col, mix(c, vec3(1.0), 0.6), vein * 0.4 * lv);
    col = add(col, pal5(0.8), (1.0 - smoothstep(0.0, 2.0, abs(length(q - uK0.xy) - uK0.z * 60.0))) * k * 0.8 * lv);
    return col;
}
