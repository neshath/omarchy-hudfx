// Liquid: the control fills with liquid as you hold, its surface sloshing with the pointer's movement under
// a bright meniscus while bubbles rise through it and caustics dance on the floor. Hovering pours in a
// shallow layer and the completed hold makes it surge before it drains.
float surf(float x) {
    float H = uSize.y, W = uSize.x;
    float surge = uDone < 1.0 ? sin(uDone * 9.0) * exp(-uDone * 3.0) * 0.12 : 0.0;
    float lvlY = H * (1.0 - clamp(0.36 * uP + 0.58 * uHold + surge, 0.0, 0.95));
    float a = 0.8 + 2.2 * clamp(uSpeed / 1500.0, 0.0, 1.0) * uInside;
    float y = lvlY + sin(x * 0.07 - uClock * 3.0) * a + sin(x * 0.15 + uClock * 2.2) * a * 0.4;
    y += (x - W * 0.5) * clamp(uVel.x / 6000.0, -0.08, 0.08) * uInside;
    y += exp(-pow((x - focus().x) / 12.0, 2.0)) * 1.5 * uInside;
    return y;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    if (uP < 0.002 && uHold < 0.002) return col;
    float H = uSize.y;
    float ys = surf(q.x);
    float slope = surf(q.x + 1.0) - ys;
    float below = (q.y - ys) / sqrt(1.0 + slope * slope);
    if (below < -1.5) {
        float gx = q.x / uSize.x;
        float streak = exp(-pow((gx - 0.16) / 0.05, 2.0)) + 0.5 * exp(-pow((gx - 0.24) / 0.015, 2.0));
        col = add(col, vec3(1.0), streak * 0.06 * uP);
        col = add(col, mix(cAcc.rgb, cCyn.rgb, 0.35), exp(below / 4.0) * 0.28);
        return col;
    }
    float depth = clamp((q.y - ys) / H, 0.0, 1.0);
    vec3 lightC = mix(cAcc.rgb, cCyn.rgb, 0.35), deep = mix(cAcc.rgb, cBlu.rgb, 0.5) * 0.35;
    vec3 c = mix(lightC * 0.75, deep, smoothstep(0.0, 0.8, depth));
    vec2 cq = q * 0.09;
    float caus = pow(abs(sin(cq.x + sin(cq.y * 1.3 + uClock * 1.6)) * sin(cq.y * 1.2 + sin(cq.x * 0.8 - uClock * 1.3))), 6.0);
    c += lightC * caus * 0.35 * smoothstep(0.2, 1.0, depth);
    for (int i = 0; i < 10; i++) {
        float fi = float(i);
        float h = hash1(fi * 5.1 + uSeed);
        float bx = uSize.x * hash1(fi * 2.3 + 0.7) + sin(uClock * 2.0 + fi) * 2.0;
        float by = H - fract(uClock * (0.25 + 0.3 * h) + h) * H * 1.1;
        if (by < surf(bx) + 2.0) continue;
        float r = 0.9 + 1.6 * h;
        float dd = length(q - vec2(bx, by));
        c += vec3(1.0) * ((1.0 - smoothstep(0.3, 0.9, abs(dd - r))) * 0.45 + (1.0 - smoothstep(0.0, r * 0.6, length(q - vec2(bx - r * 0.3, by - r * 0.3)))) * 0.4);
    }
    float a = smoothstep(-0.8, 0.8, below);
    col = over(col, c, a * 0.88);
    col = add(col, mix(lightC, vec3(1.0), 0.6), (1.0 - smoothstep(0.0, 1.3, abs(below))) * 0.9);
    col = add(col, vec3(1.0), exp(-pow((below - 2.5) / 1.2, 2.0)) * 0.12);
    return col;
}
