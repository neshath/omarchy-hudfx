// Cocoa Steam: warm cocoa colour spreads from the entry point, steam curls rise and marshmallows bob;
// hold pours cocoa in from the left with a foamy front; a click blows bubbles.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float cv = cov(q), hc = hcov(q);
    vec3 cocoa = vec3(0.30, 0.17, 0.10), milk = vec3(0.55, 0.36, 0.24);
    float sw = 0.5 + 0.5 * sin(q.x * 0.05 + vnoise(q * 0.04 + uClock * 0.3) * 4.0);
    col = over(col, mix(cocoa, milk, sw * 0.5), 0.85 * cv);
    // steam: three wisps from the bottom
    for (int i = 0; i < 3; i++) {
        float fi = float(i);
        float bx = uSize.x * (0.25 + 0.25 * fi) + (hash1(fi + uSeed) - 0.5) * 20.0;
        float y = 1.0 - q.y / uSize.y;
        float x = bx + sin(q.y * 0.09 - uClock * 1.8 + fi * 2.0) * (2.0 + 7.0 * y) + (fbm(vec2(q.y * 0.05 - uClock, fi)) - 0.5) * 10.0;
        float w = 2.5 + 5.0 * y;
        float wisp = exp(-pow((q.x - x) / w, 2.0)) * smoothstep(0.0, 0.3, y) * (1.0 - smoothstep(0.5, 1.0, y));
        wisp *= 0.6 + 0.4 * vnoise(vec2(q.x * 0.1, q.y * 0.08 - uClock * 1.5));
        col = add(col, vec3(0.95, 0.92, 0.88), wisp * 0.3 * max(cv, hc));
    }
    // marshmallows near the bottom
    for (int i = 0; i < 4; i++) {
        float fi = float(i);
        vec2 mc = vec2(uSize.x * (0.12 + 0.25 * fi) + 6.0 * sin(uClock * 0.7 + fi), uSize.y - 5.0 + 1.5 * sin(uClock * 2.0 + fi * 1.7));
        float sd = sdBox(rot(0.3 * sin(uClock + fi)) * (q - mc), vec2(4.0, 2.6)) - 1.4;
        col = over(col, mix(vec3(1.0), vec3(0.95, 0.88, 0.82), smoothstep(-3.0, 1.0, q.y - mc.y)), fill(sd) * cov(mc));
    }
    // hold: pouring cocoa with a foam front
    float front = uHold * uSize.x * 1.06 + 3.0 * sin(q.y * 0.4 + uClock * 6.0);
    col = over(col, mix(cocoa, milk, 0.35 + 0.2 * sw), hc * 0.95);
    col = over(col, vec3(0.93, 0.85, 0.74), (1.0 - smoothstep(0.0, 3.0, abs(q.x - front))) * step(0.01, uHold) * 0.9);
    col = add(col, vec3(1.0, 0.95, 0.9), rings(q, 0.8, 18.0, 1.2) * 0.8);
    return col;
}
