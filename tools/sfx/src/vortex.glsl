// Vortex: a galaxy of dots spirals around the pointer, its logarithmic arms turning while the inner
// rings orbit faster than the outer ones, coloured through the theme palette by radius. Holding winds
// it tighter and faster, clicks shock it and the completed hold flings it outward.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 c = uInside > 0.5 ? uCursor : vec2(W * (0.5 + 0.3 * sin(uClock * 0.4)), H * 0.5);
    col = over(col, deepBg(), 0.72 * lv);
    vec2 d = (q - c) * (1.0 + 0.5 * uHold) / (1.0 + 0.6 * doneFlash(1.2));
    float r = length(d);
    float ring = floor(r / 5.0);
    float om = (1.3 + 2.5 * uHold) / (1.0 + ring * 0.12);
    vec2 p = rot(uClock * om) * d;
    float ang = atan(p.y, p.x);
    float arm = pow(0.5 + 0.5 * cos(2.0 * ang + log(r + 1.0) * 3.2), 3.0);
    vec2 g = fract(p / 5.0) - 0.5;
    float dt = dotR(length(g) * 5.0, 0.8 + 0.5 * arm);
    vec3 pc = pal5(r / (H * 2.5) + arm * 0.15 - uClock * 0.04);
    col = add(col, pc, dt * (0.18 + 1.1 * arm) * lv);
    col = add(col, pc, arm * glowR(r - H * 0.1, H * 0.9) * 0.14 * lv);
    col = add(col, mix(cAcc.rgb, vec3(1.0), 0.5), glowR(r, H * 0.12) * 0.9 * lv);
    col = add(col, cAcc.rgb, kick(q, H, 0.8) * 0.3 * lv);
    return col;
}
