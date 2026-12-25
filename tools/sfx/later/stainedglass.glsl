// Stained Glass: panes of coloured glass in the theme palette, held in dark leading, glow as light pours
// through them, the panes slowly shifting shape while the light moves. The light follows the pointer,
// clicks ring a shimmer through the panes, holding lights them accent left to right and the completed
// hold floods every pane.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    float cs = H * 0.45;
    vec2 p = q / cs;
    vec2 ip = floor(p), fp = fract(p);
    float d1 = 9.0, d2 = 9.0;
    vec2 cid = vec2(0.0);
    for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
        vec2 g = vec2(float(x), float(y));
        vec2 o = vec2(hash2(ip + g), hash2(ip + g + 17.0));
        o = 0.5 + 0.38 * sin(uClock * 0.4 + 6.2832 * o);
        float d = length(g + o - fp);
        if (d < d1) { d2 = d1; d1 = d; cid = ip + g; }
        else if (d < d2) d2 = d;
    }
    float edge = (d2 - d1) * cs;
    float h = hash2(cid * 1.31);
    vec2 cc = (cid + 0.5) * cs;
    vec2 L = lightPos();
    float li = 0.25 + 0.65 * exp(-length(q - L) / (W * 0.45));
    float hc = holdOf(uHold, cc.x, W, 0.5, 0.05);
    float shim = uK0.w > 0.5 ? exp(-pow((length(cc - uK0.xy) - uK0.z * W) / (H * 0.6), 2.0)) * (1.0 - min(uK0.z, 1.0)) : 0.0;
    vec3 gc = mix(pal5(h), cAcc.rgb, hc * 0.8);
    float tex = 0.85 + 0.3 * vnoise(q * 0.35 + h * 30.0);
    col = over(col, gc * li * tex * (1.0 + shim + doneFlash(1.0)), (0.85) * lv);
    col = add(col, mix(gc, vec3(1.0), 0.6), smoothstep(0.35, 0.0, d1) * 0.25 * li * lv);
    float lead = 1.0 - smoothstep(1.0, 2.2, edge);
    col = over(col, cBg.rgb * 0.4, lead * lv);
    col = add(col, cFg.rgb, glowR(abs(edge - 2.2), 0.4) * 0.12 * lv);
    return col;
}
