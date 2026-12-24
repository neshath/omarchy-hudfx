// Snow Globe: a glass sheen and flakes swirling around the pointer; a click shakes the globe and the
// flakes fly out; hold whips up a blizzard that fills the control.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    vec2 c = focus();
    float R = uSize.y * (0.45 + 0.9 * uHold);
    float shake = clickFlash(0.9);
    col = over(col, mix(cBlu.rgb, cBg.rgb, 0.4), 0.35 * lv * (1.0 - smoothstep(R * 0.3, R * 1.6, length(q - c))));
    for (int i = 0; i < 26; i++) {
        float fi = float(i);
        float w = (0.6 + 1.4 * hash1(fi * 2.3)) * (1.0 + 3.0 * uHold) * (hash1(fi) > 0.5 ? 1.0 : -1.0);
        float rr = R * (0.25 + 0.85 * hash1(fi * 4.1)) * (1.0 + 2.2 * shake);
        float a = uClock * w + fi * 2.4;
        vec2 at = c + vec2(cos(a), sin(a) * 0.55) * rr + vec2(0.0, sin(uClock * 1.3 + fi) * 2.0);
        float sz = 0.8 + 1.4 * hash1(fi * 9.1);
        float d = length(q - at);
        col = add(col, vec3(0.97, 0.99, 1.0), (1.0 - smoothstep(sz * 0.4, sz * 1.3, d)) * lv * 0.95);
    }
    // glass highlight: a thin arc across the upper left
    float arc = abs(length((q - vec2(uSize.x * 0.35, uSize.y * 1.4)) * vec2(0.5, 1.0)) - uSize.y * 1.15);
    col = add(col, vec3(1.0), (1.0 - smoothstep(0.0, 3.5, arc)) * 0.12 * lv * (1.0 - smoothstep(uSize.x * 0.3, uSize.x * 0.75, q.x)));
    col = add(col, vec3(1.0), 0.25 * doneFlash(0.6));
    return col;
}
