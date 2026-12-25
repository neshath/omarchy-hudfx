// CRT Roll: a phosphor tube showing theme colour bars over a drifting castellation strip, seen through
// an RGB shadow mask and scanlines with a hum bar rolling slowly down. The pointer degausses the picture
// around it in rainbow swirls, clicks jolt the vertical hold so the frame rolls, holding warms the tube
// up left to right and the completed hold switches it off to a bright line like an old set.
vec3 crtPic(vec2 u, float hue) {
    float W = uSize.x, H = uSize.y;
    float bar = floor(u.x / W * 7.0);
    vec3 c;
    if (u.y < H * 0.68) c = pal5(bar / 7.0 + hue) * (0.78 + 0.22 * step(0.5, fract(bar * 0.5)));
    else {
        float castl = step(0.5, fract((u.x + uClock * 14.0) / max(H * 0.5, 6.0)));
        c = mix(cBg.rgb * 1.6, cFg.rgb, castl * 0.8);
    }
    return c * (0.85 + 0.15 * vnoise(vec2(u.x * 0.05, u.y * 0.8 + uClock * 20.0)));
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 d = q - focus();
    float near = exp(-dot(d, d) / (H * H * 0.6)) * uInside;
    float roll = 0.0;
    for (int k = 0; k < 3; k++) {
        vec4 kk = k == 0 ? uK0 : (k == 1 ? uK1 : uK2);
        if (kk.w > 0.5 && kk.z < 0.7) roll += H * eout(kk.z / 0.7);
    }
    float wob = sin(q.y * 0.35 + uClock * 9.0) * 1.4 * near;
    vec2 u = vec2(q.x + wob, mod(q.y + roll, H));
    float hue = near * 0.3 * sin(atan(d.y, d.x) * 3.0 + uClock * 5.0);
    float sh = 1.0 + 2.0 * near;
    vec3 pic = vec3(crtPic(u + vec2(sh, 0.0), hue).r, crtPic(u, hue).g, crtPic(u - vec2(sh, 0.0), hue).b);
    float hc = hcov(q);
    pic = mix(pic, mix(pic, cAcc.rgb, 0.35) * 1.2, hc);
    float scan = 0.55 + 0.45 * step(0.5, fract(q.y * 0.5));
    float m = mod(floor(q.x), 3.0);
    vec3 mask = vec3(m < 0.5 ? 1.0 : 0.6, abs(m - 1.0) < 0.5 ? 1.0 : 0.6, m > 1.5 ? 1.0 : 0.6);
    float hum = 0.2 * exp(-pow((fract(q.y / H * 0.5 - uClock * 0.11) - 0.5) * 5.0, 2.0));
    vec2 cv = q / uSize - 0.5;
    float vig = 1.0 - 0.5 * dot(cv * cv, vec2(1.0));
    vec3 c = pic * scan * mask * vig * (0.5 + hum + 0.25 * hc);
    if (uDone < 0.9) {
        float half_ = H * 0.5 * (1.0 - eout(uDone / 0.3)) + 0.6;
        float inb = 1.0 - smoothstep(half_ - 0.8, half_ + 0.8, abs(q.y - H * 0.5));
        float lw = W * 0.5 * (1.0 - smoothstep(0.35, 0.85, uDone));
        float line = exp(-abs(q.y - H * 0.5) / 1.2) * (1.0 - smoothstep(lw, lw + 2.0, abs(q.x - W * 0.5)));
        c = c * inb + mix(cAcc.rgb, vec3(1.0), 0.6) * line * 1.4;
    }
    col = over(col, deepBg(), 0.85 * lv);
    col = add(col, c, lv);
    col = add(col, vec3(1.0), clickFlash(0.25) * 0.2 * lv);
    return col;
}
