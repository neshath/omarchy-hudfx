// Synthwave: a glowing perspective grid races toward you under a striped setting sun, all in the theme's
// colours. The pointer lifts a hill out of the grid and pulls the sun after it, clicks ripple the floor,
// holding floods the grid with accent light left to right and speeds it up, and the completed hold
// flashes the horizon.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    float hy = H * 0.46;
    vec3 sky = mix(cBg.rgb * 0.8, mix(cMag.rgb, cBg.rgb, 0.55), smoothstep(0.0, hy, q.y));
    col = over(col, sky, 0.85 * lv);
    vec2 sc = vec2(W * 0.5 + (fc.x - W * 0.5) * 0.35 * uInside, hy);
    float R = H * 0.36;
    float sd = length(q - sc);
    float sv = clamp((q.y - (sc.y - R)) / R, 0.0, 1.0);
    vec3 sun = mix(mix(cYel.rgb, vec3(1.0), 0.2), mix(cMag.rgb, cRed.rgb, 0.3), sv);
    float stripe = step(0.0, q.y - (sc.y - R * 0.55)) * step(fract((q.y - sc.y) / (R * 0.2) + uClock * 0.6), 0.25 + 0.35 * sv);
    col = add(col, sun, glowR(sd - R, H * 0.25) * 0.35 * step(q.y, hy) * lv);
    col = over(col, sun, dotR(sd, R) * (1.0 - stripe) * step(q.y, hy) * lv);
    if (q.y > hy) {
        float lift = H * 0.22 * exp(-pow((q.x - fc.x) / (H * 1.1), 2.0)) * uInside;
        float yy = max(q.y - hy + lift * smoothstep(hy, H, q.y), 0.6);
        float z = H * 0.55 / yy;
        float xw = (q.x - sc.x) * z / H * 1.4;
        float zw = z * 0.6 + uClock * (1.4 + 2.5 * uHold);
        zw += 0.3 * kick(q, H * 1.5, 1.0) * sin(length(q - uK0.xy) * 0.3 - uK0.z * 12.0);
        // anti-aliased in screen space and faded where the lines crowd together near the horizon
        float pxw = z / H * 1.4, pzw = 0.6 * H * 0.55 / (yy * yy);
        float gx = (1.0 - smoothstep(0.35, 1.1, (0.5 - abs(fract(xw) - 0.5)) / pxw)) * clamp(0.18 / pxw, 0.0, 1.0);
        float gz = (1.0 - smoothstep(0.35, 1.1, (0.5 - abs(fract(zw) - 0.5)) / pzw)) * clamp(0.18 / pzw, 0.0, 1.0);
        float hc = hcov(q);
        vec3 gc = mix(mix(cCyn.rgb, cMag.rgb, 0.35), cAcc.rgb, hc);
        float fade = smoothstep(0.0, H * 0.25, q.y - hy);
        col = over(col, cBg.rgb * 0.55, 0.9 * lv);
        col = add(col, gc, max(gx, gz) * (0.35 + 0.9 * fade) * (1.0 + hc * 0.6) * lv);
        col = add(col, gc, glowR(q.y - hy, 2.0) * 0.35 * lv);
    }
    col = add(col, mix(cMag.rgb, vec3(1.0), 0.4), exp(-abs(q.y - hy) / 1.0) * (0.5 + doneFlash(1.0)) * lv);
    return col;
}
