// Radar: a phosphor sweep circles the pointer, leaving a fading wake and lighting blips; a click pings a
// ring; hold scans the control left to right.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    vec3 ph = mix(cGrn.rgb, cCyn.rgb, 0.3);
    vec2 c = focus();
    vec2 d = q - c;
    float r = length(d);
    float ang = atan(d.y, d.x);
    float sweep = mod(uClock * 3.0, 6.2832) - 3.1416;
    float behind = mod(sweep - ang, 6.2832);               // radians behind the beam
    float wake = exp(-behind * 2.2);
    float beam = exp(-behind * 30.0);
    float rings_ = 1.0 - smoothstep(0.3, 1.0, abs(fract(r / 14.0 + 0.5) - 0.5) * 14.0);
    col = over(col, cBg.rgb * 0.5 + ph * 0.06, 0.5 * lv);
    col = add(col, ph, (wake * 0.9 + beam * 1.5) * lv);
    col = add(col, ph, rings_ * 0.38 * lv);
    float cross_ = (1.0 - smoothstep(0.2, 0.9, abs(d.x))) + (1.0 - smoothstep(0.2, 0.9, abs(d.y)));
    col = add(col, ph, min(cross_, 1.0) * 0.22 * lv);
    col = add(col, ph, exp(-r / 3.0) * 0.8 * lv);
    // blips: random points that glow as the beam passes
    vec2 cid = floor(q / 16.0);
    vec2 bp = (cid + 0.2 + 0.6 * vec2(hash2(cid + uSeed), hash2(cid + 4.0))) * 16.0;
    if (hash2(cid * 1.7) > 0.7) {
        vec2 bd = bp - c;
        float bb = mod(sweep - atan(bd.y, bd.x), 6.2832);
        col = add(col, vec3(0.9, 1.0, 0.9), (1.0 - smoothstep(0.8, 2.2, length(q - bp))) * exp(-bb * 1.5) * lv * 1.4);
    }
    col = add(col, ph, rings(q, 0.9, 120.0, 1.5) * 1.2);
    float hc = hcov(q);
    col = over(col, ph * (0.45 + 0.2 * rings_), hc * 0.85);
    return col;
}
