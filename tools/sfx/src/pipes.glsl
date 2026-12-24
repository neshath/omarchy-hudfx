// Pipes: a shell pipeline in glass tubing. Packets stream through lit pipes into three process nodes and
// each stage recolours them, while a stderr branch drips red off the middle stage. Holding opens up the
// throughput and the completed hold flushes a bright burst through.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y, W = uSize.x;
    float yc = H * 0.42;
    float pr = max(2.5, H * 0.12);
    float nw = max(14.0, H * 0.75), nh = max(12.0, H * 0.62);
    float stageW = W / 4.0;
    float stage = clamp(floor(q.x / stageW + 0.5), 0.0, 3.0);
    vec3 sc = stage < 0.5 ? mix(cFg.rgb, vec3(1.0), 0.3) : (stage < 1.5 ? cCyn.rgb : (stage < 2.5 ? cMag.rgb : cGrn.rgb));
    // stderr pipe, from the middle node down
    float xs = stageW * 2.0;
    float dyS = abs(q.x - xs);
    if (q.y > yc && dyS < pr * 0.7) {
        float a = dyS / (pr * 0.7);
        col = over(col, cRed.rgb * 0.12, 0.6 * lv);
        col = add(col, cRed.rgb, (1.0 - smoothstep(0.75, 1.0, a)) * 0.0 + smoothstep(0.7, 1.0, a) * 0.25 * lv);
        float dv = fract((q.y - uClock * 26.0) / 14.0);
        float drip = step(hash1(floor((q.y - uClock * 26.0) / 14.0)), 0.5) * (1.0 - smoothstep(0.0, 0.3, abs(dv - 0.5) * 2.0 - 0.0));
        col = add(col, cRed.rgb, drip * (1.0 - a) * lv);
    }
    float dy = abs(q.y - yc);
    if (dy < pr) {
        float a = dy / pr;
        col = over(col, mix(cBg.rgb, cFg.rgb, 0.12), 0.65 * lv);
        float flow = 0.35 + 0.6 * uHold;
        float uu = (q.x - uClock * 70.0) / 11.0;
        float pid = floor(uu);
        float pp = fract(uu);
        float pkt = step(hash1(pid * 1.7 + uSeed), flow) * (1.0 - smoothstep(0.25, 0.4, abs(pp - 0.5))) * (1.0 - smoothstep(0.45, 0.75, a));
        col = add(col, sc, pkt * (0.8 + 0.4 * uHold) * lv);
        col = add(col, sc, exp(-abs(pp - 0.5) * 6.0) * step(hash1(pid * 1.7 + uSeed), flow) * 0.15 * lv);
        if (uDone < 1.0) {
            float fx = uDone * W * 1.4;
            col = add(col, vec3(1.0), exp(-pow((q.x - fx) / 12.0, 2.0)) * (1.0 - uDone) * 1.2 * lv);
        }
        col = add(col, vec3(1.0), (smoothstep(0.75, 1.0, a) * 0.3 + exp(-pow((q.y - yc + pr * 0.5) / 0.8, 2.0)) * 0.35) * lv);
    }
    for (int i = 1; i <= 3; i++) {
        vec2 nc = vec2(stageW * float(i), yc);
        float d = sdRound(q - nc, vec2(nw, nh) * 0.5, 3.0);
        float lit = holdOf(uHold, nc.x, W, 0.5, 0.04);
        float beat = 0.5 + 0.5 * sin(uClock * 7.0 - float(i) * 1.7);
        vec3 ncol = i == 1 ? cCyn.rgb : (i == 2 ? cMag.rgb : cGrn.rgb);
        col = over(col, mix(cBg.rgb, ncol, 0.08 + 0.12 * lit), fill(d) * lv);
        col = add(col, ncol, (1.0 - smoothstep(0.4, 1.2, abs(d + 0.6))) * (0.55 + 0.45 * max(lit, beat * 0.4)) * lv);
        col = add(col, ncol, exp(-max(d, 0.0) / 4.0) * (1.0 - fill(d)) * lit * 0.4 * lv);
        vec2 tp = q - nc + vec2(5.5, 2.5);
        float tc = floor(tp.x / 4.0);
        float g = (tc >= 0.0 && tc < 3.0) ? glyIn(tp - vec2(tc * 4.0, 0.0), letterOf(hash1(float(i) * 7.3 + tc * 1.9 + uSeed)), vec2(0.0), vec2(1.0)) : 0.0;
        col = add(col, mix(ncol, vec3(1.0), 0.4), g * fill(d) * 0.9 * lv);
    }
    return col;
}
