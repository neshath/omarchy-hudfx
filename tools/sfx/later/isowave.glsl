// Isometric Wave: a field of isometric columns rises and falls in a rolling wave, their lit tops and
// shaded sides picking out the theme palette. A swell rises under the pointer, clicks punch a ring
// through the field, holding lifts it left to right and the completed hold throws the whole field up.
float colH(vec2 cc, vec2 fc) {
    float W = uSize.x, H = uSize.y;
    float h = 0.35 + 0.3 * sin(cc.x * 0.07 + cc.y * 0.16 - uClock * 2.2) + 0.15 * sin(cc.x * 0.023 - cc.y * 0.05 + uClock * 1.3);
    h += 0.6 * exp(-dot(cc - fc, cc - fc) / (H * H * 0.5)) * uInside;
    if (uK0.w > 0.5) h += 0.7 * exp(-pow((length(cc - uK0.xy) - uK0.z * W) / (H * 0.25), 2.0)) * (1.0 - min(uK0.z, 1.0));
    h += holdOf(uHold, cc.x, W, 0.5, 0.05) * 0.35 + doneFlash(1.2) * 0.6;
    return max(h, 0.05);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.7, 0.9 * lv);
    vec2 fc = focus();
    float s = max(12.0, H / 2.4);
    float hs = s * 0.25, hw = s * 0.5;
    float hmax = H * 0.55;
    float u = q.x / hw;
    float a0 = floor(u);
    float nTop = floor((q.y + hmax * 1.6) / hs) + 1.0;
    for (int k = 0; k < 24; k++) {
        float n = nTop - float(k);
        float a = mod(a0 + n, 2.0) < 0.5 ? a0 : a0 + 1.0;
        vec2 cc = vec2(a * hw, n * hs);
        float h = colH(cc, fc) * hmax;
        float dx = q.x - cc.x;
        float wv = 1.0 - abs(dx) / hw;
        if (wv <= 0.0) continue;
        float yt = cc.y - h;
        if (q.y < yt - hs * wv || q.y > cc.y + hs * wv) continue;
        float hn = h / hmax;
        vec3 c = pal5(hn * 0.7 + cc.x / W * 0.25 + uClock * 0.02);
        vec3 shade;
        float edge;
        if (q.y <= yt + hs * wv) {
            shade = mix(c, vec3(1.0), 0.15) * 1.05;
            edge = min(wv * hs, min(q.y - (yt - hs * wv), (yt + hs * wv) - q.y));
        } else {
            shade = c * (dx < 0.0 ? 0.55 : 0.32);
            edge = min(abs(dx), hw - abs(dx));
        }
        col = over(col, shade * 0.72, lv);
        col = add(col, mix(c, vec3(1.0), 0.6), (1.0 - smoothstep(0.0, 0.9, edge)) * 0.35 * lv);
        break;
    }
    return col;
}
