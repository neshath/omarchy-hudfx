#version 440
// Santa Sleigh (fx3.js:323): a night sky opens from the entry point and a generic sleigh with three
// reindeer crosses it. A moon rises on hold (always up on ambient art), and the sleigh crosses it in
// silhouette. Presents dropped by a click fall with gravity (positions from QML).
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 entry;
    float rr;
    float lvl;
    float clock;
    vec2 pos;         // sleigh origin
    float sc;         // sleigh scale
    vec4 moon;        // cx, cy, radius, alpha
    float dropZ;
    vec4 d0; vec4 d1; vec4 d2; vec4 d3; vec4 d4; vec4 d5; vec4 d6; vec4 d7;   // presents: x, y, rot, age (<0 none)
};
// ---- shared helpers (HUD FX) ----
const float PI = 3.14159265;
vec4 over(vec4 dst, vec3 c, float a) { a = clamp(a, 0.0, 1.0); return vec4(c * a + dst.rgb * (1.0 - a), a + dst.a * (1.0 - a)); }
vec4 add(vec4 dst, vec3 c, float a) { a = max(a, 0.0); return vec4(dst.rgb + c * a, min(1.0, dst.a + a)); }
float aastep(float edge, float x) { return smoothstep(edge - 0.7, edge + 0.7, x); }      // px units; no derivatives (safe in loops)
float fill(float d) { return 1.0 - smoothstep(-0.6, 0.6, d); }   // d < 0 inside, px units
float hash1(float n) { return fract(sin(n * 127.1) * 43758.5453); }
float hash2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
    vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash2(i), hash2(i + vec2(1, 0)), f.x), mix(hash2(i + vec2(0, 1)), hash2(i + vec2(1, 1)), f.x), f.y);
}
float snoise(vec2 p) { return vnoise(p) * 2.0 - 1.0; }      // -1..1, perlin-like
float fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 4; i++) { s += a * vnoise(p); p = p * 2.03 + 17.1; a *= 0.5; } return s; }
float eout(float t) { t = clamp(t, 0.0, 1.0); return 1.0 - pow(1.0 - t, 3.0); }
float eio(float t) { t = clamp(t, 0.0, 1.0); return t < 0.5 ? 4.0 * t * t * t : 1.0 - pow(-2.0 * t + 2.0, 3.0) / 2.0; }
mat2 rot(float a) { float c = cos(a), s = sin(a); return mat2(c, s, -s, c); }
// reveal from the entry point with a noisy edge (core.js coverOf)
float coverOf(vec2 q, vec2 entry, float p, float m, float n, float band, float na) {
    return clamp((p * (1.0 + band) - length(q - entry) / m + (n - 0.5) * na) / band, 0.0, 1.0);
}
// 4-point sparkle (spark4), radius r, centred at 0
float star4(vec2 q, float r) { q = abs(q) / r; return fill(min(q.x + q.y * 5.0, q.y + q.x * 5.0) - 1.0); }
// 5-point star distance-ish (outer ro, inner ri)
float star5d(vec2 q, float ro, float ri, float rotA) {
    q = rot(-rotA) * q;
    float a = atan(q.x, -q.y) + PI; float seg = 2.0 * PI / 5.0;
    float k = mod(a, seg) - seg * 0.5; float r = length(q);
    vec2 p = r * vec2(cos(k), abs(sin(k)));
    vec2 A = vec2(ro, 0.0), B = vec2(ri * cos(seg * 0.5), ri * sin(seg * 0.5));
    vec2 e = B - A; vec2 w = p - A; float h = clamp(dot(w, e) / dot(e, e), 0.0, 1.0);
    float d = length(w - e * h);
    float s = sign(e.x * w.y - e.y * w.x);
    return d * s;   // < 0 inside
}
float sdSegment(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a, ba = b - a; float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); return length(pa - ba * h); }
float sdEllipse(vec2 p, vec2 r) { float k = length(p / r); return (k - 1.0) * min(r.x, r.y); }   // approximate
float sdBox(vec2 p, vec2 b) { vec2 d = abs(p) - b; return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0); }
// ---- end helpers ----

