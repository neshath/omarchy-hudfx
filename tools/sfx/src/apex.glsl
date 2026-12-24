// Apex: a top-down racing corner, asphalt with red-and-white kerbs at the apexes. The ideal line glows red
// into each corner and green out of it, and a car drives the line: it laps on its own while you hover
// and follows the hold when you press.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y, W = uSize.x;
    float k = 6.2832 / max(W * 0.75, 120.0);
    float A = H * 0.22, hw = H * 0.36;
    float ph = q.x * k + uSeed * 0.1;
    float yc = H * 0.5 + A * sin(ph);
    float slopeC = A * k * cos(ph);
    float dc = (q.y - yc) / sqrt(1.0 + slopeC * slopeC);
    float onTrack = 1.0 - smoothstep(hw - 0.8, hw + 0.8, abs(dc));
    float grain = hash2(floor(q * 0.8)) * 0.04;
    col = over(col, vec3(0.085 + grain, 0.09 + grain, 0.1 + grain), onTrack * lv * 0.92);
    col = over(col, mix(cGrn.rgb, vec3(0.05), 0.75), (1.0 - onTrack) * lv * 0.7);
    col = add(col, vec3(0.8), (1.0 - smoothstep(0.4, 1.1, abs(abs(dc) - hw + 1.0))) * 0.35 * lv);
    // kerbs on the inside of each bend
    float inside = sign(cos(ph + 1.5708)) ;
    float apexW = 1.0 - smoothstep(0.25, 0.5, abs(cos(ph)));
    float edgeD = abs(dc + inside * hw * 0.0 - (-sign(sin(ph))) * (hw - 2.0));
    float kerb = (1.0 - smoothstep(1.6, 2.4, edgeD)) * apexW;
    vec3 kc = mix(mix(vec3(0.85, 0.08, 0.06), cRed.rgb, 0.4), vec3(0.95), step(0.5, fract(q.x / 6.0)));
    col = over(col, kc, kerb * lv);
    // racing line, straightened through the corner
    float B = A - 0.72 * hw;
    float yr = H * 0.5 + B * sin(ph);
    float slopeR = B * k * cos(ph);
    float dr = abs(q.y - yr) / sqrt(1.0 + slopeR * slopeR);
    float psi = fract((ph - 1.5708) / 3.14159);
    vec3 lc = mix(cGrn.rgb, mix(cYel.rgb, cRed.rgb, smoothstep(0.65, 0.85, psi)), smoothstep(0.3, 0.55, psi));
    col = add(col, lc, ((1.0 - smoothstep(0.5, 1.4, dr)) * 0.7 + exp(-dr / 2.5) * 0.2) * lv);
    // the car
    float xc = uHold > 0.01 ? uHold * W : fract(uClock * 0.22 + uSeed * 0.07) * W;
    float pc = xc * k + uSeed * 0.1;
    vec2 cp = vec2(xc, H * 0.5 + B * sin(pc));
    float ang = atan(B * k * cos(pc));
    vec2 lp = rot(ang) * (q - cp);
    float car = fill(sdRound(lp, vec2(6.0, 2.8), 2.0));
    float trail = step(lp.x, 0.0) * exp(lp.x / 26.0) * exp(-lp.y * lp.y / 2.0);
    col = add(col, mix(cAcc.rgb, vec3(1.0), 0.3), trail * 0.7 * lv);
    col = add(col, vec3(1.0, 0.95, 0.8), step(0.0, lp.x - 3.5) * exp(-(lp.x - 3.5) / 10.0) * (1.0 - smoothstep(0.0, lp.x * 0.5 + 1.5, abs(lp.y))) * 0.35 * lv);
    col = over(col, mix(cAcc.rgb, vec3(1.0), 0.15), car * lv);
    return col;
}
