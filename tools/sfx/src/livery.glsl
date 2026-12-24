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
    vec3 c = mix(paint, vec3(0.93), st * min(spray, 1.0));
    c = mix(c, mix(cRed.rgb, vec3(1.0), 0.15), pin * min(spray, 1.0));
    float hy = H * 0.45 + (fc.y - H * 0.5) * 0.4 + sin(q.x * 0.02 + uClock * 0.3) * 1.2;
    float sky = smoothstep(hy + 1.0, hy - H * 0.35, q.y);
    c += vec3(0.75, 0.82, 1.0) * sky * 0.14;
    c += vec3(1.0) * (1.0 - smoothstep(0.0, 1.4, abs(q.y - hy))) * 0.22;
    c += vec3(1.0) * exp(-pow((q.x - fc.x) / (H * 0.55), 2.0)) * 0.16 * smoothstep(H, 0.0, q.y);
    float hh = hash2(floor(q) + uSeed);
    float flake = step(0.93, hh) * pow(max(0.0, sin(hh * 60.0 + fc.x * 0.06 + fc.y * 0.09)), 10.0);
    c += mix(vec3(1.0), cAcc.rgb, 0.3) * flake * 0.9;
    col = over(col, c, lv * 0.96);
    col = add(col, vec3(1.0), (1.0 - smoothstep(0.0, 1.2, q.y)) * 0.3 * lv);
    return col;
}
