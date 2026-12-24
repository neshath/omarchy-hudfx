// Gingerbread: the control bakes into a cookie from the entry point, piped with a wavy icing border and
// sprinkles; hold flows pink icing in from the left; a click scatters sprinkles.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float cv = cov(q), hc = hcov(q);
    float lv = max(cv, hc);
    vec3 dough = vec3(0.55, 0.32, 0.16), crust = vec3(0.36, 0.19, 0.08);
    float grain = vnoise(q * 0.4) * 0.12 + vnoise(q * 0.07) * 0.1;
    vec3 c = mix(dough, crust, grain + 0.35 * smoothstep(0.6, 1.0, max(abs(q.x / uSize.x - 0.5), abs(q.y / uSize.y - 0.5)) * 2.0));
    col = over(col, c, 0.92 * cv);
    // icing border: a wavy line inset 4 px
    float inset = 4.0;
    vec2 e = min(q, uSize - q);
    float edgeD = min(e.x, e.y);
    float along = e.x < e.y ? q.y : q.x;
    float wav = inset + 1.6 * sin(along * 0.55);
    float icing = 1.0 - smoothstep(0.6, 1.6, abs(edgeD - wav));
    col = over(col, vec3(0.99, 0.97, 0.94), icing * cv);
    // sprinkles: one capsule per 9 px cell
    vec2 cid = floor(q / 9.0), f = q - (cid + 0.5) * 9.0;
    float h = hash2(cid + uSeed);
    if (h > 0.55) {
        vec2 r = rot(h * 12.0) * f;
        float sd = sdSegment(r, vec2(-1.8, 0.0), vec2(1.8, 0.0)) - 0.9;
        vec3 sc = h > 0.85 ? cRed.rgb : (h > 0.7 ? cGrn.rgb : vec3(1.0));
        col = over(col, sc, fill(sd) * cv * step(inset + 3.0, edgeD));
    }
    // hold: glossy pink icing flowing from the left
    vec3 pink = mix(cRed.rgb, vec3(1.0, 0.85, 0.9), 0.55);
    float gloss = 0.15 * smoothstep(0.3, 0.0, abs(q.y / uSize.y - 0.3 - 0.05 * sin(q.x * 0.08)));
    col = over(col, pink + gloss, hc * 0.95);
    col = over(col, vec3(1.0), (1.0 - smoothstep(0.0, 2.0, abs(q.x - uHold * uSize.x * 1.06))) * step(0.01, uHold) * 0.6);
    col = add(col, cRed.rgb, bursts(q, 0.9, 60.0, 90.0, 1.4));
    return col;
}
