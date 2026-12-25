// Cymatics: glowing sand gathers along the still lines of a vibrating plate, the standing-wave pattern
// morphing smoothly from one mode to the next in theme colours. The pointer shifts the pattern's centre,
// clicks shake the sand loose, holding drives higher modes left to right and the completed hold snaps it
// into a bright new figure.
float chladni(vec2 p, float n, float m) {
    return cos(n * 3.1416 * p.x) * cos(m * 3.1416 * p.y) - cos(m * 3.1416 * p.x) * cos(n * 3.1416 * p.y);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 c = uInside > 0.5 ? mix(uSize * 0.5, uCursor, 0.5) : uSize * 0.5;
    vec2 p = (q - c) / H * 1.2;
    float hc = holdOf(uHold, q.x, W, 0.5, 0.05);
    float t = uClock * 0.25 + (uDone < 3.0 ? 1.0 : 0.0);
    float k = floor(t), f = smoothstep(0.6, 1.0, fract(t));
    vec2 m0 = vec2(1.0 + mod(k, 4.0), 2.0 + mod(k * 3.0, 5.0)) + hc * 2.0;
    vec2 m1 = vec2(1.0 + mod(k + 1.0, 4.0), 2.0 + mod((k + 1.0) * 3.0, 5.0)) + hc * 2.0;
    float v = mix(chladni(p, m0.x, m0.y), chladni(p, m1.x, m1.y), f);
    float shake = clickFlash(1.0);
    float grain = hash2(floor(q * 0.9) + floor(uClock * 10.0));
    float line = exp(-abs(v) * (14.0 - 10.0 * shake));
    float sand = line * step(0.35 + 0.3 * shake, grain + line * 0.6);
    col = over(col, deepBg() * 0.75, 0.9 * lv);
    vec3 sc = mix(pal5(length(p) * 0.6 + uClock * 0.04), cAcc.rgb, hc * 0.6);
    col = add(col, sc, (sand * 0.9 + line * 0.35) * (1.0 + doneFlash(1.0)) * lv);
    col = add(col, sc * 0.4, smoothstep(0.6, 1.0, abs(v)) * 0.15 * lv);
    return col;
}
