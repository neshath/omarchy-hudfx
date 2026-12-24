// Laser Scan: a red laser line sweeps up and down the revealed area, lighting a dot grid as it passes;
// a click fires a horizontal scan out from the click; hold fills ruled lines left to right.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    float ph = uClock * 2.6;
    float ly = (0.5 + 0.5 * sin(ph)) * uSize.y;
    float dir = cos(ph) >= 0.0 ? 1.0 : -1.0;            // moving down (+) or up (-)
    float behind = (ly - q.y) * dir;                       // > 0 behind the line
    float line = exp(-abs(q.y - ly) / 0.9);
    float trail = behind > 0.0 ? exp(-behind / 9.0) : 0.0;
    vec3 laser = mix(cRed.rgb, vec3(1.0, 0.4, 0.4), 0.3);
    col = add(col, laser, (line * 1.2 + trail * 0.25) * lv);
    vec2 g = abs(fract(q / 6.0 + 0.5) - 0.5) * 6.0;
    float pt = 1.0 - smoothstep(0.3, 1.1, length(g));
    col = add(col, laser, pt * (0.3 + 1.1 * trail) * lv);
    col = over(col, laser * 0.25, 0.18 * lv);
    // click: horizontal scan from the click point
    for (int i = 0; i < 3; i++) {
        vec4 k = i == 0 ? uK0 : (i == 1 ? uK1 : uK2);
        if (k.w > 0.5 && k.z < 0.7) {
            float reach = k.z * 420.0;
            float on = (1.0 - smoothstep(reach - 2.0, reach, abs(q.x - k.x))) * exp(-abs(q.y - k.y) / 1.0);
            col = add(col, vec3(1.0, 0.6, 0.6), on * (1.0 - k.z / 0.7) * 1.5);
        }
    }
    float hc = hcov(q);
    float ruled = 1.0 - smoothstep(0.3, 1.0, abs(fract(q.y / 3.0) - 0.5) * 3.0);
    col = over(col, laser * (0.7 + 0.3 * ruled), hc * 0.9);
    return col;
}
