// Mirror Ball: a faceted mirror ball spins at the top of the control, throwing a field of theme-coloured
// light spots that sweep across everything. The pointer moves the ball, clicks flash every facet, holding
// spins it faster and fills the room with accent spots left to right and the completed hold strobes.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.7, 0.88 * lv);
    float bx = uInside > 0.5 ? uCursor.x : W * (0.5 + 0.25 * sin(uClock * 0.3));
    float R = H * 0.3;
    vec2 bc = vec2(bx, R * 0.6);
    float spin = uClock * (0.5 + 1.5 * uHold);
    vec2 u = vec2((q.x - bx) / H * 2.5 + spin * 3.0, q.y / H * 3.0 + sin((q.x - bx) / W * 3.0) * 0.3);
    vec2 ci = floor(u);
    vec2 sp = ci + 0.25 + 0.5 * vec2(hash2(ci + uSeed), hash2(ci + 5.0));
    float h = hash2(ci * 1.3);
    float spot = dotR(length((u - sp) * H / 3.0), 1.2 + 1.3 * h) * step(0.25, h);
    float hc = hcov(q);
    vec3 sc = mix(pal5(h * 1.3), cAcc.rgb, hc);
    float strobe = uDone < 1.5 ? step(0.5, fract(uClock * 12.0)) : 1.0;
    col = add(col, sc, spot * (0.5 + 0.6 * sin(uClock * 3.0 + h * 20.0) * 0.5 + 0.4 * hc) * strobe * lv);
    col = add(col, sc, glowR(length((u - sp) * H / 3.0), 4.0) * step(0.25, h) * 0.12 * lv);
    vec2 p = (q - bc) / R;
    float pr = length(p);
    if (pr < 1.0) {
        float z = sqrt(1.0 - pr * pr);
        vec2 f = vec2(atan(p.x, z) * 3.0 + spin * 4.0, asin(clamp(p.y, -1.0, 1.0)) * 3.0);
        vec2 fi = floor(f * 2.0);
        float fb = hash2(fi + floor(spin * 6.0));
        vec3 fcol = mix(vec3(0.5), pal5(fb), 0.5) * (0.35 + 0.65 * z) + vec3(1.0) * step(0.9, fb) * 0.8 + vec3(1.0) * clickFlash(0.6);
        vec2 gl = abs(fract(f * 2.0) - 0.5);
        fcol *= 0.6 + 0.4 * smoothstep(0.42, 0.38, max(gl.x, gl.y));
        col = over(col, fcol, (1.0 - smoothstep(0.95, 1.0, pr)) * lv);
    }
    col = add(col, cFg.rgb, (1.0 - smoothstep(0.3, 0.8, abs(q.x - bx))) * step(q.y, bc.y - R) * 0.4 * lv);
    return col;
}