float cap(vec2 p, vec2 a, vec2 b, float w) { return sdSegment(p, a, b) - w * 0.5; }
float sdPoly7(vec2 p, vec2 v[7]) {
    float d = dot(p - v[0], p - v[0]), s = 1.0;
    for (int i = 0, j = 6; i < 7; j = i, i++) {
        vec2 e = v[j] - v[i], w = p - v[i];
        vec2 b = w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0);
        d = min(d, dot(b, b));
        bvec3 c = bvec3(p.y >= v[i].y, p.y < v[j].y, e.x * w.y > e.y * w.x);
        if (all(c) || all(not(c))) s *= -1.0;
    }
    return s * sqrt(d);
}
// the sleigh, three reindeer and reins, in sleigh units (origin at the runner's back end)
float sleighD(vec2 u, float t) {
    float d = 1e3;
    d = min(d, cap(u, vec2(-2.0, 10.0), vec2(30.0, 10.0), 1.5));
    d = min(d, cap(u, vec2(30.0, 10.0), vec2(35.5, 8.6), 1.5));
    d = min(d, cap(u, vec2(35.5, 8.6), vec2(37.0, 4.0), 1.5));
    d = min(d, cap(u, vec2(37.0, 4.0), vec2(34.0, 2.4), 1.5));
    d = min(d, cap(u, vec2(6.0, 8.0), vec2(6.0, 10.0), 1.2));
    d = min(d, cap(u, vec2(24.0, 8.0), vec2(24.0, 10.0), 1.2));
    vec2 body[7] = vec2[7](vec2(1.0, 8.0), vec2(3.0, -3.0), vec2(8.5, -2.0), vec2(13.0, -4.0), vec2(27.0, -4.0), vec2(30.5, 1.0), vec2(29.0, 8.0));
    d = min(d, sdPoly7(u, body));
    d = min(d, sdEllipse(rot(0.3) * (u - vec2(7.0, -8.0)), vec2(6.5, 6.0)));
    d = min(d, sdEllipse(u - vec2(18.0, -9.0), vec2(5.0, 6.0)));
    d = min(d, length(u - vec2(19.5, -16.5)) - 3.2);
    vec2 hat[7] = vec2[7](vec2(16.5, -18.5), vec2(22.5, -18.5), vec2(22.2, -21.0), vec2(20.5, -23.4), vec2(18.0, -24.8), vec2(16.0, -25.0), vec2(16.3, -21.0));
    d = min(d, sdPoly7(u, hat));
    d = min(d, length(u - vec2(15.5, -25.0)) - 1.6);
    d = min(d, cap(u, vec2(23.0, -9.0), vec2(50.0, -7.2), 0.8));
    d = min(d, cap(u, vec2(50.0, -7.2), vec2(82.0, -12.0), 0.8));
    if (u.x > 36.0) for (int i = 0; i < 3; i++) {
        float rx = 46.0 + float(i) * 21.0, ph = t * 15.0 + float(i) * 1.7, by = -3.0 + sin(ph) * 1.2;
        if (abs(u.x - rx) > 16.0) continue;
        d = min(d, sdEllipse(rot(0.08) * (u - vec2(rx, by)), vec2(7.5, 3.6)));
        d = min(d, cap(u, vec2(rx + 5.0, by - 1.5), vec2(rx + 9.0, by - 7.0), 2.2));
        d = min(d, sdEllipse(rot(-0.25) * (u - vec2(rx + 10.5, by - 7.5)), vec2(3.0, 1.8)));
        d = min(d, cap(u, vec2(rx + 9.0, by - 9.0), vec2(rx + 6.5, by - 14.0), 0.9));
        d = min(d, cap(u, vec2(rx + 7.6, by - 11.7), vec2(rx + 5.0, by - 12.4), 0.9));
        d = min(d, cap(u, vec2(rx + 10.0, by - 9.2), vec2(rx + 9.6, by - 14.5), 0.9));
        d = min(d, cap(u, vec2(rx + 9.8, by - 12.3), vec2(rx + 12.0, by - 13.6), 0.9));
        float a = sin(ph) * 0.75;
        vec4 legs = vec4(5.0, 3.5, -4.5, -6.0); vec4 sg = vec4(1.0, -1.0, -1.0, 1.0);
        for (int k = 0; k < 4; k++) {
            float ang = PI * 0.5 + sg[k] * a;
            vec2 lp = vec2(rx + legs[k], by + 2.0);
            d = min(d, cap(u, lp, lp + vec2(cos(ang - 0.5 * sg[k]) * 6.5, sin(ang) * 6.5), 1.4));
        }
        d = min(d, cap(u, vec2(rx - 7.0, by - 1.0), vec2(rx - 9.5, by - 3.0), 1.4));
    }
    return d;
}

