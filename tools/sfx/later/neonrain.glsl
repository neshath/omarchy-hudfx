// Neon Rain: streaks of neon light fall in layers of depth, splashing into rings of colour on a glossy
// floor that reflects them, all in the theme palette. The rain bends away from the pointer like it has
// an umbrella, clicks burst a splash, holding turns it into an accent downpour left to right and the
// completed hold flashes the floor.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg() * 0.7, 0.88 * lv);
    float fy = H * 0.82;
    for (int l = 0; l < 3; l++) {
        float fl = float(l);
        float cw = 5.0 + fl * 3.0;
        float sx = q.x + (q.x - fc.x) * 0.0;
        float dx = q.x - fc.x;
        sx += sign(dx) * exp(-dx * dx / (H * H * 0.4)) * H * 0.35 * uInside * smoothstep(fc.y + H, fc.y - H * 0.2, q.y);
        float ci = floor(sx / cw);
        float h = hash1(ci * 1.7 + fl * 13.0 + uSeed);
        if (h < 0.35) continue;
        float sp = H * (1.6 + 1.2 * h + fl * 0.6) * (1.0 + 1.0 * uHold);
        float len = H * (0.25 + 0.2 * fl);
        float y0 = fract(uClock * sp / (fy + len) + h * 7.0) * (fy + len);
        float xc = (ci + 0.5) * cw;
        float along = y0 - q.y;
        float hc = holdOf(uHold, xc, W, 0.5, 0.05);
        vec3 c = mix(pal5(h + fl * 0.2), cAcc.rgb, hc);
        float streak = step(0.0, along) * step(along, len) * (1.0 - along / len) * (1.0 - smoothstep(0.3, 0.8 + fl * 0.3, abs(sx - xc)));
        col = add(col, c, streak * (0.4 + 0.3 * fl) * step(q.y, fy) * lv);
        float ta = fract(uClock * sp / (fy + len) + h * 7.0) * (fy + len) - fy;
        float age = ta / len;
        if (age > 0.0 && age < 1.0) {
            vec2 rd = (q - vec2(xc, fy)) / vec2(1.0, 0.3);
            col = add(col, c, (1.0 - smoothstep(0.3, 1.0, abs(length(rd) - age * cw * 1.6))) * (1.0 - age) * 0.6 * lv);
        }
    }
    if (q.y > fy) {
        vec2 rq = vec2(q.x + sin(q.y * 1.3 + uClock * 4.0) * 0.8, 2.0 * fy - q.y);
        col = over(col, deepBg() * 0.6, 0.3 * lv);
        col = add(col, pal5(rq.x / W), glowR(q.y - fy, H * 0.15) * 0.2 * lv);
    }
    col = add(col, mix(pal5(0.4), vec3(1.0), 0.3), glowR(abs(q.y - fy), 1.0) * (0.4 + doneFlash(1.0)) * lv);
    if (uK0.w > 0.5 && uK0.z < 0.9) col = add(col, pal5(0.8), (1.0 - smoothstep(0.3, 1.2, abs(length((q - uK0.xy) / vec2(1.0, 0.5)) - uK0.z * H * 2.0))) * (1.0 - uK0.z / 0.9) * lv);
    return col;
}
