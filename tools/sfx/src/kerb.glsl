// Kerb: a red-and-white trackside kerb along the bottom edge with a raised, lit profile and a wet sheen.
// Holding accelerates it until the stripes smear into motion blur and speed lines streak overhead.
float sqI(float x) { return floor(x) * 0.5 + min(fract(x), 0.5); }
float stripeF(float u, float b) { b = max(b, 0.03); return (sqI(u + 0.5 * b) - sqI(u - 0.5 * b)) / b; }
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float spd = clamp(uHold + 0.8 * doneFlash(1.4), 0.0, 1.0);
    float off = uClock * 45.0 + uHold * uHold * 620.0 + (1.0 - exp(-3.0 * min(uDone, 4.0))) * 1152.0;
    float bandH = max(uSize.y * 0.3, 8.0);
    float y0 = uSize.y - bandH;
    if (q.y < y0) {
        // speed lines
        float row = floor(q.y / 2.0);
        float rr = hash1(row * 3.7 + uSeed);
        float x = q.x + off * (1.5 + 2.0 * rr) + rr * 500.0;
        float per = 90.0 + 140.0 * rr;
        float seg = fract(x / per);
        float len = 0.25 + 0.3 * spd;
        float sl = step(seg, len) * (1.0 - seg / len) * step(0.45, rr) * step(fract(q.y / 2.0), 0.5);
        col = add(col, mix(vec3(1.0), cFg.rgb, 0.3), sl * pow(spd, 1.3) * 0.7 * lv);
        return col;
    }
    float v = (q.y - y0) / bandH;
    float blur = 0.03 + 1.4 * spd * spd;
    float u = (q.x + off + (q.y - y0) * 0.9) / 22.0;
    float s = stripeF(u, blur);
    vec3 red = mix(vec3(0.85, 0.07, 0.06), cRed.rgb, 0.4);
    vec3 c = mix(red, vec3(0.94), s);
    float shade = 0.62 + 0.42 * cos(v * 2.9);
    float groove = (1.0 - smoothstep(0.0, 0.05, min(fract(u), abs(fract(u) - 0.5)))) * (1.0 - min(blur, 1.0));
    c *= shade * (1.0 - 0.35 * groove);
    c += vec3(1.0) * exp(-pow((v - 0.22) / 0.09, 2.0)) * 0.3 * (1.0 - 0.5 * min(blur, 1.0));
    c *= 1.0 - 0.5 * smoothstep(bandH - 1.5, bandH, q.y - y0);
    col = over(col, c, lv * 0.95);
    col = add(col, vec3(1.0), (1.0 - smoothstep(0.0, 1.0, q.y - y0)) * 0.35 * lv);
    return col;
}
