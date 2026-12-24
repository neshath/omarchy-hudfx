// btop: a braille-dot load graph from a terminal system monitor. Upload rises above the midline in a
// green-amber-red heat ramp and download falls below it in cool tones, scrolling left. Holding drives the
// load up, the pointer is a crosshair column and the completed hold spikes everything.
float load(float x, float k) {
    return vnoise(vec2(x * 0.045, k * 7.3)) * 0.6 + vnoise(vec2(x * 0.16, k * 3.1)) * 0.3 + vnoise(vec2(x * 0.55, k)) * 0.15;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    // braille cells are 2 dots wide and 4 tall with a gap between characters
    vec2 cpx = vec2(6.0, 10.0);
    vec2 ch = floor(q / cpx);
    vec2 inC = q - ch * cpx;
    vec2 dotI = clamp(floor((inC - vec2(0.5, 0.5)) / vec2(2.6, 2.4)), vec2(0.0), vec2(1.0, 3.0));
    vec2 dc = ch * cpx + vec2(0.5, 0.5) + (dotI + 0.5) * vec2(2.6, 2.4);
    float mid = uSize.y * 0.5;
    float off = uClock * 16.0;
    bool up = dc.y < mid;
    float boost = 0.4 + 0.55 * uHold + 0.5 * doneFlash(1.0);
    float v = clamp(load(floor((dc.x + off) / 3.0) * 3.0, up ? 1.0 : 2.0) * boost * 1.35, 0.0, 1.0);
    float hgt = abs(dc.y - mid) / mid;
    float on = step(hgt, v);
    vec3 heat = hgt < 0.5 ? mix(cGrn.rgb, cYel.rgb, hgt * 2.0) : mix(cYel.rgb, cRed.rgb, (hgt - 0.5) * 2.0);
    if (!up) heat = hgt < 0.5 ? mix(cCyn.rgb, cBlu.rgb, hgt * 2.0) : mix(cBlu.rgb, cMag.rgb, (hgt - 0.5) * 2.0);
    float dm = 1.0 - smoothstep(0.55, 1.0, length(q - dc));
    col = add(col, heat, dm * on * lv);
    col = add(col, heat, dm * (1.0 - on) * 0.06 * lv);
    col = add(col, cFg.rgb, (1.0 - smoothstep(0.3, 0.9, abs(q.y - mid))) * 0.15 * lv);
    float chx = (1.0 - smoothstep(0.5, 1.6, abs(dc.x - focus().x))) * uInside;
    col = add(col, vec3(1.0), chx * dm * 0.6 * lv);
    return col;
}
