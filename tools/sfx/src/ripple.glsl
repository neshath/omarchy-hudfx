// Ripple Tank: two wave sources drift across a shallow tank and their ripples interfere into shifting
// bands of theme colour with bright crests. The pointer becomes a third source, clicks drop a pebble,
// holding raises the frequency left to right and the completed hold sends one big wave across.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.8, 0.88 * lv);
    vec2 s1 = vec2(W * (0.3 + 0.15 * sin(uClock * 0.37)), H * (0.5 + 0.35 * sin(uClock * 0.53)));
    vec2 s2 = vec2(W * (0.7 + 0.15 * cos(uClock * 0.29)), H * (0.5 + 0.35 * cos(uClock * 0.47)));
    float hc = holdOf(uHold, q.x, W, 0.5, 0.05);
    float k = 0.55 + 0.35 * hc;
    float t = uClock * 5.0;
    float h = sin(length(q - s1) * k - t) + sin(length(q - s2) * k - t);
    if (uInside > 0.5) h += 1.2 * sin(length(q - uCursor) * k - t) * exp(-length(q - uCursor) / (W * 0.6));
    if (uK0.w > 0.5 && uK0.z < 1.5) {
        float r = length(q - uK0.xy), rf = uK0.z * H * 3.0;
        h += 2.0 * sin((r - rf) * 0.7) * exp(-pow((r - rf) / (H * 0.5), 2.0)) * (1.0 - uK0.z / 1.5);
    }
    if (uDone < 1.6) { float r = q.x - uDone * W * 0.8; h += 2.5 * exp(-r * r / (H * H * 0.3)); }
    float v = h * 0.25 + 0.5;
    vec3 c = mix(pal5(v * 0.6 + uClock * 0.03), cAcc.rgb, hc * 0.5);
    col = add(col, c, smoothstep(0.4, 1.0, v) * 0.5 * lv);
    col = add(col, mix(c, vec3(1.0), 0.6), smoothstep(0.88, 1.05, v) * 0.45 * lv);
    return col;
}
