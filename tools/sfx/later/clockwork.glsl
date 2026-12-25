// Clockwork: interlocking gears turn together across the control, each one driving its neighbours, their
// metal teeth catching the theme colours and a light that follows the pointer. Clicks jolt the train
// forward, holding winds it faster and the completed hold spins every gear up at once.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.8, 0.88 * lv);
    float spd = 1.0 + 3.0 * uHold + 6.0 * doneFlash(1.5) + 3.0 * clickFlash(0.4);
    float th = uClock * 0.6 * spd;
    vec2 L = lightPos();
    float R0 = H * 0.42;
    float x = -R0 * 0.3;
    float dir = 1.0;
    float ph = 0.0;
    for (int i = 0; i < 7; i++) {
        float fi = float(i);
        float R = R0 * (0.65 + 0.45 * hash1(fi * 3.1));
        float teeth = floor(R / (H * 0.05));
        vec2 c = vec2(x, H * 0.5 + (mod(fi, 2.0) - 0.5) * H * 0.25);
        float ang = dir * th * (R0 / R) + ph;
        vec2 p = q - c;
        float rr = length(p);
        if (rr < R * 1.2) {
            float a = atan(p.y, p.x) + ang;
            float tooth = smoothstep(-0.3, 0.3, cos(a * teeth)) * R * 0.15;
            float body = rr - (R * 0.88 + tooth);
            float ring = abs(rr - R * 0.55) - R * 0.1;
            float spk = abs(sin(a * 2.5)) * rr - R * 0.1;
            float inner = rr < R * 0.74 ? 1.0 - smoothstep(-0.5, 0.5, min(min(ring, spk), rr - R * 0.18)) : 1.0;
            float m = (1.0 - smoothstep(-0.5, 0.5, body)) * inner;
            vec3 gc = mix(cFg.rgb * 0.35, pal5(fi * 0.17 + 0.1), 0.55);
            float lit = 0.45 + 0.75 * clamp(dot(normalize(p + 1e-3), normalize(L - c)), 0.0, 1.0);
            gc *= lit;
            gc += vec3(1.0) * glowR(abs(body), 0.6) * 0.25 * lit;
            col = over(col, gc, m * lv);
        }
        float Rn = R0 * (0.65 + 0.45 * hash1((fi + 1.0) * 3.1));
        x += sqrt(max(pow((R + Rn) * 0.98, 2.0) - pow(H * 0.25, 2.0), 1.0));
        dir = -dir;
        ph += 3.1416 / teeth;
        if (x > W + R0) break;
    }
    return col;
}
