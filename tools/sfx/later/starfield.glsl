// Warp Starfield: stars stream out of a vanishing point toward you in four depths, stretching into streaks
// as they pass. The vanishing point follows the pointer, clicks punch a short jump to light speed, holding
// spools the drive up until the stars become long streaks, and the completed hold flashes through.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    col = over(col, deepBg() * 0.8, 0.9 * lv);
    vec2 vc = mix(uSize * 0.5, uCursor, 0.6 * uInside);
    float boost = uHold + clickFlash(0.7) + 1.5 * doneFlash(0.9);
    float spd = 0.12 + 0.9 * boost;
    float streak = 0.03 + 0.45 * boost;
    vec2 p = (q - vc) / H;
    vec3 cc = vec3(0.0);
    for (int L = 0; L < 4; L++) {
        float fl = float(L);
        float z = fract(uClock * spd + fl * 0.25);
        float sc = mix(10.0, 0.7, z);
        vec2 ci = floor(p * sc + 0.5);
        if (hash2(ci * 1.7 + fl * 5.0) > 0.5) continue;
        vec2 star = ci + (vec2(hash2(ci + fl * 7.3), hash2(ci + fl * 3.9 + 11.0)) - 0.5) * 0.8;
        vec2 sq = star / sc;
        vec2 dir = normalize(sq + 1e-4);
        float len = streak * z * (0.3 + length(sq));
        float dd = sdSegment(p, sq, sq - dir * len) * H;
        float b = z * z * smoothstep(1.0, 0.85, z);
        cc += mix(cFg.rgb, pal5(hash2(ci + fl)), 0.6) * b * (dotR(dd, 0.5 + z * 1.1) + glowR(dd, 1.3) * 0.45) * 1.4;
    }
    col = add(col, cc, lv);
    col = add(col, cAcc.rgb, hcov(q) * 0.08 * lv);
    col = add(col, mix(cAcc.rgb, vec3(1.0), 0.4), doneFlash(0.35) * 0.6 * lv);
    return col;
}
