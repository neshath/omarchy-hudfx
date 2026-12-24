// Swarm: a school of glowing comets streams across the control on a shared current, each weaving on its
// own path and tinted by speed. They are drawn toward the pointer and swirl round it, clicks scatter
// them, holding lines them up into one accent stream left to right and the completed hold bursts them.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg(), 0.72 * lv);
    float cs = 16.0;
    vec2 flow = vec2(uClock * 14.0 * (1.0 + 1.5 * uHold), 0.0);
    vec2 qf = q - flow;
    vec2 ci = floor(qf / cs);
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
        vec2 cc = ci + vec2(float(i), float(j));
        float h = hash2(cc + uSeed), h2 = hash2(cc * 1.7 + 4.2);
        if (h < 0.25) continue;
        float a = 1.2 + 1.4 * h, b = 0.9 + 1.3 * h2;
        float hc0 = holdOf(uHold, (cc.x + 0.5) * cs + flow.x, W, 0.5, 0.05);
        float wob = 1.0 - 0.8 * hc0;
        vec2 off = vec2(sin(uClock * a + h * 6.28) * 0.45, cos(uClock * b + h2 * 6.28) * 0.4) * cs * wob;
        vec2 pos = (cc + 0.5) * cs + off + flow;
        vec2 tf = fc - pos;
        float pull = exp(-dot(tf, tf) / (H * H * 2.5)) * uInside;
        pos += normalize(tf + 1e-3) * min(length(tf) * 0.35, cs * 0.8) * pull + vec2(-tf.y, tf.x) / max(length(tf), 1.0) * cs * 0.5 * pull;
        vec2 kd = pos - uK0.xy;
        pos += normalize(kd + 1e-3) * cs * 0.9 * clickFlash(0.8) * exp(-dot(kd, kd) / (H * H * 4.0));
        vec2 v = vec2(cos(uClock * a + h * 6.28) * a * 0.45, -sin(uClock * b + h2 * 6.28) * b * 0.4) * cs * wob + vec2(14.0 * (1.0 + 1.5 * uHold), 0.0);
        float sp = length(v);
        vec2 tail = pos - v / max(sp, 1.0) * (3.0 + sp * 0.12);
        vec3 c = mix(pal5(h * 0.6 + sp * 0.006), cAcc.rgb, hc0);
        col = add(col, c, glowR(sdSegment(q, tail, pos), 0.9) * 0.9 * lv);
        col = add(col, mix(c, vec3(1.0), 0.6), dotR(length(q - pos), 1.0) * lv);
        col = add(col, c, glowR(length(q - pos), 4.0) * 0.12 * lv);
    }
    col = add(col, cAcc.rgb, doneFlash(0.6) * 0.3 * lv);
    return col;
}
