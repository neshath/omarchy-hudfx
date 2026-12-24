// Fireflies: soft glowing fireflies drift and blink over a dark meadow in the theme's warm colours.
// They gather and circle round the pointer, scatter from clicks, line up along the hold front as you
// hold, and all flash together when the hold completes.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, mix(deepBg(), cGrn.rgb * 0.15, 0.3), 0.8 * lv);
    for (int i = 0; i < 24; i++) {
        float fi = float(i);
        float h = hash1(fi * 2.17 + uSeed), h2 = hash1(fi * 5.3 + 1.1);
        vec2 pos = vec2(W * h + sin(uClock * (0.4 + 0.5 * h2) + fi) * W * 0.1, H * (0.2 + 0.6 * h2) + cos(uClock * (0.7 + 0.6 * h) + fi * 2.0) * H * 0.25);
        vec2 orbit = uCursor + rot(uClock * (1.2 + h) + fi * 0.9) * vec2(H * (0.35 + 0.4 * h2), 0.0) * vec2(1.6, 0.6);
        pos = mix(pos, orbit, 0.65 * uInside);
        vec2 hold = vec2(uHold * W, H * (0.15 + 0.7 * h2));
        pos = mix(pos, hold, 0.7 * uHolding * smoothstep(0.0, 0.3, uHold));
        vec2 kd = pos - uK0.xy;
        pos += normalize(kd + 1e-3) * H * 0.8 * clickFlash(0.9) * exp(-dot(kd, kd) / (H * H * 3.0));
        float blink = pow(0.5 + 0.5 * sin(uClock * (1.4 + 1.3 * h) + h * 40.0), 5.0);
        blink = max(blink, doneFlash(1.0));
        vec3 c = mix(pal5(0.6 + 0.4 * h), mix(cYel.rgb, vec3(1.0), 0.2), 0.45);
        float d = length(q - pos);
        col = add(col, c, glowR(d, H * 0.16) * (0.25 + 0.9 * blink) * lv);
        col = add(col, mix(c, vec3(1.0), 0.6), dotR(d, 1.3) * (0.45 + 0.8 * blink) * lv);
    }
    return col;
}
