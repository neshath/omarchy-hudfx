// Oscilloscope: a glowing trace on a graticule; its amplitude follows the pointer's height and its
// frequency the pointer's position; a click sends a spike down the line; hold fills under the curve.
float wave(float x) {
    float a = (uInside > 0.5 ? abs(uCursor.y - uSize.y * 0.5) / (uSize.y * 0.5) : 0.4) * uSize.y * 0.38 + 2.0;
    float f = 0.05 + 0.12 * (uInside > 0.5 ? uCursor.x / max(uSize.x, 1.0) : 0.3);
    float y = uSize.y * 0.5 + a * sin(x * f - uClock * 7.0) * (0.85 + 0.15 * sin(x * 0.013 + uClock));
    for (int i = 0; i < 3; i++) {
        vec4 k = i == 0 ? uK0 : (i == 1 ? uK1 : uK2);
        if (k.w > 0.5 && k.z < 0.8) {
            float px = k.x + k.z * 300.0;
            y -= uSize.y * 0.4 * exp(-pow((x - px) / 4.0, 2.0)) * (1.0 - k.z / 0.8);
        }
    }
    return y;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    vec3 ph = mix(cGrn.rgb, vec3(0.8, 1.0, 0.85), 0.2);
    vec2 g = abs(fract(q / 10.0 + 0.5) - 0.5) * 10.0;
    float grat = max(1.0 - smoothstep(0.2, 0.8, g.x), 1.0 - smoothstep(0.2, 0.8, g.y));
    col = add(col, ph, grat * 0.12 * lv);
    float y = wave(q.x), y1 = wave(q.x + 1.0);
    float d = abs(q.y - y) / sqrt(1.0 + (y1 - y) * (y1 - y));
    float hc = hcov(q);
    col = over(col, ph * 0.5, hc * step(y, q.y) * 0.85);
    col = add(col, ph, (exp(-d / 0.9) * 1.1 + exp(-d / 5.0) * 0.3) * lv);
    return col;
}
