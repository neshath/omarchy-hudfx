// Ringed Planet: a banded gas giant in theme colours turns slowly, its storm bands flowing, girdled by a
// tilted ring of glittering particles that passes behind and in front of it. The pointer tilts the ring
// and moves the light, clicks send a ripple round the ring, holding lights the bands accent left to
// right and the completed hold flashes the ring.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg() * 0.8, 0.85 * lv);
    col = add(col, cFg.rgb, starsAt(q, 7.0, 0.12) * 0.6 * lv);
    vec2 pc = vec2(W * 0.5, H * 0.5);
    float R = H * 0.36;
    float tilt = 0.28 + 0.12 * sin(uClock * 0.3) + (fc.y / H - 0.5) * 0.2 * uInside;
    float rang = -0.25 + (fc.x / W - 0.5) * 0.3 * uInside;
    vec2 e = rot(-rang) * (q - pc);
    vec2 er = e / vec2(1.0, tilt);
    float rr = length(er) / R;
    float ringM = smoothstep(1.35, 1.42, rr) * (1.0 - smoothstep(2.25, 2.35, rr)) * (1.0 - smoothstep(1.78, 1.82, rr) * (1.0 - smoothstep(1.86, 1.9, rr)));
    float glit = 0.7 + 0.3 * sin(rr * 60.0) + step(0.97, hash2(floor(er * 1.5) + floor(uClock * 8.0))) * 0.8;
    float rip = uK0.w > 0.5 ? exp(-pow((mod(atan(er.y, er.x) - uK0.z * 4.0, 6.2832) - 3.14) / 0.4, 2.0)) * (1.0 - min(uK0.z, 1.0)) : 0.0;
    vec3 rc = mix(pal5(rr * 0.4 + 0.3), vec3(1.0), 0.25 + 0.4 * doneFlash(1.0) + rip);
    vec2 L2 = normalize(vec2(0.6, -0.5) + (uInside > 0.5 ? (uCursor - pc) / H * 0.6 : vec2(sin(uClock * 0.4), 0.0)));
    col = add(col, rc, ringM * glit * 0.7 * step(e.y, 0.0) * lv);
    vec2 p = (q - pc) / R;
    float pr = length(p);
    if (pr < 1.0) {
        float z = sqrt(1.0 - pr * pr);
        float lon = atan(p.x, z) + uClock * 0.25;
        float band = sin(p.y * 11.0 + fbm(vec2(lon * 1.6 - uClock * 0.2, p.y * 5.0)) * 2.4);
        float hc = holdOf(uHold, q.x, W, 0.5, 0.05);
        vec3 pcol = mix(pal5(p.y * 0.35 + 0.5 + band * 0.07), cAcc.rgb, hc * 0.7);
        float lam = clamp(dot(normalize(vec3(p, z)), normalize(vec3(L2, 0.6))), 0.0, 1.0);
        pcol *= 0.15 + 0.95 * lam;
        pcol += vec3(1.0) * pow(1.0 - z, 3.0) * 0.25;
        col = over(col, pcol, (1.0 - smoothstep(0.97, 1.0, pr)) * lv);
    }
    col = add(col, rc, ringM * glit * 0.75 * step(0.0, e.y) * lv);
    col = add(col, pal5(0.6), glowR(abs(pr - 1.0) * R, 2.0) * 0.35 * lv);
    return col;
}
