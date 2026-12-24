// Strange Attractor: a glowing trail traces the looping wings of a chaotic attractor in 3D, turning
// slowly so the two lobes swing past each other, shaded through the theme palette along its length.
// The pointer turns it, clicks scatter the trail and let it re-form, holding lengthens it left to right
// and the completed hold sends a bright pulse racing along it.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.75, 0.88 * lv);
    float ay = uClock * 0.3 + (uInside > 0.5 ? (uCursor.x / W - 0.5) * 3.0 : 0.0);
    float ax = 1.2 + (uInside > 0.5 ? (uCursor.y / H - 0.5) * 1.0 : 0.0);
    vec3 v = vec3(-8.0, 7.0, 27.0);
    float dt = 0.0075;
    float sc = min(H / 38.0, W / 70.0);
    vec2 c = uSize * 0.5;
    float scat = clickFlash(1.0);
    float n = 85.0 + 35.0 * uHold;
    float best = 1e9, bt = 0.0;
    vec2 prev = vec2(0.0);
    float head = fract(uClock * 0.35);
    float pulse = uDone < 1.5 ? uDone / 1.5 : -1.0;
    vec3 acc = vec3(0.0);
    for (int i = 0; i < 120; i++) {
        float fi = float(i);
        if (fi >= n) break;
        for (int s = 0; s < 3; s++) v += dt * vec3(10.0 * (v.y - v.x), v.x * (28.0 - v.z) - v.y, v.x * v.y - 2.667 * v.z);
        vec3 w = v - vec3(0.0, 0.0, 25.0);
        w.xz = rot(ay) * w.xz;
        w.yz = rot(ax) * w.yz;
        vec2 p = c + rot(scat * 1.2 * (fi / n - 0.5)) * w.xy * sc * (1.0 + 0.9 * scat);
        if (i > 0) {
            float d = sdSegment(q, prev, p);
            float t = fi / n;
            float hp = fract(t - uClock * 0.4);
            float br = 0.35 + 0.65 * smoothstep(0.7, 1.0, hp) + 2.0 * exp(-pow((t - pulse) * 20.0, 2.0));
            acc += pal5(t + uClock * 0.03) * (1.0 - smoothstep(0.2, 1.0, d)) * br * 1.1;
            acc += pal5(t) * glowR(d, 2.0) * 0.12 * br;
        }
        prev = p;
    }
    col = add(col, acc, lv);
    return col;
}
