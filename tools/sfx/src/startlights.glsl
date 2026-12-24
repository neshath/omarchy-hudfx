// Start Lights: five race-start light pods with glass lenses over LED clusters. Holding lights them red
// one by one; when the hold completes they all go out together and a launch streak races across.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float n = 5.0;
    float pitch = uSize.x / n;
    float i = clamp(floor(q.x / pitch), 0.0, n - 1.0);
    vec2 c = vec2((i + 0.5) * pitch, uSize.y * 0.5);
    float vis = clamp(max(cov(c) * 1.4, uHold * 10.0), 0.0, 1.0);
    float dark = (1.0 - step(1.3, uDone)) * (1.0 - uHolding);   // lights out after the hold completes
    float streak = 0.0;
    if (uDone < 0.9) {
        float dx = uDone * uSize.x * 1.5 - q.x;
        streak = (dx > 0.0 ? exp(-dx / (uSize.x * 0.22)) : exp(-dx * dx * 0.05))
               * exp(-pow((q.y - uSize.y * 0.5) / (uSize.y * 0.16), 2.0)) * (1.0 - uDone / 0.9);
    }
    if (vis < 0.002 && streak < 0.002) return col;
    float R = min(pitch * 0.3, uSize.y * 0.36);
    vec2 p = q - c;
    float on = smoothstep((i + 0.15) / n, (i + 0.45) / n, uHold) * (1.0 - dark);
    on = max(on, clickFlash(0.4) * 0.75 * (1.0 - dark));
    vec3 red = mix(vec3(1.0, 0.06, 0.03), cRed.rgb, 0.3);
    // housing with a lit top edge
    float hb = sdRound(p, vec2(R * 1.4, R * 1.32), R * 0.5);
    col = over(col, vec3(0.03, 0.032, 0.04), fill(hb) * 0.94 * vis);
    col = add(col, vec3(0.5), (1.0 - smoothstep(0.0, 1.4, abs(hb + 0.7))) * smoothstep(R * 0.6, -R, p.y) * 0.3 * vis);
    // lens: an LED cluster behind glass
    float d = length(p);
    float lens = fill(d - R);
    float led = 1.0 - smoothstep(0.16, 0.42, length(fract(p / 2.6) - 0.5));
    float radial = max(1.0 - d / R, 0.0);
    vec3 unlit = red * (0.07 + 0.06 * led) + vec3(0.015);
    vec3 lit = red * (0.3 + 1.0 * led) + vec3(1.0, 0.65, 0.5) * pow(radial, 2.5) * 0.7;
    col = over(col, mix(unlit, lit, on), lens * vis);
    vec2 hl = p - vec2(-0.32, -0.4) * R;
    col = add(col, vec3(1.0), exp(-dot(hl, hl) / (R * R * 0.05)) * (0.4 - 0.15 * on) * lens * vis);
    col = add(col, vec3(0.7), (1.0 - smoothstep(0.0, 1.1, abs(d - R + 0.4))) * 0.22 * vis);
    col = add(col, red, exp(-max(d - R, 0.0) / (R * 0.5)) * (1.0 - lens) * on * 0.75 * vis);
    col = add(col, mix(cGrn.rgb, vec3(1.0), 0.5), streak * 1.3);
    return col;
}
