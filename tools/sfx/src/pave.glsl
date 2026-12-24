// Pave: a field of tiny brilliant-cut stones set in staggered rows. Each stone's facets throw fire as the
// pointer passes over, holding sets the stones in theme colours left to right and the completed hold
// flashes every stone.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float rows = clamp(floor(uSize.y / 12.0), 2.0, 6.0);
    float pitch = uSize.y / rows;
    float r = floor(q.y / pitch);
    float ox = mod(r, 2.0) * pitch * 0.5;
    float cxi = floor((q.x - ox) / pitch);
    vec2 sc = vec2((cxi + 0.5) * pitch + ox, (r + 0.5) * pitch);
    vec2 p = q - sc;
    float R = pitch * 0.43;
    float rr = length(p) / R;
    col = over(col, vec3(0.07, 0.07, 0.08) * (0.8 + 0.4 * hash2(floor(q * 0.8))), lv * 0.95);
    col = over(col, vec3(0.55, 0.55, 0.58), (1.0 - smoothstep(0.0, 1.2, abs(length(p) - R - 0.6))) * lv);
    if (rr > 1.0) return col;
    float hs = hash2(vec2(cxi, r) + uSeed);
    float a = atan(p.y, p.x) + hs * 6.2832;
    float fi = floor(a / 0.7854 * (rr < 0.5 ? 0.0 : 2.0) + (rr < 0.75 ? 0.0 : 0.5));
    float fa = (fi + 0.5) * 0.7854 / 2.0;
    float tiltA = rr < 0.5 ? 0.0 : (rr < 0.75 ? 0.45 : 0.8);
    vec3 n = normalize(vec3(cos(fa) * tiltA, sin(fa) * tiltA, 1.0));
    vec3 L = lightAt(q);
    float spk = specOf(n, L, 60.0);
    float shade = 0.3 + 0.5 * hash1(fi * 1.7 + hs * 31.0);
    vec3 fire = iri(dot(n.xy, L.xy) * 2.5 + hs * 3.0 + fi * 0.21);
    float hc = holdOf(uHold, sc.x, uSize.x, 0.5, 0.04);
    vec3 tint = mix(vec3(1.0), pal5(hs) * 1.3, hc);
    vec3 c = vec3(0.5, 0.53, 0.58) * shade * tint;
    c += mix(vec3(1.0), fire, 0.7) * spk * 1.5;
    c += vec3(1.0) * doneFlash(0.6) * spk * 2.0 + tint * doneFlash(0.6) * 0.3;
    col = over(col, c, (1.0 - smoothstep(0.92, 1.0, rr)) * lv);
    return col;
}
