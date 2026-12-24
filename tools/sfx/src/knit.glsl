// Winter Knit: the control knits itself stitch by stitch from the entry point, red and cream rows with a
// fair-isle snowflake band; hold knits the rows across left to right; a click sends a pulse through the wool.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    vec2 cs = vec2(7.0, 6.0);
    vec2 cid = floor(q / cs), f = (q - cid * cs) / cs;
    vec2 cc = (cid + 0.5) * cs;
    float g = max(coverOf(cc, uEntry, uP, max(uM, 1.0), hash2(cid + uSeed), 0.12, 0.2), holdOf(uHold, cc.x, uSize.x, hash2(cid), 0.05));
    if (g < 0.01) { col = add(col, cAcc.rgb, rings(q, 0.7, 120.0, 4.0) * 0.4); return col; }
    float rowsN = floor(uSize.y / cs.y);
    float r = cid.y;
    float band = abs(r - floor(rowsN * 0.5));
    // fair-isle motif in the middle rows: a diamond flake every 8 stitches
    float mx = abs(mod(cid.x, 8.0) - 4.0), my = band;
    bool motif = band <= 2.0 && (mx + my <= 3.0) && mod(mx + my, 2.0) < 1.0;
    vec3 red = mix(cRed.rgb, vec3(0.6, 0.1, 0.12), 0.35), cream = vec3(0.95, 0.91, 0.84);
    vec3 yarn = (band <= 2.0) ? (motif ? cream : red) : (mod(r, 6.0) < 1.0 ? cream : red);
    // a V stitch: two slanted loops
    float v1 = sdSegment(f, vec2(0.12, 0.15), vec2(0.5, 0.85));
    float v2 = sdSegment(f, vec2(0.88, 0.15), vec2(0.5, 0.85));
    float st = min(v1, v2);
    float loopA = 1.0 - smoothstep(0.16, 0.3, st);
    float shade = 0.65 + 0.35 * (1.0 - smoothstep(0.0, 0.3, st));
    float pulse = rings(cc, 0.7, 120.0, 6.0);
    float pop = eout(g);
    col = over(col, yarn * 0.45, pop * 0.9);
    col = over(col, yarn * shade + pulse * 0.3, loopA * pop);
    return col;
}
