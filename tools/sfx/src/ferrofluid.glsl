// Ferrofluid: a glossy black blob of ferrofluid that follows the pointer. Holding strengthens the magnet so
// it rises into a crown of sharp spikes, and the completed hold snaps the spikes up before they settle.
// The surface mirrors a bright strip light.
float F(vec2 q) {
    vec2 c = focus();
    vec2 d = q - c;
    float r = length(d), a = atan(d.y, d.x);
    float R0 = min(uSize.y * 0.44, 34.0) * clamp(uP * 1.3 + uHold, 0.0, 1.0);
    float snap = uDone < 1.2 ? sin(uDone * 14.0) * exp(-uDone * 3.5) * 0.6 : 0.0;
    float sh = 0.1 + 1.25 * uHold + snap;
    float n = 11.0;
    float sp = pow(0.5 + 0.5 * cos(n * a + uClock * 0.4 + sin(uClock * 1.3 + a * 2.0) * 0.3), 7.0);
    float Rb = R0 * (1.0 + 0.05 * sin(3.0 * a + uClock * 1.7)) + R0 * max(sh, 0.0) * sp;
    return Rb - r;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    if (uP < 0.002 && uHold < 0.002) return col;
    float f = F(q);
    if (f < -3.0) {
        vec2 d = q - focus();
        col = add(col, cAcc.rgb, exp(-dot(d, d) / (uSize.y * uSize.y * 0.6)) * 0.08 * uP);
        return col;
    }
    vec2 g = vec2(F(q + vec2(1.0, 0.0)) - f, F(q + vec2(0.0, 1.0)) - f);
    float gl = max(length(g), 1e-3);
    float a = smoothstep(-0.7, 0.7, f / gl);
    float hgt = sqrt(max(f, 0.0) / (uSize.y * 0.3));
    vec3 n = normalize(vec3(g / gl * (1.0 - smoothstep(0.0, 1.0, hgt)) * 1.8, 0.35 + hgt * 1.4));
    vec3 r = reflect(vec3(0.0, 0.0, -1.0), n);
    float strip = exp(-pow((r.y + 0.45) / 0.09, 2.0)) * (1.0 - smoothstep(0.4, 0.9, abs(r.x)));
    vec3 c = vec3(0.012, 0.012, 0.016) + vec3(1.0) * strip * 0.5;
    c += mix(cAcc.rgb, vec3(1.0), 0.3) * pow(1.0 - n.z, 3.0) * 0.35;
    c += vec3(1.0) * specOf(n, lightAt(q), 120.0) * 0.5;
    col = over(col, c, a);
    return col;
}
