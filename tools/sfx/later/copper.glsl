// Copper Bars: glossy raster bars swing up and down the control on sine paths, each a rounded tube of
// theme colour with a bright core, weaving in front of and behind each other like an old demo. The bars
// lean toward the pointer, clicks knock them apart with a bounce, holding stacks them into a rainbow left
// to right and the completed hold flashes them white.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    col = over(col, deepBg(), 0.88 * lv);
    float bh = max(3.0, H * 0.13);
    float hc = hcov(q);
    float kk = 0.0;
    for (int k = 0; k < 3; k++) {
        vec4 c4 = k == 0 ? uK0 : (k == 1 ? uK1 : uK2);
        if (c4.w > 0.5 && c4.z < 1.4) kk += exp(-c4.z * 3.0) * sin(c4.z * 16.0);
    }
    vec3 acc = vec3(0.0);
    float best = -2.0;
    for (int i = 0; i < 6; i++) {
        float fi = float(i);
        float ph = uClock * (1.3 + fi * 0.17) + fi * 1.05;
        float y = H * 0.5 + sin(ph) * (H * 0.5 - bh * 0.6);
        y = mix(y, uCursor.y, 0.4 * uInside * exp(-abs(y - uCursor.y) / H));
        y += kk * H * 0.6 * (hash1(fi + 3.0) - 0.5);
        y = mix(y, (fi + 0.5) * H / 6.0, hc);
        float z = mix(cos(ph), fi * 0.1, hc);
        float t = (q.y - y) / (bh * mix(1.0, 0.55, hc));
        float prof = max(0.0, 1.0 - t * t);
        if (prof > 0.0 && z > best) {
            best = z;
            vec3 bc = pal5(fi / 6.0 + uClock * 0.03);
            acc = (bc * (0.3 + 0.8 * prof) + vec3(1.0) * pow(prof, 8.0) * 0.45) * (0.7 + 0.3 * z);
        }
    }
    acc *= 0.9 + 0.1 * sin(q.x * 0.2 - uClock * 6.0);
    acc = mix(acc, vec3(1.0), doneFlash(0.6) * step(-1.5, best) * 0.8);
    col = add(col, acc * 0.85, lv);
    col = add(col, cAcc.rgb, exp(-length(q - focus()) / (H * 0.7)) * 0.1 * uInside * lv);
    return col;
}
