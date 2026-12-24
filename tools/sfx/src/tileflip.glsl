// Tile Flip: a grid of square tiles flips over in rolling waves, each tile turning in 3D to show its other
// face in the next theme colour, so colour sweeps across in ripples. Waves start from the pointer, clicks
// flip a ring of tiles, holding flips them to accent left to right and the completed hold flips the lot.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.7, 0.9 * lv);
    float cs = max(8.0, floor(H / 3.0));
    vec2 ci = floor(q / cs);
    vec2 tc = (ci + 0.5) * cs;
    vec2 f = q / cs - ci - 0.5;
    vec2 src = uInside > 0.5 ? uCursor : vec2(W * (0.5 + 0.5 * sin(uClock * 0.3)), H * 0.5);
    float ph = uClock * 0.6 - length(tc - src) / (W * 0.8);
    float k = floor(ph);
    float u = smoothstep(0.0, 0.35, fract(ph));
    if (uK0.w > 0.5) { float rk = abs(length(tc - uK0.xy) - uK0.z * W * 0.8); u = max(u, step(rk, cs) * (1.0 - min(uK0.z, 1.0))); }
    if (uDone < 1.0) u = smoothstep(0.0, 1.0, uDone - length(tc - uSize * 0.5) / W * 0.6);
    float ang = u * 3.1416;
    float sx = abs(cos(ang));
    float back = step(1.5708, ang);
    float hc = holdOf(uHold, tc.x, W, 0.5, 0.04);
    vec3 c0 = pal5(fract(k * 0.2 + hash2(ci) * 0.1)), c1 = pal5(fract((k + 1.0) * 0.2 + hash2(ci) * 0.1));
    vec3 tcol = mix(mix(c0, c1, back), cAcc.rgb, hc);
    vec2 g = vec2(f.x / max(sx, 0.02), f.y);
    float inside = 1.0 - smoothstep(0.38, 0.44, max(abs(g.x), abs(g.y)));
    float shade = 0.55 + 0.45 * sx;
    col = over(col, tcol * shade * (0.75 + 0.25 * (0.5 - f.y)), inside * 0.62 * lv);
    col = add(col, vec3(1.0), inside * pow(1.0 - sx, 4.0) * 0.4 * lv);
    return col;
}
