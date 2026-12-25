// Truchet: a maze of glowing quarter-circle tubes with light flowing through it in dashes, tinted across
// the theme palette. Tiles keep flipping, so the paths reroute while you watch; tiles near the pointer
// flip faster, holding fills the tubes with accent light left to right and the completed hold surges
// the flow.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg(), 0.8 * lv);
    float cs = max(9.0, floor(H / 3.0));
    vec2 cell = floor(q / cs);
    vec2 f = q / cs - cell;
    vec2 tc = (cell + 0.5) * cs;
    float near = exp(-dot(tc - fc, tc - fc) / (H * H * 1.5)) * uInside;
    float rate = 0.35 + 1.5 * near;
    float flip = step(0.5, hash2(cell + uSeed + floor(uClock * rate + hash2(cell * 3.1) * 4.0) * 0.731));
    float par = mod(cell.x + cell.y, 2.0);
    if (flip > 0.5) f.x = 1.0 - f.x;
    float da = abs(length(f) - 0.5), db = abs(length(f - 1.0) - 0.5);
    float d = min(da, db) * cs;
    vec2 g = da < db ? f : 1.0 - f;
    float t = atan(g.y, g.x) / 1.5708;
    float dir = (par > 0.5 ? 1.0 : -1.0) * (flip > 0.5 ? -1.0 : 1.0) * (da < db ? 1.0 : -1.0);
    float dash = smoothstep(0.6, 0.9, fract(t * 1.0 * dir + uClock * (0.9 + 2.0 * uHold + 2.0 * doneFlash(1.0)) + (cell.x + cell.y) * 0.5));
    float hc = hcov(q);
    vec3 c = mix(pal5(q.x / W * 0.6 + q.y / H * 0.2 + uClock * 0.04), cAcc.rgb, hc);
    float tube = 1.0 - smoothstep(cs * 0.06, cs * 0.06 + 1.0, d);
    col = add(col, c, glowR(d, cs * 0.12) * 0.25 * lv);
    col = add(col, c * (0.35 + 0.65 * hc), tube * lv);
    col = add(col, mix(c, vec3(1.0), 0.5), tube * dash * lv);
    return col;
}
