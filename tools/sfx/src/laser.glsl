// Laser Show: laser beams fan out from an emitter and sweep through drifting haze in theme colours,
// splitting and scanning in sync, with bright hits where they strike the far edge. The pointer aims the
// fan, clicks strobe the beams, holding adds beams and turns them accent left to right and the completed
// hold fires a full-colour burst.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.75, 0.88 * lv);
    vec2 em = vec2(uInside > 0.5 ? uCursor.x : W * (0.5 + 0.3 * sin(uClock * 0.4)), H + 2.0);
    float haze = 0.35 + 0.65 * fbm(q * 0.04 + vec2(uClock * 0.15, -uClock * 0.05));
    float strobe = clickFlash(0.5) > 0.0 ? step(0.5, fract(uClock * 18.0)) : 1.0;
    float nb = 7.0 + floor(uHold * 6.0);
    float spread = 0.16 + 0.1 * sin(uClock * 0.8) + 0.1 * doneFlash(1.0);
    float sweep = sin(uClock * 0.7) * 0.4;
    vec2 d = q - em;
    for (int i = 0; i < 13; i++) {
        float fi = float(i);
        if (fi >= nb) break;
        float ang = -1.5708 + sweep + (fi - (nb - 1.0) * 0.5) * spread;
        vec2 dir = vec2(cos(ang), sin(ang));
        float along = dot(d, dir);
        float perp = abs(d.x * dir.y - d.y * dir.x);
        vec3 c = mix(pal5(fi / nb + uClock * 0.05), cAcc.rgb, holdOf(uHold, q.x, W, 0.5, 0.05));
        float beam = step(0.0, along) * ((1.0 - smoothstep(0.3, 1.0, perp)) + glowR(perp, 2.5) * 0.35);
        col = add(col, c, beam * (0.35 + 0.8 * haze) * strobe * lv);
        float tx = em.x + dir.x * (em.y / max(-dir.y, 0.05));
        col = add(col, mix(c, vec3(1.0), 0.5), glowR(length(q - vec2(tx, 0.0)), 2.5) * strobe * lv);
    }
    col = add(col, vec3(1.0), glowR(length(q - em), 4.0) * lv);
    return col;
}
