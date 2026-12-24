// Sparkler: a sparkler fizzes at the end of its wire, spitting branching sparks in theme colours that
// arc, fork and fade, while it sways and writes light trails behind it. It follows the pointer, clicks
// throw a burst of sparks, holding makes it fizz harder left to right and the completed hold flares.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.7, 0.9 * lv);
    vec2 tip = uInside > 0.5 ? uCursor : vec2(W * (0.5 + 0.35 * sin(uClock * 1.1)), H * (0.45 + 0.2 * sin(uClock * 1.7)));
    for (int k = 1; k < 8; k++) {
        float fk = float(k);
        vec2 tp = uInside > 0.5 ? tip : vec2(W * (0.5 + 0.35 * sin((uClock - fk * 0.05) * 1.1)), H * (0.45 + 0.2 * sin((uClock - fk * 0.05) * 1.7)));
        col = add(col, pal5(0.15), glowR(length(q - tp), 1.5) * (1.0 - fk / 8.0) * 0.25 * lv);
    }
    col = add(col, cFg.rgb * 0.5, (1.0 - smoothstep(0.3, 0.9, sdSegment(q, tip, tip + vec2(H * 0.25, H * 0.9)))) * 0.5 * lv);
    float inten = 1.0 + 1.0 * uHold + 1.5 * clickFlash(0.6) + 2.0 * doneFlash(1.0);
    float n = 18.0 + 10.0 * min(inten - 1.0, 1.0);
    for (int i = 0; i < 28; i++) {
        float fi = float(i);
        if (fi >= n) break;
        float T = 0.45 + 0.3 * hash1(fi * 1.3);
        float t = uClock + hash1(fi) * T;
        float cyc = floor(t / T), u = fract(t / T);
        float id = cyc * 31.0 + fi;
        float a = hash1(id) * 6.2832;
        float len = H * (0.55 + 0.7 * hash1(id + 2.0)) * min(inten, 2.0) * 0.7;
        vec2 dir = vec2(cos(a), sin(a));
        vec2 e = tip + dir * len * u + vec2(0.0, u * u * H * 0.2);
        vec2 s = tip + dir * len * max(u - 0.35, 0.0);
        float d = sdSegment(q, s, e);
        vec3 c = mix(pal5(hash1(id + 5.0) * 0.5), vec3(1.0), 0.4);
        float fade = 1.0 - u;
        col = add(col, c, (1.0 - smoothstep(0.2, 0.8, d)) * fade * lv);
        vec2 fk1 = e + rot(0.6) * dir * len * 0.2 * u;
        col = add(col, c, (1.0 - smoothstep(0.2, 0.7, sdSegment(q, e, fk1))) * fade * step(0.5, u) * lv);
    }
    col = add(col, vec3(1.0), glowR(length(q - tip), 2.5 * inten) * 1.2 * lv);
    col = add(col, pal5(0.1), glowR(length(q - tip), H * 0.4) * 0.25 * inten * lv);
    return col;
}
