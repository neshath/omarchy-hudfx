// Jellyfish: translucent jellyfish pulse their bells and drift upward through dark water, their trailing
// tentacles swaying, glowing in theme colours with a soft inner light. They flee gently from the pointer,
// clicks make every bell contract at once, holding lights them accent left to right and the completed
// hold flashes their glow.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg() * 0.75, 0.9 * lv);
    col = add(col, pal5(0.6), step(0.985, hash2(floor(q * 0.5 + vec2(0.0, uClock * 2.0)))) * 0.3 * lv);
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        float h = hash1(fi * 4.1 + uSeed);
        float R = H * (0.22 + 0.12 * h);
        float span = H + R * 5.0;
        float pul = 0.5 + 0.5 * sin(uClock * (2.2 + h) + fi * 2.0);
        pul = max(pul, clickFlash(0.8));
        float y = H + R * 3.0 - fract(uClock * (0.06 + 0.03 * h) + h) * span;
        float x = W * (0.1 + 0.8 * fract(h * 7.3 + fi * 0.21)) + sin(uClock * 0.5 + fi) * R;
        vec2 c = vec2(x, y);
        vec2 dp = c - fc;
        c += normalize(dp + 1e-3) * exp(-dot(dp, dp) / (H * H * 0.6)) * H * 0.4 * uInside;
        float hc = holdOf(uHold, c.x, W, 0.5, 0.05);
        vec3 jc = mix(pal5(h + fi * 0.13), cAcc.rgb, hc * 0.8) * (1.0 + doneFlash(1.0));
        vec2 p = q - c;
        float bw = R * (1.0 - 0.18 * pul), bh = R * (0.7 + 0.15 * pul);
        vec2 e = p / vec2(bw, bh);
        float bell = length(e);
        float top = step(p.y, R * 0.15 * (1.0 - abs(e.x)));
        float rim = glowR(abs(bell - 1.0) * R, 1.0) * top;
        float fill = (1.0 - smoothstep(0.95, 1.0, bell)) * top;
        col = add(col, jc, (rim * 1.3 + fill * (0.25 + 0.4 * (1.0 - bell)) + glowR(bell * R, R * 0.6) * 0.25) * lv);
        for (int t = 0; t < 4; t++) {
            float ft = float(t);
            float tx = (ft / 3.0 - 0.5) * bw * 1.4;
            float yy = p.y - R * 0.1;
            if (yy < 0.0 || yy > R * 2.6) continue;
            float sway = sin(yy / R * 3.0 - uClock * 3.0 + ft) * R * 0.18 * (yy / R);
            float dd = abs(p.x - tx - sway);
            col = add(col, jc, (1.0 - smoothstep(0.2, 0.8, dd)) * (1.0 - yy / (R * 2.6)) * 0.85 * lv);
        }
    }
    return col;
}
