#version 440
// Flow Dither (fx.js:9): a domain-warped noise field, ordered-dithered in 2.5 px cells. The entry
// reveal brightens it in the theme's accent (slightly lighter at the core), the cursor glows in the foreground,
// clicks send a light-accent ring, and hold sweeps red from the left. Colours follow the Omarchy theme.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 entry;
    float m;
    float p;
    float hold;
    float clock;
    float inside;
    vec2 cursor;
    float lvl;
    vec4 cMuted; vec4 cAcc; vec4 cYel; vec4 cOra; vec4 cRed; vec4 cFg;
    vec4 w0; vec4 w1; vec4 w2; vec4 w3;   // click waves: x, y, age 0..1 (<0 none), -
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
// signed fbm (perlin-like, about -0.9..0.9), o octaves
float fbmS(vec2 p, int o) { float s = 0.0, a = 0.5; for (int i = 0; i < 4; i++) { if (i >= o) break; s += a * snoise(p) * 0.7; p = p * 2.03 + 17.1; a *= 0.5; } return s; }
float bayer8(vec2 c) {   // ordered-dither threshold 0..1 for cell c
    ivec2 p = ivec2(mod(c, 8.0)); int v = 0;
    for (int i = 0; i < 3; i++) { int bx = (p.x >> i) & 1, by = (p.y >> i) & 1; v = v * 4 + ((bx ^ by) * 2 + by); }
    return (float(v) + 0.5) / 64.0;
}
float holdOf(float hold, float x, float w, float n, float band) {
    if (hold <= 0.0) return 0.0;
    return clamp((hold * (1.0 + band) - x / w + (n - 0.5) * 0.25) / band, 0.0, 1.0);
}

void main() {
    vec2 q = qt_TexCoord0 * size;
    float cs = 2.5;
    vec2 cell = floor(q / cs);
    vec2 c = (cell + 0.5) * cs;
    float T = clock, sc = 0.0052 * 1.6;
    vec2 uv = c * sc;
    float wx = fbmS(uv + vec2(T * 0.08, 3.1), 2), wy = fbmS(uv + vec2(-2.3, -T * 0.07), 2);
    float n = clamp(0.5 + fbmS(uv + vec2(1.7 * wx + T * 0.05, 1.7 * wy - T * 0.035), 3) * 1.25, 0.0, 1.0);
    float d = (0.02 + 0.22 * smoothstep(0.55, 0.92, n)) * lvl;
    vec3 col = cMuted.rgb;
    if (inside > 0.5) {
        vec2 dv = c - cursor; float qq = dot(dv, dv);
        float k = 0.34 * exp(-qq / 3200.0);
        if (k > d) { d = max(d, k + d * 0.5); if (k > 0.1) col = cFg.rgb; }
    }
    float cv = coverOf(c, entry, p, m, n, 0.42, 0.5);
    if (cv > 0.0) { float de = cv * (0.5 + 0.5 * n) + (cv > 0.97 ? 0.3 : 0.0); if (de > d) { d = de; col = de > 0.92 ? mix(cAcc.rgb, cFg.rgb, 0.22) : cAcc.rgb; } }
    float hc = holdOf(hold, c.x, size.x, n, 0.25);
    if (hc > 0.0) { float dh = hc * (0.75 + 0.25 * n) + 0.2; if (dh > d) { d = dh; col = cRed.rgb; } }
    vec4 W[4] = vec4[4](w0, w1, w2, w3);
    for (int i = 0; i < 4; i++) {
        float u = W[i].z; if (u < 0.0 || u > 1.0) continue;
        float dd = length(c - W[i].xy), R = eout(u) * m * 2.2;
        float k = exp(-pow((dd - R) / (8.0 + 34.0 * u), 2.0)) * (1.0 - u) * (0.7 + 0.5 * n);
        if (k > 0.05 && k > d) { d = k; if (k > 0.3) col = mix(cAcc.rgb, cFg.rgb, 0.45); }
    }
    float on = d > bayer8(cell) ? 1.0 : 0.0;
    fragColor = vec4(col, 1.0) * on * qt_Opacity;
}
