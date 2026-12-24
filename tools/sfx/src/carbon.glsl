// Carbon Fibre: a 2x2 twill weave under clear coat. Each tow throws an anisotropic sheen from the pointer,
// which makes the familiar cross-shaped shimmer. Holding tints the lacquer with the accent left to right;
// clicks send glints rippling out and the completed hold sweeps a highlight across.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float S = 7.0;
    vec2 g = q / S;
    vec2 id = floor(g), f = fract(g);
    float m = mod(id.x + id.y, 4.0);
    float horiz = step(m, 1.5);
    float across = horiz > 0.5 ? f.y : f.x;
    float along = horiz > 0.5 ? f.x : f.y;
    float runT = (mod(m, 2.0) + along) * 0.5;
    float dip = smoothstep(0.0, 0.14, runT) * smoothstep(1.0, 0.86, runT);
    float a = (across - 0.5) * 2.0;
    vec3 T = horiz > 0.5 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0);
    vec3 Nrm = normalize(horiz > 0.5 ? vec3(0.0, a * 0.8, 1.0) : vec3(a * 0.8, 0.0, 1.0));
    vec3 L = lightAt(q);
    vec2 lxy = (focus() - q) / max(uSize.y, 1.0);
    lxy.y *= 2.5;
    float ll = dot(lxy, lxy) + 0.02;
    float w = horiz > 0.5 ? lxy.y * lxy.y / ll : lxy.x * lxy.x / ll;      // a tow shines when lit across it
    float prox = 0.35 + 0.65 * exp(-ll * 0.6);
    float aniso = pow(w, 3.0) * prox * (1.0 - a * a * 0.85);
    float fib = 0.8 + 0.4 * hash1(floor(across * 12.0) + id.x * 7.0 + id.y * 13.0);
    float diff = 0.5 + 0.5 * max(dot(Nrm, L), 0.0);
    float hc = hcov(q);
    vec3 tint = mix(vec3(1.0), mix(cAcc.rgb, vec3(1.0), 0.1), hc) * (1.0 + 0.8 * hc);
    vec3 c = vec3(0.018, 0.019, 0.022) * diff + cAcc.rgb * 0.25 * hc;
    c += tint * aniso * 0.42 * dip * fib;
    c *= 0.55 + 0.45 * dip;
    c += vec3(1.0) * specOf(vec3(0.0, 0.0, 1.0), L, 60.0) * 0.12;
    float sw = uDone < 0.9 ? exp(-pow((q.x + q.y * 0.7 - (uDone * uSize.x * 1.9 - 30.0)) / 9.0, 2.0)) * (1.0 - uDone / 0.9) : 0.0;
    c += vec3(1.0) * (sw * 0.6 + rings(q, 0.8, 170.0, 9.0) * 0.35);
    col = over(col, c, lv * 0.97);
    return col;
}
