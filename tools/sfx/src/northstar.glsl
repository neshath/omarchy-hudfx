// North Star: a bright star with long diffraction rays rides the pointer; hold carries it across the
// control left to right on a trail of glitter; a click flares it.
float rays(vec2 d, float len, float w) {
    float hx = exp(-abs(d.y) / w) * exp(-abs(d.x) / len);
    float hy = exp(-abs(d.x) / w) * exp(-abs(d.y) / len);
    vec2 r = rot(0.7854) * d;
    float dg = (exp(-abs(r.y) / w) * exp(-abs(r.x) / (len * 0.4)) + exp(-abs(r.x) / w) * exp(-abs(r.y) / (len * 0.4))) * 0.5;
    return hx + hy + dg;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = max(uP, uHold);
    if (lv < 0.002 && uK0.w < 0.5) return col;
    vec2 c = uHold > 0.0 ? vec2(uHold * uSize.x, uSize.y * 0.5) : focus();
    float fl = clickFlash(0.6) + doneFlash(0.7);
    vec2 d = q - c;
    float tw = 0.85 + 0.15 * sin(uClock * 7.0);
    float core = exp(-length(d) / (2.2 + 2.0 * fl));
    float r = rays(d, uSize.y * (0.6 + 1.5 * fl) * tw, 0.8);
    vec3 starC = mix(vec3(1.0, 0.97, 0.85), cYel.rgb, 0.25);
    col = add(col, mix(cBlu.rgb, cBg.rgb, 0.3), 0.3 * lv * (1.0 - smoothstep(0.0, uSize.y * 1.2, length(d))));
    col = add(col, starC, (core * 1.6 + r * 0.9) * (min(1.0, lv * 1.6) + fl));
    // glitter trail behind a held star
    if (uHold > 0.0 && q.x < c.x) {
        vec2 cid = floor(q / 5.0);
        vec2 gp = (cid + 0.2 + 0.6 * vec2(hash2(cid), hash2(cid + 3.0))) * 5.0;
        float tw2 = 0.5 + 0.5 * sin(uClock * 9.0 + hash2(cid) * 30.0);
        float dist = (c.x - q.x) / uSize.x;
        float dotv = 1.0 - smoothstep(0.2, 0.9, length(q - gp));
        col = add(col, starC, step(0.72, hash2(cid * 1.3)) * dotv * tw2 * exp(-dist * 3.0) * (1.0 - smoothstep(0.0, uSize.y * 0.55, abs(q.y - c.y))));
    }
    return col;
}
