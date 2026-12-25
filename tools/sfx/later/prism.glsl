// Prism: a white beam strikes a glass prism and fans out into a spectrum made of the theme's own colours,
// pulses of light racing along the rays. The pointer aims the incoming beam, holding widens and
// brightens the fan left to right, clicks flash the prism and the completed hold floods the spectrum.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg(), 0.82 * lv);
    vec2 pc = vec2(min(W * 0.32, H * 2.0), H * 0.5);
    float s = H * 0.36;
    vec2 src = uInside > 0.5 ? vec2(0.0, clamp(uCursor.y, 0.0, H)) : vec2(0.0, H * (0.5 + 0.3 * sin(uClock * 0.8)));
    vec2 hit = pc - vec2(s * 0.3, 0.0);
    col = add(col, vec3(1.0), glowR(sdSegment(q, src, hit), 1.2) * 0.9 * lv);
    vec2 ex = pc + vec2(s * 0.35, 0.0);
    float base = (src.y - H * 0.5) / H * -0.35;
    float spread = 0.07 + 0.05 * uHold + 0.04 * doneFlash(1.0);
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        float ang = base + (fi - 2.0) * spread + sin(uClock * 0.9 + fi) * 0.012;
        vec2 dir = vec2(cos(ang), sin(ang));
        vec2 v = q - ex;
        float along = dot(v, dir);
        float perp = abs(v.x * dir.y - v.y * dir.x);
        float w = 0.8 + along * 0.035;
        float pulse = 0.75 + 0.5 * pow(0.5 + 0.5 * sin(along * 0.18 - uClock * 7.0 - fi), 6.0);
        float hc = holdOf(uHold, q.x, W, 0.5, 0.05);
        vec3 rc = pal5(fi / 5.0);
        float ray = step(0.0, along) * (glowR(perp - w, w * 1.5) * 0.5 + (1.0 - smoothstep(w - 0.5, w + 0.5, perp)));
        col = add(col, rc, ray * pulse * (0.55 + 0.7 * hc + doneFlash(1.0)) * lv);
    }
    vec2 tp = rot(sin(uClock * 0.6) * 0.12) * (q - pc);
    float tri = max(abs(tp.x) * 0.866 + tp.y * 0.5, -tp.y) - s * 0.5;
    col = over(col, mix(cBg.rgb, cFg.rgb, 0.12), fill(tri) * 0.7 * lv);
    col = add(col, mix(cFg.rgb, vec3(1.0), 0.5), (1.0 - smoothstep(0.3, 1.1, abs(tri))) * (0.7 + clickFlash(0.6)) * lv);
    col = add(col, pal5(tp.y / s + uClock * 0.2), fill(tri) * 0.15 * lv);
    return col;
}
