// Dance Floor: a grid of light-up floor tiles pulses to a beat in theme colours, its pattern changing
// every few bars between sweeps, rings and checkers. Tiles ripple outward from the pointer, clicks drop a
// burst of colour, holding floods the floor with accent left to right and the completed hold flashes
// every tile.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg() * 0.7, 0.9 * lv);
    float cs = max(7.0, floor(H / 4.0));
    vec2 ci = floor(q / cs);
    vec2 tc = (ci + 0.5) * cs;
    vec2 f = q / cs - ci;
    float bt = uClock * 2.1;
    float beat = pow(1.0 - fract(bt), 2.0);
    float mode = mod(floor(bt / 8.0), 3.0);
    float on;
    if (mode < 1.0) on = step(0.5, fract((ci.x + ci.y) * 0.25 - bt * 0.5));
    else if (mode < 2.0) on = step(0.5, fract(length(tc - uSize * 0.5) / (cs * 3.0) - bt * 0.5));
    else on = mod(ci.x + ci.y + floor(bt), 2.0);
    float rp = exp(-pow((length(tc - fc) - fract(uClock * 1.2) * W * 0.5) / cs, 2.0)) * uInside;
    float kk = kick(tc, H * 1.5, 0.8);
    float hc = holdOf(uHold, tc.x, W, 0.5, 0.04);
    float lit = clamp(on * (0.35 + 0.65 * beat) + rp + kk + hc + doneFlash(0.8), 0.0, 1.3);
    vec3 c = mix(pal5(hash2(ci + floor(bt / 8.0)) * 0.999 + 0.0), cAcc.rgb, hc);
    vec2 e = abs(f - 0.5);
    float tile = 1.0 - smoothstep(0.42, 0.46, max(e.x, e.y));
    col = add(col, c * 0.08, tile * lv);
    col = add(col, c, tile * lit * (0.55 + 0.45 * (1.0 - length(e) * 1.4)) * lv);
    col = add(col, c, glowR(max(e.x, e.y) * cs - cs * 0.46, 1.5) * lit * 0.3 * lv);
    return col;
}
