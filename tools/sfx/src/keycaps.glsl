// Keycaps: a mechanical keyboard of sculpted caps over per-key RGB. The key under the pointer goes down,
// clicks press a ripple outward, holding runs the rainbow backlight wave left to right through the gaps
// and the completed hold presses every key at once.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float rows = clamp(floor(uSize.y / 16.0), 2.0, 5.0);
    float pitch = uSize.y / rows;
    float r = floor(q.y / pitch);
    float stg = fract(r * 0.37 + 0.2) * pitch;
    float kx = floor((q.x + stg) / pitch);
    vec2 kc = vec2((kx + 0.5) * pitch - stg, (r + 0.5) * pitch);
    vec2 p = q - kc;
    vec2 fc = focus();
    float under = (abs(fc.x - kc.x) < pitch * 0.5 && abs(fc.y - kc.y) < pitch * 0.5) ? uInside : 0.0;
    float press = max(max(under, min(rings(kc, 1.0, 120.0, pitch * 0.9) * 1.2, 1.0)), doneFlash(0.45));
    float hcK = holdOf(uHold, kc.x, uSize.x, 0.5, 0.05);
    vec3 rgb = pal5(kc.x / uSize.x * 0.8 - uClock * 0.35);
    float back = 0.2 + 0.8 * max(hcK, press);
    float hh = pitch * 0.45;
    float dO = sdRound(p, vec2(hh), pitch * 0.12);
    col = add(col, rgb, exp(-max(dO, 0.0) / 2.0) * (1.0 - fill(dO)) * back * 1.3 * lv);
    col = add(col, rgb, fill(dO) * (1.0 - fill(sdRound(p, vec2(hh) - 1.2, pitch * 0.1))) * back * 0.5 * lv);
    float sink = press * pitch * 0.07;
    vec2 tp = p - vec2(0.0, -pitch * 0.07 + sink);
    vec2 th = vec2(hh * 0.74, hh * 0.68);
    float dT = sdRound(tp, th, pitch * 0.14);
    float sp = hash2(vec2(kx, r) + uSeed);
    vec3 capC = sp > 0.9 ? mix(cAcc.rgb, vec3(0.08), 0.35) : (sp > 0.84 ? vec3(0.62, 0.61, 0.58) : vec3(0.12, 0.125, 0.14));
    col = over(col, capC * (0.45 + 0.4 * smoothstep(hh, -hh, p.y)), fill(dO) * lv);
    float dish = length(tp / th);
    vec3 topC = capC * (1.08 - 0.28 * dish * dish) + vec3(0.06) * smoothstep(0.0, -th.y, tp.y);
    col = over(col, topC, fill(dT) * lv);
    col = add(col, vec3(1.0), (1.0 - smoothstep(0.0, 1.0, abs(dT + 0.5))) * smoothstep(0.0, -th.y, tp.y) * 0.12 * lv);
    float gs = max(1.0, floor(pitch * 0.08));
    float lg = glyIn(tp, letterOf(hash2(vec2(kx * 1.7, r * 3.3) + uSeed)), -th + vec2(2.0, 1.5), vec2(gs));
    col = add(col, mix(rgb, vec3(1.0), 0.45), lg * fill(dT) * (0.3 + 0.7 * back) * lv);
    return col;
}
