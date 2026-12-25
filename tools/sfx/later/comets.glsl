// Comets: comets streak across the control on long diagonal paths, heads white-hot and tails fanning out
// in theme colours. They bend round the pointer as if it had gravity, clicks launch a comet from the
// click, holding speeds them all up and the completed hold rains a meteor shower.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg() * 0.8, 0.85 * lv);
    col = add(col, cFg.rgb, starsAt(q, 7.0, 0.12) * 0.6 * lv);
    float sh = doneFlash(1.6);
    for (int i = 0; i < 11; i++) {
        float fi = float(i);
        if (i >= 6 && sh <= 0.0) break;
        float h = hash1(fi * 3.31 + uSeed);
        vec2 dir = normalize(vec2(1.0, 0.28 + 0.25 * hash1(fi * 1.7)));
        float L = W + H * 6.0;
        float sp = (0.18 + 0.14 * h) * (1.0 + 1.5 * uHold) * (i >= 6 ? 3.0 : 1.0);
        float t = fract(uClock * sp + h) * 1.3 - 0.15;
        vec2 st = vec2(W * (hash1(fi * 5.1) * 1.2 - 0.6) - H * 2.0, -H * (1.0 + hash1(fi * 2.9)));
        vec2 head = st + dir * t * L;
        vec2 tf = fc - head;
        head += tf * 0.3 * exp(-dot(tf, tf) / (H * H * 2.0)) * uInside;
        vec2 v = q - head;
        float along = -dot(v, dir);
        float perp = abs(v.x * dir.y - v.y * dir.x);
        float len = H * (1.2 + 0.8 * h) * (1.0 + uHold);
        float w = 1.0 + along * 0.12;
        vec3 c = pal5(h);
        float tail = step(0.0, along) * exp(-along / len) * (1.0 - smoothstep(w * 0.4, w, perp));
        col = add(col, c, tail * 1.4 * (i >= 6 ? sh : 1.0) * lv);
        col = add(col, c, step(0.0, along) * exp(-along / (len * 0.6)) * glowR(perp, w * 2.0) * 0.3 * lv);
        col = add(col, mix(c, vec3(1.0), 0.7), glowR(length(v), 2.4) * 1.3 * (i >= 6 ? sh : 1.0) * lv);
    }
    if (uK0.w > 0.5 && uK0.z < 1.2) {
        vec2 head = uK0.xy + vec2(1.0, 0.35) * uK0.z * H * 6.0;
        vec2 v = q - head; vec2 dir = normalize(vec2(1.0, 0.35));
        float along = -dot(v, dir), perp = abs(v.x * dir.y - v.y * dir.x);
        col = add(col, pal5(0.8), step(0.0, along) * exp(-along / (H * 1.5)) * (1.0 - smoothstep(0.3, 0.6 + along * 0.08, perp)) * lv);
        col = add(col, vec3(1.0), glowR(length(v), 1.8) * lv);
    }
    return col;
}
