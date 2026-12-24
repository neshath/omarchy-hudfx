// Riso: a two-ink risograph print, fluoro pink and blue halftones overprinting on warm paper with the
// misregistration and grain of the real thing. The shapes drift and shy away from the pointer, holding
// lays the ink on heavier left to right and the completed hold overprints a flash of yellow.
float screenDot(vec2 q, float ang, float pitch, float dens) {
    vec2 c = fract(rot(ang) * q / pitch) - 0.5;
    float rad = sqrt(clamp(dens, 0.0, 1.0)) * 0.64 * pitch;
    return 1.0 - smoothstep(rad - 0.55, rad + 0.55, length(c) * pitch);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    float hc = hcov(q);
    vec2 c1 = vec2(W * 0.32 + sin(uClock * 0.4) * W * 0.08, H * 0.5 + cos(uClock * 0.3) * H * 0.1);
    vec2 push = normalize(c1 - fc + 0.001) * H * 0.35 * uInside * exp(-length(c1 - fc) / (H * 1.5));
    float dA = 1.0 - smoothstep(-H * 0.15, H * 0.15, length(q - c1 - push) - H * 0.55);
    dA = max(dA, smoothstep(0.5, 0.75, fbm(q * 0.025 + vec2(uClock * 0.05, 2.0))));
    float wv = H * 0.58 + sin(q.x * 0.022 + uClock * 0.5) * H * 0.25;
    float dB = smoothstep(wv - H * 0.25, wv + H * 0.15, q.y);
    vec2 c2 = vec2(W * 0.74 - sin(uClock * 0.33) * W * 0.06, H * 0.3);
    dB = max(dB, 1.0 - smoothstep(-H * 0.1, H * 0.1, length(q - c2) - H * 0.4));
    float k = 0.55 + 0.45 * hc;
    vec2 mis = vec2(1.3 * sin(uClock * 0.7 + 1.0), 0.9 * cos(uClock * 0.53));
    float a = screenDot(q, 0.26, 3.4, dA * k);
    float b = screenDot(q + mis, 0.785, 3.4, dB * k);
    float y = screenDot(q - mis, 0.0, 3.4, doneFlash(1.2) * 0.75);
    float grain = hash2(floor(q)) - 0.5;
    vec3 paper = vec3(0.94, 0.92, 0.87) * (0.97 + grain * 0.06);
    vec3 pink = mix(vec3(1.0, 0.3, 0.62), cMag.rgb, 0.25);
    vec3 blue = mix(vec3(0.12, 0.4, 0.92), cBlu.rgb, 0.25);
    vec3 c = paper * mix(vec3(1.0), pink, a * (0.9 + grain * 0.15)) * mix(vec3(1.0), blue, b * (0.9 - grain * 0.15));
    c *= mix(vec3(1.0), vec3(1.0, 0.9, 0.2), y);
    col = over(col, c, lv);
    return col;
}
