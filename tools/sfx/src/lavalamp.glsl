// Lava Lamp: warm wax blobs rise, stretch, merge and sink through glowing liquid lit from below. The
// pointer warms the wax so blobs drift toward it, holding turns the heat up left to right for bigger
// blobs, and clicks release a fresh bubble.
float wax(vec2 q) {
    float H = uSize.y, W = uSize.x;
    vec2 fc = focus();
    float f = 0.0;
    for (int i = 0; i < 7; i++) {
        float fi = float(i);
        float h = hash1(fi * 7.3 + uSeed);
        float ph = fract(uClock * (0.05 + 0.04 * h) + h);
        float y = H * (1.25 - 1.5 * (0.5 - 0.5 * cos(ph * 6.2832)));
        float x = W * (0.07 + 0.86 * hash1(fi * 3.1 + 1.0)) + sin(uClock * 0.3 + fi) * W * 0.03;
        vec2 c = vec2(x, y);
        c.x += (fc.x - c.x) * 0.15 * uInside;
        float heat = holdOf(uHold, c.x, W, 0.5, 0.1);
        float r = H * (0.16 + 0.1 * h) * (1.0 + 0.55 * heat);
        vec2 d = (q - c) * vec2(1.0, 0.8);
        f += r * r / (dot(d, d) + 1.0);
    }
    if (uK0.w > 0.5 && uK0.z < 3.0) { vec2 d = q - uK0.xy - vec2(0.0, -uK0.z * H * 0.5); float r = H * 0.14 * min(uK0.z * 4.0, 1.0); f += r * r / (dot(d, d) + 1.0); }
    return f;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    vec3 liquid = mix(cMag.rgb * 0.22, cOra.rgb * 0.35, smoothstep(0.0, H, q.y));
    col = over(col, liquid, lv * 0.85);
    float f = wax(q);
    float a = smoothstep(0.9, 1.1, f);
    vec3 hot = mix(cOra.rgb, vec3(1.0, 0.85, 0.4), 0.35), cool = mix(cRed.rgb, cMag.rgb, 0.4);
    vec3 c = mix(cool, hot, smoothstep(0.0, H, q.y) * 0.7 + 0.3 * smoothstep(1.0, 3.0, f));
    c *= 0.75 + 0.35 * smoothstep(1.0, 2.5, f);
    c += vec3(1.0, 0.9, 0.7) * (1.0 - smoothstep(1.0, 1.35, f)) * a * 0.25;
    col = over(col, c, a * lv);
    col = add(col, hot, smoothstep(0.5, 1.0, f) * (1.0 - a) * 0.25 * lv);
    return col;
}
