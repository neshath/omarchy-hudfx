// Cells: living Voronoi cells whose walls glow and whose cells light up around the pointer; a click
// flashes the cell under it; hold fills the cells one by one, left to right.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float S = 20.0;
    vec2 gq = q / S, gi = floor(gq);
    float d1 = 9.0, d2 = 9.0;
    vec2 best = vec2(0.0);
    for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
        vec2 o = vec2(float(x), float(y));
        vec2 id = gi + o;
        vec2 pt = id + 0.5 + 0.35 * vec2(sin(uClock * 0.8 + hash2(id) * 6.28), cos(uClock * 0.7 + hash2(id + 7.0) * 6.28));
        float d = length(gq - pt);
        if (d < d1) { d2 = d1; d1 = d; best = pt; } else if (d < d2) d2 = d;
    }
    vec2 cc = best * S;
    float wall = 1.0 - smoothstep(0.03, 0.09, d2 - d1);
    float cv = cov(cc), lvq = lvl(q);
    float near = 1.0 - smoothstep(S * 0.6, S * 2.6, length(cc - focus()));
    float hc = holdOf(uHold, cc.x, uSize.x, hash2(best), 0.04);
    float flash = 0.0;
    for (int i = 0; i < 3; i++) {
        vec4 k = i == 0 ? uK0 : (i == 1 ? uK1 : uK2);
        if (k.w > 0.5 && k.z < 0.8) flash += (1.0 - smoothstep(S * 0.4, S * 0.9, length(k.xy - cc))) * (1.0 - k.z / 0.8);
    }
    vec3 tone = pal5(hash2(best * 3.1) * 0.6 + 0.1);
    col = over(col, tone, clamp(cv * near * 0.45 + hc * 0.85 + flash, 0.0, 0.95) * (1.0 - wall * 0.6));
    col = over(col, mix(cAcc.rgb, vec3(1.0), 0.2), wall * lvq * 0.8);
    return col;
}
