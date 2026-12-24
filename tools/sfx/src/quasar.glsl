// Quasar: a blazing core spins twin jets that sweep round like a lighthouse through glowing haze, knots of
// light racing out along them, ringed by a warped disk in theme colours. The pointer swings the jets
// toward it, clicks fire a pulse up both jets, holding spins it faster and the completed hold flares it.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 c = vec2(W * 0.5, H * 0.5) + (focus() - uSize * 0.5) * 0.25 * uInside;
    col = over(col, deepBg() * 0.8, 0.85 * lv);
    col = add(col, cFg.rgb, starsAt(q, 7.0, 0.1) * 0.5 * lv);
    vec2 d = q - c;
    float r = length(d);
    float a = uClock * (0.9 + 3.0 * uHold);
    vec2 tp = uCursor - c;
    if (uInside > 0.5) a = mix(a, atan(tp.y, tp.x), 0.75);
    vec2 dir = vec2(cos(a), sin(a));
    float along = dot(d, dir), perp = abs(d.x * dir.y - d.y * dir.x);
    float haze = 0.55 + 0.45 * fbm(q * 0.05 + vec2(uClock * 0.2, 0.0));
    float w = 0.8 + abs(along) * 0.12;
    float knots = 0.6 + 0.6 * pow(0.5 + 0.5 * sin(abs(along) * 0.25 - uClock * 9.0), 4.0);
    float pulse = uK0.w > 0.5 ? exp(-pow((abs(along) - uK0.z * W) / 6.0, 2.0)) * (1.0 - uK0.z) * 2.0 : 0.0;
    float jet = (glowR(perp - w * 0.3, w) * 0.6 + (1.0 - smoothstep(w * 0.2, w * 0.5, perp))) * exp(-abs(along) / (W * 0.45));
    vec3 jc = mix(pal5(0.1 + abs(along) / W * 0.6), vec3(1.0), 0.25);
    col = add(col, jc, jet * (knots + pulse) * haze * lv);
    col = add(col, jc, glowR(perp, H * 0.4) * exp(-abs(along) / (W * 0.3)) * 0.15 * haze * lv);
    vec2 e = rot(-a) * d;
    float re = length(e * vec2(1.0, 2.6));
    float ring = (1.0 - smoothstep(0.5, 1.6, abs(re - H * 0.3))) * (0.6 + 0.4 * sin(atan(e.y, e.x) * 3.0 - uClock * 4.0));
    col = add(col, pal5(0.55), ring * 0.8 * lv);
    col = add(col, mix(cAcc.rgb, vec3(1.0), 0.6), glowR(r, H * (0.12 + 0.15 * doneFlash(1.0))) * 1.1 * lv);
    return col;
}
