// Isometric: an isometric city of blocks in theme colours with lit tops and shaded sides. Blocks swell up
// around the pointer, holding raises the skyline left to right and the completed hold bounces every block.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    float a = max(5.0, H / 6.0);
    vec2 fc = focus();
    vec3 L = lightAt(q);
    float leftLit = L.x < 0.0 ? 1.0 : 0.0;
    for (int r = 0; r < 4; r++) {
        float fr = float(r);
        float cy = H * 0.72 + (fr - 1.5) * a * 0.5 + a * 0.25;
        float rowOff = mod(fr, 2.0) * a;
        float i0 = floor((q.x - rowOff) / (2.0 * a));
        for (int k = -1; k <= 1; k++) {
            float i = i0 + float(k);
            vec2 c = vec2(i * 2.0 * a + a + rowOff, cy);
            float hb = hash2(vec2(i, fr) + uSeed);
            float bump = exp(-pow((c.x - fc.x) / (H * 0.9), 2.0)) * uInside;
            float hold = holdOf(uHold, c.x, uSize.x, 0.5, 0.05);
            float bounce = uDone < 0.8 ? sin(uDone * 12.0 - hb * 3.0) * exp(-uDone * 4.0) * 0.3 : 0.0;
            float hgt = (0.15 + 0.35 * hb + 0.35 * bump + 0.45 * hold + bounce) * H * 0.55 * clamp(cov(c) * 1.4, 0.0, 1.0);
            hgt = max(hgt, 0.0);
            vec3 bc = pal5(hb * 0.999 + fr * 0.13);
            float topD = abs(q.x - c.x) / a + abs(q.y - (c.y - hgt)) / (a * 0.5) - 1.0;
            float xl = q.x - (c.x - a), xr = q.x - c.x;
            float yLowL = c.y + xl * 0.5, yLowR = c.y + a * 0.5 - xr * 0.5;
            float inL = step(0.0, xl) * step(xl, a) * step(yLowL - hgt, q.y) * step(q.y, yLowL);
            float inR = step(0.0, xr) * step(xr, a) * step(yLowR - hgt, q.y) * step(q.y, yLowR);
            float sL = mix(0.45, 0.7, leftLit), sR = mix(0.7, 0.4, leftLit);
            col = over(col, bc * sL, inL * lv);
            col = over(col, bc * sR, inR * lv);
            float top = 1.0 - smoothstep(-0.06, 0.02, topD);
            col = over(col, mix(bc, vec3(1.0), 0.18), top * lv);
            col = add(col, vec3(1.0), (1.0 - smoothstep(0.0, 0.12, abs(topD))) * step(q.y, c.y - hgt) * 0.4 * lv);
        }
    }
    return col;
}
