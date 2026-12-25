// Tunnel: an endless corridor of rounded frames rushing past, receding toward a vanishing point that
// follows the pointer, each frame rimmed in a theme colour. Holding accelerates down the corridor and the
// completed hold flashes through a bright gate.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    vec2 vp = mix(uSize * 0.5, focus(), 0.6 * uInside);
    vec2 d = q - vp;
    vec2 hs = uSize * 0.5;
    vec2 e = abs(d) / hs;
    float k = 6.0;
    float m = pow(pow(e.x, k) + pow(e.y * 1.0, k), 1.0 / k);
    float z = 1.0 / max(m, 0.02);
    float travel = uClock * 1.6 + uHold * uHold * 7.0 + (1.0 - exp(-3.0 * min(uDone, 4.0))) * 4.0;
    float u = log(z) * 3.2 + travel;
    float idx = floor(u);
    float fr = fract(u);
    float w = fwidth(u);
    float rim = 1.0 - smoothstep(0.0, max(w * 1.6, 0.02), min(fr, 1.0 - fr));
    vec3 c = pal5(idx * 0.13 + uSeed * 0.01);
    float fade = smoothstep(0.02, 0.6, m) * (1.0 - smoothstep(1.4, 2.6, m));
    col = add(col, c, rim * fade * lv * 1.1);
    col = add(col, c, exp(-min(fr, 1.0 - fr) / max(w * 6.0, 0.05)) * fade * 0.2 * lv);
    float ang = atan(d.y, d.x);
    float streak = pow(0.5 + 0.5 * sin(ang * 23.0 + hash1(floor(ang * 3.7)) * 6.0), 30.0) * smoothstep(0.3, 1.0, m) * uHold;
    col = add(col, vec3(1.0), streak * 0.4 * lv);
    if (uDone < 0.6) col = add(col, vec3(1.0), (1.0 - smoothstep(0.0, 0.25, abs(m - uDone * 2.5))) * (1.0 - uDone / 0.6) * lv);
    return col;
}
