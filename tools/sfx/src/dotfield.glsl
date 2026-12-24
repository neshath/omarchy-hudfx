// Dot Field: a grid of dots that behaves like a sprung membrane. Dots are pushed away from the pointer and
// dragged along with its motion, swelling and taking colour near it; holding sends pulses rippling out
// left to right and clicks punch a shock through the grid.
vec2 offsetOf(vec2 b) {
    vec2 fc = focus();
    vec2 d = b - fc;
    float H = uSize.y;
    float w = exp(-dot(d, d) / (H * H * 0.6)) * uInside;
    vec2 o = normalize(d + 1e-3) * 5.0 * w;
    o += clamp(uVel * 0.004, vec2(-6.0), vec2(6.0)) * w;
    o += normalize(d + 1e-3) * sin(uClock * 18.0 - length(d) * 0.25) * min(uSpeed / 1800.0, 1.0) * 1.5 * w;
    for (int k = 0; k < 3; k++) {
        vec4 kk = k == 0 ? uK0 : (k == 1 ? uK1 : uK2);
        o += normalize(b - kk.xy + 1e-3) * 5.0 * ringAt(b, kk, 1.0, 130.0, 12.0);
    }
    return o;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float pitch = 7.0;
    vec2 base = floor(q / pitch);
    vec2 fc = focus();
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
        vec2 b = (base + vec2(float(i), float(j)) + 0.5) * pitch;
        vec2 o = offsetOf(b);
        vec2 p = b + o;
        float near = exp(-dot(b - fc, b - fc) / (uSize.y * uSize.y * 0.5)) * uInside;
        float hc = holdOf(uHold, b.x, uSize.x, 0.5, 0.05);
        float pulse = hc * (0.5 + 0.5 * sin(b.x * 0.12 - uClock * 9.0));
        float rad = 0.8 + 1.5 * near + 1.2 * pulse + length(o) * 0.12;
        float d = length(q - p);
        float dotm = 1.0 - smoothstep(rad - 0.6, rad + 0.6, d);
        vec3 c = mix(cFg.rgb * 0.5, mix(cAcc.rgb, vec3(1.0), 0.2), clamp(near * 1.3 + pulse, 0.0, 1.0));
        col = add(col, c, dotm * lv * (0.55 + 0.45 * clamp(near + pulse, 0.0, 1.0)));
    }
    return col;
}
