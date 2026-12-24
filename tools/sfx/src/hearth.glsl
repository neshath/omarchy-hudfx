// Hearth Glow: firelight breathes up from the bottom edge where the pointer reveals, sparks drift up;
// hold banks the fire left to right; a click pops a handful of embers.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    float y = 1.0 - q.y / uSize.y;                       // 0 at the bottom
    if (lv > 0.001) {
        float fl = fbm(vec2(q.x * 0.035, q.y * 0.03 - uClock * 1.4) + uSeed);
        float heat = clamp((1.0 - y) * (0.55 + 0.5 * uHold) + fl * 0.6 - 0.2, 0.0, 1.0);
        vec3 c = mix(cRed.rgb * 0.55, cOra.rgb, smoothstep(0.15, 0.55, heat));
        c = mix(c, mix(cYel.rgb, vec3(1.0, 0.95, 0.8), 0.3), smoothstep(0.62, 0.95, heat));
        col = over(col, c, (0.25 + 0.7 * heat) * lv * 0.9);
        col = over(col, vec3(0.08, 0.02, 0.0), 0.25 * lv * smoothstep(0.5, 1.0, y));  // smoky top
        for (int i = 0; i < 14; i++) {
            float fi = float(i);
            float sp = 16.0 + 28.0 * hash1(fi * 3.1 + uSeed);
            float t = fract(uClock * sp / max(uSize.y, 1.0) + hash1(fi * 7.3));
            vec2 sc = vec2(hash1(fi + uSeed * 0.1) * uSize.x + sin(uClock * 2.0 + fi) * 5.0, uSize.y * (1.0 - t));
            float d = length(q - sc);
            col = add(col, mix(cOra.rgb, cYel.rgb, hash1(fi)), (1.0 - smoothstep(0.5, 1.6, d)) * (1.0 - t) * lv);
        }
    }
    float b = bursts(q, 0.9, 70.0, -40.0, 1.6);
    col = add(col, cYel.rgb, b);
    col = add(col, cOra.rgb, 0.35 * doneFlash(0.5));
    return col;
}
