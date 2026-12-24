// Leather: black pebble-grain leather with an embossed seam inset from the edge and saddle stitching
// along it. The grain catches a soft sheen from the pointer; holding runs a red thread around the seam and
// the completed hold makes the stitching glint.
vec2 peb(vec2 q) {
    vec2 g = q / 4.5, gi = floor(g);
    float d1 = 9.0, d2 = 9.0;
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
        vec2 c = gi + vec2(float(i), float(j));
        vec2 pt = c + vec2(hash2(c), hash2(c * 1.7 + 3.0)) * 0.8 + 0.1;
        float d = length(g - pt);
        if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) d2 = d;
    }
    return vec2(d1, d2 - d1);
}
float perim(vec2 p, vec2 hs) {
    if (abs(p.x) / hs.x > abs(p.y) / hs.y) return p.x > 0.0 ? 2.0 * hs.x + (p.y + hs.y) : 4.0 * hs.x + 2.0 * hs.y + (hs.y - p.y);
    return p.y < 0.0 ? p.x + hs.x : 2.0 * hs.x + 2.0 * hs.y + (hs.x - p.x);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    vec2 pb = peb(q);
    float hgt = smoothstep(0.0, 0.35, pb.y);
    float hx = smoothstep(0.0, 0.35, peb(q + vec2(1.0, 0.0)).y) - hgt;
    float hy = smoothstep(0.0, 0.35, peb(q + vec2(0.0, 1.0)).y) - hgt;
    vec3 n = normalize(vec3(-hx * 1.2, -hy * 1.2, 1.0));
    vec3 L = lightAt(q);
    vec3 c = vec3(0.085, 0.078, 0.072) * (0.7 + 0.5 * hgt);
    c += vec3(0.9, 0.85, 0.8) * specOf(n, L, 10.0) * 0.3 + vec3(1.0) * specOf(n, L, 45.0) * 0.12;
    c *= 0.85 + 0.3 * smoothstep(1.5, 0.0, length(q - focus()) / uSize.y);
    vec2 cc = uSize * 0.5, p = q - cc;
    float ins = min(5.0, uSize.y * 0.18);
    vec2 hs = cc - ins;
    float d = sdRound(p, hs, 3.0);
    c *= 1.0 - (1.0 - smoothstep(0.2, 1.0, abs(d))) * 0.6;
    c += vec3(1.0) * (1.0 - smoothstep(0.0, 1.0, abs(d + 1.4))) * 0.05;
    float ds = sdRound(p, hs - 2.5, 2.0);
    float P = 4.0 * (hs.x + hs.y);
    float s = perim(p, hs - 2.5);
    float sf = fract(s / 5.0);
    float stitch = (1.0 - smoothstep(0.5, 1.0, abs(ds))) * smoothstep(0.08, 0.18, sf) * (1.0 - smoothstep(0.62, 0.72, sf));
    float hole = (1.0 - smoothstep(0.5, 1.0, length(vec2(min(sf, 1.0 - sf) * 5.0 - 0.3, ds)))) ;
    float sewn = max(step(s, uHold * P * 1.02), step(uDone, 2.5) * (1.0 - uHolding));
    vec3 thread = mix(mix(cFg.rgb, vec3(0.6), 0.4) * 0.55, mix(vec3(0.85, 0.12, 0.1), cRed.rgb, 0.35), sewn);
    float glint = doneFlash(0.9) * 0.6;
    c = mix(c, vec3(0.0), hole * 0.5);
    c = mix(c, thread * (0.8 + 0.4 * (1.0 - abs(ds))) + glint, stitch);
    col = over(col, c, lv * 0.97);
    return col;
}
