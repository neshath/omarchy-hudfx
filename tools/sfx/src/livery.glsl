// Livery: glossy race paint in the theme accent. A horizon reflection and a softbox slide across the clear
// coat with the pointer and metallic flake glitters under it. Holding sprays on twin white stripes and
// pinstripes left to right, with overspray at the leading edge.
float band(float y, float a, float b) { return aastep(a, y) * (1.0 - aastep(b, y)); }
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    vec2 fc = focus();
    vec3 paint = mix(cAcc.rgb, cBlu.rgb, 0.25) * (0.42 + 0.12 * (1.0 - q.y / H));
    float hc = hcov(q);
    float spray = hc * step(0.25, hash2(floor(q * 0.9) + floor(uClock * 20.0)) + hc * 0.8);
    float st = band(q.y, H * 0.1, H * 0.27) + band(q.y, H * 0.73, H * 0.9);
    float pin = band(q.y, H * 0.31, H * 0.31 + 1.2) + band(q.y, H * 0.69 - 1.2, H * 0.69);
    float W = uSize.x;
    float sk = q.x + (H - q.y) * 0.9 - W * 0.64;
    float side = aastep(0.0, sk);
    paint = mix(paint, vec3(0.035, 0.035, 0.045) + mix(cAcc.rgb, vec3(0.3), 0.6) * 0.05 * (1.0 - q.y / H), side);
    paint = mix(paint, mix(cRed.rgb, vec3(1.0), 0.1), 1.0 - smoothstep(0.6, 1.4, abs(sk - 2.5)));
    vec2 rc = vec2(W - H * 0.85, H * 0.5);
    float rr = H * 0.34;
    float rd = length(q - rc);
    float big = step(44.0, H);   // the race-number roundel only on tiles, never under a button label
    paint = mix(paint, vec3(0.94), (1.0 - smoothstep(rr - 0.7, rr + 0.7, rd)) * big);
    vec2 gs = vec2(max(1.0, floor(rr * 0.22)));
    vec2 go = rc - vec2(gs.x * 3.5, gs.y * 2.5);
    float num = max(glyIn(q, DIG[0], go, gs), glyIn(q, DIG[5], go + vec2(gs.x * 4.0, 0.0), gs));
    paint = mix(paint, vec3(0.05), num * (1.0 - smoothstep(rr - 1.5, rr, rd)) * big);
    vec3 c = mix(paint, vec3(0.93), st * min(spray, 1.0));
    c = mix(c, mix(cRed.rgb, vec3(1.0), 0.15), pin * min(spray, 1.0));
    float hy = H * 0.45 + (fc.y - H * 0.5) * 0.4 + sin(q.x * 0.02 + uClock * 0.3) * 1.2;
    float sky = smoothstep(hy + 1.0, hy - H * 0.35, q.y);
    c += vec3(0.75, 0.82, 1.0) * sky * 0.2;
    c += vec3(1.0) * (1.0 - smoothstep(0.0, 1.4, abs(q.y - hy))) * 0.22;
    c += vec3(1.0) * exp(-pow((q.x - fc.x) / (H * 0.55), 2.0)) * 0.24 * smoothstep(H, 0.0, q.y);
    float hh = hash2(floor(q) + uSeed);
    float flake = step(0.93, hh) * pow(max(0.0, sin(hh * 60.0 + fc.x * 0.06 + fc.y * 0.09)), 10.0);
    c += mix(vec3(1.0), cAcc.rgb, 0.3) * flake * 0.9;
    col = over(col, c, lv * 0.96);
    col = add(col, vec3(1.0), (1.0 - smoothstep(0.0, 1.2, q.y)) * 0.3 * lv);
    return col;
}
