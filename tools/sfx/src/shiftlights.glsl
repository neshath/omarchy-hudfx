// Shift Lights: a race dash's LED shift strip with a tick scale below. Holding revs through green, amber
// and red to blue; the completed hold strobes the "shift now" flash; a quick pointer flick blips the
// throttle.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    float n = clamp(floor(uSize.x / 13.0), 8.0, 40.0);
    float pitch = uSize.x / n;
    float i = clamp(floor(q.x / pitch), 0.0, n - 1.0);
    float pos = (i + 0.5) / n;
    vec2 cc = vec2((i + 0.5) * pitch, 0.0);
    float ledH = max(3.5, uSize.y * 0.16);
    cc.y = uSize.y * 0.1 + ledH * 0.5 + 1.0;
    float vis = clamp(max(cov(cc) * 1.5, uHold * 10.0), 0.0, 1.0);
    if (vis < 0.002 && lv < 0.002) return col;
    float rev = max(uHold, clamp(uSpeed / 2600.0, 0.0, 0.45) * uInside * uP);
    vec3 c = pos < 0.45 ? cGrn.rgb : (pos < 0.72 ? mix(cYel.rgb, cOra.rgb, 0.35) : (pos < 0.9 ? cRed.rgb : cBlu.rgb));
    
    float on = step(pos, rev + 0.002);
    float strobe = uDone < 1.0 ? step(0.45, fract(uDone * 7.0)) * (1.0 - uHolding) : 0.0;
    vec3 sc = mix(cBlu.rgb, vec3(0.7, 0.8, 1.0), 0.35);
    if (strobe > 0.5) { c = sc; on = 1.0; }
    vec2 p = q - cc;
    float d = sdRound(p, vec2(pitch * 0.36, ledH * 0.5), ledH * 0.5);
    float body = fill(d);
    col = over(col, c * 0.2 + vec3(0.015), body * vis * 0.95);
    col = over(col, c * 0.95 + vec3(0.25) * exp(-dot(p, p) / (ledH * ledH * 0.12)), body * on * vis);
    col = add(col, c, exp(-max(d, 0.0) / 2.6) * (1.0 - body) * on * vis * 0.55);
    col = add(col, vec3(1.0), body * (1.0 - smoothstep(-ledH * 0.5, 0.0, p.y)) * 0.15 * vis);
    // tick scale
    float ty0 = uSize.y * 0.8, ty1 = uSize.y * 0.92;
    float tp = pitch * 0.5;
    float tx = abs(fract(q.x / tp + 0.5) - 0.5) * tp;
    float major = step(0.5, fract(floor(q.x / tp + 0.5) / 4.0 + 0.01) * 4.0 - 3.0 + 0.5);
    float tyTop = mix(ty0 + (ty1 - ty0) * 0.45, ty0, major);
    float tick = (1.0 - smoothstep(0.3, 0.9, tx)) * step(tyTop, q.y) * step(q.y, ty1);
    vec3 tc = q.x / uSize.x > 0.72 ? cRed.rgb : mix(cFg.rgb, vec3(0.5), 0.4);
    col = add(col, tc, tick * lv * 0.55);
    float bar = step(abs(q.y - ty1 - 1.5), 0.9) * step(q.x, rev * uSize.x);
    col = add(col, mix(cAcc.rgb, vec3(1.0), 0.3), bar * lv * 0.9);
    return col;
}
