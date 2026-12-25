// VHS Tracking: a worn tape picture of soft theme-colour bands smeared sideways, chroma bleeding off the
// edges, with a tracking band of snow crawling up the frame. The band follows the pointer and gets
// noisier the faster you move, clicks tear the picture into sliding slices, holding steadies the tape
// under a PLAY marker and the completed hold flashes a clean frame.
vec3 vhsPic(vec2 u) {
    float n = fbm(vec2(u.x * 0.012 - uClock * 0.15, u.y * 0.09));
    return pal5(n * 1.4 + u.y / uSize.y * 0.3 + uClock * 0.02) * (0.3 + 0.7 * smoothstep(0.25, 0.8, n));
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    float steady = clamp(uHold * 1.4, 0.0, 1.0);
    float by = mix(H * (1.1 - fract(uClock * 0.23) * 1.4), uCursor.y, uInside);
    float bw = 2.5 + 4.0 * min(uSpeed / 900.0, 1.0);
    float band = exp(-pow((q.y - by) / bw, 2.0)) * (1.0 - 0.85 * steady);
    float row = floor(q.y / 3.0);
    float tear = 0.0;
    for (int k = 0; k < 3; k++) {
        vec4 kk = k == 0 ? uK0 : (k == 1 ? uK1 : uK2);
        if (kk.w > 0.5 && kk.z < 0.6) tear += (hash1(row + floor(kk.z * 20.0) * 7.0) - 0.5) * 26.0 * (1.0 - kk.z / 0.6);
    }
    float jit = (hash1(row + floor(uClock * 12.0)) - 0.5) * 1.6 * (1.0 - steady) + band * 7.0 * (hash1(row * 3.1 + floor(uClock * 30.0)) - 0.5);
    vec2 u = vec2(q.x + tear + jit, q.y);
    float ch = 1.2 + band * 4.0 + (1.0 - steady) * 1.0;
    vec3 c = vec3(vhsPic(u + vec2(ch, 0.0)).r, vhsPic(u).g, vhsPic(u - vec2(ch, 0.0)).b);
    c *= 0.85 + 0.15 * step(0.5, fract(q.y * 0.5));
    float snow = step(0.55, hash2(floor(q * vec2(0.5, 1.0)) + floor(uClock * 30.0) * 13.0));
    c = mix(c, cFg.rgb * snow, band * 0.85);
    float s = max(1.0, floor(H / 14.0));
    vec2 g = floor((q - vec2(5.0, 4.0)) / s);
    float txt = gly(LET[11], g) + gly(LET[7], g - vec2(4.0, 0.0)) + gly(LET[0], g - vec2(8.0, 0.0)) + gly(G_Y, g - vec2(12.0, 0.0));
    c += mix(cAcc.rgb, vec3(1.0), 0.3) * txt * steady;
    c += mix(cAcc.rgb, vec3(1.0), 0.5) * doneFlash(0.5) * 0.6;
    col = over(col, deepBg(), 0.85 * lv);
    col = add(col, c * 0.85, lv);
    return col;
}
