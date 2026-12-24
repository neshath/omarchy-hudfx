// Bokeh: soft out-of-focus discs of theme colour drift and gather toward the pointer; hold brightens
// and multiplies them left to right; a click blooms a ring of small discs.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    vec2 c = focus();
    for (int i = 0; i < 18; i++) {
        float fi = float(i);
        vec2 base = vec2(hash1(fi * 1.3 + uSeed) * uSize.x, hash1(fi * 2.7 + uSeed) * uSize.y);
        vec2 drift = vec2(sin(uClock * (0.3 + 0.4 * hash1(fi)) + fi), cos(uClock * (0.25 + 0.3 * hash1(fi * 5.0)) + fi * 2.0)) * uSize.y * 0.3;
        vec2 at = base + drift;
        at += (c - at) * 0.18 * uInside;
        float a = max(cov(at), holdOf(uHold, at.x, uSize.x, 0.5, 0.1) * 1.2);
        if (a < 0.01) continue;
        float rr = uSize.y * (0.18 + 0.3 * hash1(fi * 3.3)) * (1.0 + 0.4 * uHold);
        float d = length(q - at);
        float disc = 1.0 - smoothstep(rr - 2.5, rr, d);
        float rim = (1.0 - smoothstep(0.0, 2.0, abs(d - rr + 1.5))) * 0.5;
        vec3 tone = pal5(hash1(fi * 7.7));
        col = add(col, tone, (disc * 0.22 + rim * 0.3) * min(a, 1.0));
    }
    col = add(col, mix(cYel.rgb, vec3(1.0), 0.5), bursts(q, 1.0, 40.0, 0.0, 3.5) * 0.5);
    return col;
}
