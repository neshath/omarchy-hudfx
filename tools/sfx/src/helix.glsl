// Helix: a double helix of glowing strands turns endlessly across the control, rungs bridging the
// strands in theme gradients, the far side dimmer than the near. The pointer twists it locally, clicks
// send a kink travelling along it, holding lights the rungs accent left to right and the completed hold
// flashes the whole molecule.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    col = over(col, deepBg(), 0.72 * lv);
    float k = 6.2832 / max(H * 2.4, 30.0);
    float A = H * 0.33;
    float tw = 1.4 * exp(-pow((q.x - fc.x) / H, 2.0)) * uInside;
    float ph = q.x * k - uClock * (2.2 + 2.0 * uHold) + tw;
    ph += 1.2 * clickFlash(1.0) * exp(-pow((q.x - uK0.x - uK0.z * 300.0) / (H * 0.8), 2.0));
    float y1 = H * 0.5 + A * sin(ph), y2 = H * 0.5 - A * sin(ph);
    float z1 = cos(ph), z2 = -z1;
    float dx = max(H * 0.3, 7.0);
    float xr = (floor(q.x / dx) + 0.5) * dx;
    float pr = xr * k - uClock * (2.2 + 2.0 * uHold) + 1.4 * exp(-pow((xr - fc.x) / H, 2.0)) * uInside;
    float ya = H * 0.5 + A * sin(pr), yb = H * 0.5 - A * sin(pr);
    float hc = holdOf(uHold, xr, W, 0.5, 0.04);
    float t = clamp((q.y - min(ya, yb)) / max(abs(ya - yb), 1.0), 0.0, 1.0);
    vec3 rc = mix(mix(pal5(0.2), pal5(0.6), t), cAcc.rgb, hc);
    float rung = (1.0 - smoothstep(0.4, 1.1, abs(q.x - xr))) * step(min(ya, yb), q.y) * step(q.y, max(ya, yb));
    float back1 = step(z1, 0.0), back2 = 1.0 - back1;
    vec3 c1 = pal5(0.0 + uClock * 0.02), c2 = pal5(0.45 + uClock * 0.02);
    float w1 = 0.8 + 0.7 * (z1 * 0.5 + 0.5), w2 = 0.8 + 0.7 * (z2 * 0.5 + 0.5);
    col = add(col, c1, (glowR(abs(q.y - y1) - w1, 2.0) * 0.3 + (1.0 - smoothstep(w1 - 0.5, w1 + 0.5, abs(q.y - y1)))) * (0.35 + 0.65 * (1.0 - back1)) * lv);
    col = add(col, rc, rung * (0.35 + 0.9 * hc + doneFlash(1.0)) * lv);
    col = add(col, c2, (glowR(abs(q.y - y2) - w2, 2.0) * 0.3 + (1.0 - smoothstep(w2 - 0.5, w2 + 0.5, abs(q.y - y2)))) * (0.35 + 0.65 * (1.0 - back2)) * lv);
    col = add(col, vec3(1.0), doneFlash(0.6) * 0.25 * lv);
    return col;
}
