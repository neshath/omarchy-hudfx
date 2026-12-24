// Bauhaus: a grid of tiles, each with a quarter circle, half circle, disc, triangle or arc in red, yellow,
// blue or cream. Tiles turn in crisp eased quarter steps in a wave rolling out from the pointer; holding
// recolours them to the accent left to right and the completed hold turns every tile once more.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float rows = clamp(floor(uSize.y / 15.0), 1.0, 5.0);
    float ts = uSize.y / rows;
    vec2 cell = floor(q / ts);
    vec2 tc = (cell + 0.5) * ts;
    vec2 p = q - tc;
    float h = hash2(cell + uSeed), h2 = hash2(cell * 1.7 + 3.1 + uSeed), h3 = hash2(cell * 2.9 + 7.7);
    float dist = length(tc - focus()) / ts;
    float ph = clamp(uSince * 1.6 - dist * 0.35, 0.0, 2.0) * step(0.5, uInside);
    float dn = uDone < 0.5 ? eio(uDone * 2.0) : 1.0;
    float turns = floor(h * 4.0) + floor(ph) + eio(fract(ph)) + dn;
    p = rot(turns * 1.5708) * p;
    float m = floor(h2 * 5.0);
    float s = ts * 0.5;
    float d;
    if (m < 1.0) d = length(p + s) - ts * 0.92;
    else if (m < 2.0) d = length(p - vec2(0.0, s)) - s;
    else if (m < 3.0) d = length(p) - ts * 0.3;
    else if (m < 4.0) d = (p.x - p.y) * 0.7071;
    else d = abs(length(p + s) - s) - ts * 0.13;
    vec3 bgc = h3 < 0.55 ? vec3(0.05, 0.05, 0.055) : mix(cBg.rgb, cFg.rgb, 0.14);
    float pick = hash2(cell * 3.3 + 1.1);
    vec3 sc = pick < 0.3 ? mix(vec3(0.88, 0.16, 0.1), cRed.rgb, 0.3) : (pick < 0.55 ? mix(vec3(0.97, 0.78, 0.12), cYel.rgb, 0.3) : (pick < 0.8 ? mix(vec3(0.1, 0.3, 0.78), cBlu.rgb, 0.3) : vec3(0.9, 0.87, 0.8)));
    sc = mix(sc, cAcc.rgb, holdOf(uHold, tc.x, uSize.x, 0.5, 0.04) * 0.85);
    vec3 c = mix(bgc, sc, fill(d));
    float edge = max(abs(q.x - tc.x), abs(q.y - tc.y));
    c *= 1.0 - (1.0 - smoothstep(s - 1.0, s - 0.4, edge)) * 0.0 - smoothstep(s - 0.8, s, edge) * 0.6;
    col = over(col, c, lv * 0.96);
    return col;
}
