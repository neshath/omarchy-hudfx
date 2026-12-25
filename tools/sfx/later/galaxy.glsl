// Spiral Galaxy: a barred spiral galaxy turns slowly, its arms of stars and glowing dust in theme colours
// winding into a bright core. The core follows the pointer, clicks set off a starburst along the arms,
// holding spins it up and the completed hold flares the core.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 c = uInside > 0.5 ? mix(uSize * 0.5, uCursor, 0.7) : uSize * 0.5 + vec2(sin(uClock * 0.2) * W * 0.1, 0.0);
    col = over(col, deepBg() * 0.75, 0.88 * lv);
    col = add(col, cFg.rgb, starsAt(q, 7.0, 0.1) * 0.5 * lv);
    vec2 d = (q - c) / vec2(1.0, 0.55);
    d = rot(0.35) * d;
    float r = length(d) / (H * 0.9);
    float a = atan(d.y, d.x);
    float spin = uClock * (0.25 + 0.9 * uHold);
    float arm = 0.5 + 0.5 * cos(2.0 * (a - log(r + 0.05) * 2.6 - spin));
    arm = pow(arm, 3.0);
    float dust = fbm(vec2(a * 2.0 - spin, r * 6.0)) ;
    float fall = exp(-r * 1.6);
    vec3 ac = pal5(r * 0.8 + dust * 0.3 + 0.1);
    col = add(col, ac, arm * fall * (0.4 + 0.8 * dust) * 1.1 * lv);
    float sd = hash2(floor(d * 0.7) + floor(spin * 2.0));
    col = add(col, vec3(1.0), step(0.93, sd) * arm * fall * 0.8 * lv);
    float burst = clickFlash(1.2);
    col = add(col, mix(ac, vec3(1.0), 0.5), burst * arm * smoothstep(0.1, 0.0, abs(r - (1.0 - burst) * 1.4)) * lv);
    vec3 core = mix(cAcc.rgb, vec3(1.0), 0.6);
    col = add(col, core, glowR(length(d), H * (0.1 + 0.08 * doneFlash(1.0) * 3.0)) * 1.2 * lv);
    return col;
}
