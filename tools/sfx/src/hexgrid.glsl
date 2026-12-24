// Hex Grid: a honeycomb whose cells flip on around the pointer in a ripple; hold fills the cells left to
// right; a click lights a ring of hexes.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float R = 8.0;
    vec2 s = vec2(1.7320508, 1.0);
    vec2 a = mod(q / R, s) - s * 0.5;
    vec2 b = mod(q / R - s * 0.5, s) - s * 0.5;
    vec2 gv = dot(a, a) < dot(b, b) ? a : b;
    vec2 cc = q - gv * R;                                    // cell centre, px
    vec2 h = abs(gv);
    float edge = 0.5 - max(dot(h, normalize(vec2(1.0, 1.7320508))), h.x);   // distance to the hex edge (cell units)
    float cv = coverOf(cc, uEntry, uP, max(uM, 1.0), hash2(floor(cc)), 0.15, 0.2);
    float near = 1.0 - smoothstep(0.0, uSize.y * 2.0, length(cc - focus()));
    float flip = 0.5 + 0.5 * sin(length(cc - focus()) * 0.15 - uClock * 6.0);
    float hc = holdOf(uHold, cc.x, uSize.x, hash2(floor(cc) + 2.0), 0.05);
    float ring = rings(cc, 0.8, 130.0, 9.0);
    float on = clamp(cv * near * (0.25 + 0.5 * flip) + hc * 0.85 + ring, 0.0, 0.95);
    vec3 tone = mix(cAcc.rgb, cCyn.rgb, flip * near);
    float inner = smoothstep(0.03, 0.1, edge);
    col = over(col, tone, on * inner);
    col = over(col, mix(cAcc.rgb, vec3(1.0), 0.25), (1.0 - smoothstep(0.0, 0.07, edge)) * lvl(q) * 0.7);
    return col;
}
