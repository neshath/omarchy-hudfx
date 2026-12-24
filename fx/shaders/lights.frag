#version 440
// String Lights (fx3.js:61): a garland along the top edge. Bulbs appear from the entry point, chase,
// swing (angles from QML), glow, and flash outward from a click. Hold turns every bulb on.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 entry;
    float m;          // reveal normaliser (max corner distance)
    float p;          // reveal 0..1
    float lvl;
    float hold;
    float clock;
    float flashAge;   // seconds since the last flash (large = none)
    vec2 flashPos;
    float seg;        // wire segment length
    float sag;
    float intensity;
    vec4 th0; vec4 th1; vec4 th2; vec4 th3; vec4 th4; vec4 th5; vec4 th6; vec4 th7;   // swing per bulb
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

const vec3 C0 = vec3(1.0, 0.29, 0.29), C1 = vec3(0.949, 0.757, 0.306), C2 = vec3(0.31, 0.816, 0.435),
           C3 = vec3(0.29, 0.639, 1.0), C4 = vec3(1.0, 0.553, 0.882);
vec3 bulbCol(int k) { int i = k - (k / 5) * 5; return i == 0 ? C0 : i == 1 ? C1 : i == 2 ? C2 : i == 3 ? C3 : C4; }
float yAt(float X) { float t = mod(X, seg) / seg; return 2.0 + sag * 4.0 * t * (1.0 - t); }

void main() {
    vec2 q = qt_TexCoord0 * size;
    vec4 col = vec4(0.0);
    if (lvl < 0.004) { fragColor = col; return; }
    vec4 TH[8] = vec4[8](th0, th1, th2, th3, th4, th5, th6, th7);

    col = over(col, vec3(0.016, 0.024, 0.05), 0.4 * lvl);
    if (hold > 0.0) col = add(col, vec3(0.949, 0.757, 0.306), 0.22 * hold * (1.0 - q.y / size.y));
    // wire
    float wd = abs(q.y - yAt(q.x));
    col = over(col, vec3(0.059, 0.267, 0.137), 0.95 * lvl * (1.0 - smoothstep(0.35, 1.0, wd)));

    float chase = floor(clock * (4.0 + hold * 10.0));
    int kc = int(floor((q.x - 8.0) / 15.0 + 0.5));
    int nb = int(floor((size.x - 12.0 - 8.0) / 15.0)) + 1;
    vec4 glow = vec4(0.0);
    for (int dk = -2; dk <= 2; dk++) {
        int k = kc + dk;
        if (k < 0 || k >= nb || k >= 32) continue;
        float X = 8.0 + 15.0 * float(k);
        float t = mod(X, seg) / seg, sl = sag * 4.0 * (1.0 - 2.0 * t) / seg;
        vec2 b = vec2(X, yAt(X));
        float d = length(vec2(X, size.y * 0.5) - entry) / m;
        float v = hold > 0.0 ? 1.0 : clamp((p * 1.5 - d) / 0.5 * 1.3, 0.0, 1.0);
        if (v < 0.05) continue;
        float th = TH[k / 4][k - (k / 4) * 4];
        float br = mod(float(k) + chase, 3.0) < 0.5 ? 1.0 : 0.4;
        br = mix(br, 1.0, hold) * (0.86 + 0.14 * sin(clock * 9.0 + hash1(float(k)) * 6.0));
        float fu = flashAge - length(b - flashPos) / 650.0;
        float fl = (fu >= 0.0 && fu < 0.4) ? 1.0 - fu / 0.4 : 0.0;
        br = min(1.35, br + fl);
        vec3 c = mix(bulbCol(k), vec3(1.0), fl * 0.75);
        // glow pool under the bulb
        float gs = (36.0 + 12.0 * hold) * 0.5;
        float gr = length(q - b - vec2(0.0, 9.0)) / gs;
        glow = add(glow, c, 0.5 * v * br * lvl * pow(max(0.0, 1.0 - gr), 2.0) * intensity);
        // bulb body in its own swung frame
        float sc = eout(clamp(v * 1.6, 0.0, 1.0));
        vec2 u = rot(-(atan(sl) * 0.5 + th)) * (q - b) / max(sc, 0.05);
        float sock = fill(sdBox(u - vec2(0.0, 1.2), vec2(1.7, 1.7)));
        col = over(col, vec3(0.114, 0.169, 0.129), sock * lvl);
        float e = sdEllipse(u - vec2(0.0, 7.4), vec2(3.0, 4.6));
        float body = fill(e * sc);
        float rg = clamp(length(u - vec2(-0.8, 5.2)) / 4.8, 0.0, 1.0);
        vec3 bc = rg < 0.45 ? mix(mix(c, vec3(1.0), 0.8), c, rg / 0.45)
                            : mix(c, c * (1.0 - max(0.1, 0.5 - 0.35 * br)), (rg - 0.45) / 0.55);
        glow = add(glow, c, exp(-max(e, 0.0) * sc / 2.5) * 0.35 * br * lvl * (1.0 - body));
        col = over(col, bc, body * lvl);
        float hl = fill(sdEllipse(rot(0.3) * (u - vec2(-1.0, 5.8)), vec2(0.7, 1.5)) * sc);
        col = over(col, vec3(1.0), hl * 0.75 * min(1.0, br) * lvl);
    }
    col.rgb += glow.rgb;
    col.a = min(1.0, max(col.a, max(glow.r, max(glow.g, glow.b)) * 0.7));
    fragColor = col * qt_Opacity;
}
