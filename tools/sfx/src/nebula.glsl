// Nebula: glowing gas clouds in the theme's colours billow and drift through a deep star field, lit from
// within by young stars that pulse. The pointer blows a clearing through the gas, clicks ignite a new
// star, holding condenses the clouds into accent light left to right and the completed hold flashes
// a star being born.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    vec2 d = q - fc;
    float push = exp(-dot(d, d) / (H * H * 0.6)) * uInside;
    vec2 p = q / H + d / H * push * 0.5;
    float n1 = fbm(p * 1.1 + vec2(uClock * 0.08, 0.0));
    float n2 = fbm(p * 2.2 + n1 * 1.6 - vec2(0.0, uClock * 0.06));
    float hc = hcov(q);
    float dens = smoothstep(0.3, 0.85, n2) * (1.0 - push * 0.85) * (1.0 + 0.4 * hc);
    vec3 gas = mix(mix(pal5(n1 * 1.4 + 0.1), pal5(n2 * 1.4 + 0.55), 0.5), cAcc.rgb, hc * 0.6);
    col = over(col, deepBg() * 0.7, 0.85 * lv);
    col = add(col, cFg.rgb, starsAt(q, 6.0, 0.14) * 0.8 * lv);
    col = add(col, gas, dens * 0.75 * lv);
    col = add(col, mix(gas, vec3(1.0), 0.5), pow(dens, 3.0) * 0.5 * lv);
    for (int i = 0; i < 3; i++) {
        float fi = float(i);
        vec2 sp = vec2(W * (0.2 + 0.3 * fi) + sin(uClock * 0.2 + fi) * W * 0.05, H * (0.35 + 0.3 * hash1(fi + uSeed)));
        float pl = 0.7 + 0.3 * sin(uClock * (1.5 + fi) + fi);
        vec2 sd = abs(q - sp);
        col = add(col, vec3(1.0), (glowR(length(q - sp), 2.0) + glowR(sd.x, 0.5) * glowR(sd.y, 5.0) * 0.5 + glowR(sd.y, 0.5) * glowR(sd.x, 7.0) * 0.5) * pl * lv);
    }
    if (uK0.w > 0.5 && uK0.z < 1.5) {
        float f = 1.0 - uK0.z / 1.5;
        vec2 kd = abs(q - uK0.xy);
        col = add(col, mix(pal5(0.7), vec3(1.0), 0.5), (glowR(length(kd), 3.0 + 6.0 * f) + glowR(kd.x, 0.6) * glowR(kd.y, 12.0 * f) + glowR(kd.y, 0.6) * glowR(kd.x, 18.0 * f)) * f * lv);
    }
    col = add(col, vec3(1.0), doneFlash(0.8) * dens * 0.6 * lv);
    return col;
}