void main() {
    vec2 q = qt_TexCoord0 * size;
    vec2 R = size;
    float T = clock;
    vec4 col = vec4(0.0);
    float inC = 1.0 - aastep(rr, length(q - entry));
    if (inC > 0.0 && lvl > 0.003) {
        float v = q.y / R.y;
        vec3 g = v < 0.7 ? mix(vec3(0.024, 0.043, 0.122), vec3(0.055, 0.102, 0.247), v / 0.7) : mix(vec3(0.055, 0.102, 0.247), vec3(0.114, 0.176, 0.369), (v - 0.7) / 0.3);
        col = over(col, g, 0.91 * lvl * inC);
        vec2 cs = vec2(30.0);
        vec2 cell = floor(q / cs);
        float h = hash2(cell);
        vec2 sp = (cell + vec2(hash2(cell + 4.1), hash2(cell + 8.3))) * cs;
        float big = h > 0.85 ? 0.8 : 0.5;
        float tw = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(T * (1.5 + mod(floor(h * 4.0), 4.0)) + h * 30.0), 6.0);
        col = over(col, vec3(1.0), tw * 0.8 * lvl * inC * fill(sdBox(q - sp, vec2(big))));
        // moon
        if (moon.w > 0.01) {
            float md = length(q - moon.xy), mr = moon.z;
            float gl = max(0.0, 1.0 - md / (mr * 2.2));
            col.rgb += vec3(1.0, 0.945, 0.788) * gl * gl * 0.55 * moon.w * inC;
            col.a = min(1.0, col.a + gl * gl * 0.3 * moon.w * inC);
            float mb = fill(md - mr);
            float r = clamp(length(q - moon.xy + mr * 0.3) / mr, 0.0, 1.0);
            vec3 mc = r < 0.8 ? mix(vec3(1.0, 0.98, 0.941), vec3(0.965, 0.906, 0.757), r / 0.8) : mix(vec3(0.965, 0.906, 0.757), vec3(0.894, 0.812, 0.612), (r - 0.8) / 0.2);
            vec3 cr = vec3(-0.3, -0.1, 0.16);
            float crat = max(max(fill(length(q - moon.xy - vec2(-0.3, -0.1) * mr) - 0.16 * mr), fill(length(q - moon.xy - vec2(0.25, 0.3) * mr) - 0.12 * mr)), fill(length(q - moon.xy - vec2(0.15, -0.35) * mr) - 0.09 * mr));
            mc = mix(mc, vec3(0.847, 0.753, 0.541), 0.35 * crat);
            col = over(col, mc, mb * moon.w * inC);
        }
        // the sleigh
        vec2 u = (q - pos) / sc;
        if (u.x > -6.0 && u.x < 96.0 && u.y > -30.0 && u.y < 22.0) {
            float d = sleighD(u, T) * sc;
            float inMoon = moon.w > 0.05 ? fill(length(q - moon.xy) - moon.z) * moon.w : 0.0;
            col.rgb += vec3(1.0, 0.886, 0.541) * 0.45 * exp(-max(d, 0.0) / 3.0) * lvl * (1.0 - inMoon) * inC;
            vec3 ink = mix(vec3(1.0, 0.902, 0.659), vec3(0.039, 0.059, 0.133), inMoon);
            col = over(col, ink, fill(d) * lvl * inC);
        }
    }
    // presents
    vec4 D[8] = vec4[8](d0, d1, d2, d3, d4, d5, d6, d7);
    for (int i = 0; i < 8; i++) {
        if (D[i].w < 0.0) continue;
        float z = (3.2 + hash1(float(i) + 3.0) * 2.2) * dropZ;
        vec2 u = rot(-D[i].z) * (q - D[i].xy);
        float a = clamp(1.6 - D[i].w, 0.0, 1.0);
        float box = fill(sdBox(u, vec2(z)));
        int ci = i - (i / 4) * 4;
        vec3 c = ci == 0 ? vec3(0.784, 0.125, 0.173) : ci == 1 ? vec3(0.114, 0.541, 0.235) : ci == 2 ? vec3(0.949, 0.757, 0.306) : vec3(0.29, 0.639, 1.0);
        float rib = max(fill(abs(u.x) - z * 0.2), fill(abs(u.y) - z * 0.2));
        col = over(col, mix(c, vec3(1.0, 0.886, 0.541), rib), box * a);
    }
    fragColor = col * qt_Opacity;
}
