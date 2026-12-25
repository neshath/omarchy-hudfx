// Dot Sphere: a globe made of evenly spread glowing dots rotates in space, front dots bright and back dots
// dim, coloured by latitude from the theme palette. The pointer rolls it, clicks blow the dots outward
// and they spring back, holding swells it left to right and the completed hold pulses a band down it.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.75, 0.88 * lv);
    vec2 c = uSize * 0.5;
    float R = H * 0.4 * (1.0 + 0.12 * uHold);
    float ay = uClock * 0.6 + (uInside > 0.5 ? (uCursor.x / W - 0.5) * 3.0 : 0.0);
    float ax = 0.35 + (uInside > 0.5 ? (uCursor.y / H - 0.5) * 2.0 : 0.15 * sin(uClock * 0.4));
    float blow = clickFlash(1.0);
    float pulse = uDone < 1.5 ? uDone / 1.5 * 2.0 - 1.0 : 9.0;
    float N = 110.0;
    for (int i = 0; i < 110; i++) {
        float fi = float(i) + 0.5;
        float yy = 1.0 - 2.0 * fi / N;
        float rr = sqrt(1.0 - yy * yy);
        float ph = fi * 2.39996;
        vec3 v = vec3(cos(ph) * rr, yy, sin(ph) * rr);
        v.xz = rot(ay) * v.xz;
        v.yz = rot(ax) * v.yz;
        float sc = 1.0 + blow * (0.6 + 0.4 * hash1(fi));
        vec2 p = c + v.xy * R * sc * vec2(1.0, 1.0);
        float dd = length(q - p);
        if (dd > 6.0) continue;
        float front = 0.5 + 0.5 * v.z;
        vec3 dc = pal5(yy * 0.4 + 0.5 + uClock * 0.03);
        dc = mix(dc, vec3(1.0), exp(-pow((yy - pulse) * 5.0, 2.0)));
        float rad = 0.6 + 1.0 * front;
        col = add(col, dc, (dotR(dd, rad) + glowR(dd, 1.5) * 0.25) * (0.2 + 0.9 * front) * lv);
    }
    return col;
}
