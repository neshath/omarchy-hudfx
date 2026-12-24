#version 440
// Ink Bleed (fx.js:52), one step: ink (R) and red ink (G) are carried by a curl-noise current (pushed by
// the cursor), soften and slowly fade; the reveal feeds ink, hold feeds red, clicks splat.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 grid;
    vec2 size;
    vec2 entry;
    float m;
    float p;
    float hold;
    float clock;
    float inside;
    vec2 cursor;
    vec2 vel;
    vec4 u0;          // splat: x, y, amount, red (0/1)
    vec4 u1;          // dt, fade (0/1), cursor trail amount, -
    float reset;
    float first;
};
layout(binding = 1) uniform sampler2D prev;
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

float ps(vec2 q, float T) { float sc = 0.0055; return snoise(q * sc + vec2(T * 0.05, -T * 0.02)) * 0.7 + 0.45 * snoise(q * sc * 2.3 + vec2(-T * 0.07, 9.1)) * 0.7; }
void main() {
    vec2 px = 1.0 / grid;
    vec2 cell = floor(qt_TexCoord0 * grid);
    vec2 uv = (cell + 0.5) * px;
    if (reset > 0.5) { fragColor = vec4(0.0, 0.0, 0.0, 1.0); return; }
    vec2 q = uv * size, cs = size / grid;
    float T = clock, dt = u1.x;
    float K = 1500.0;
    vec2 v = vec2(ps(q + vec2(0.0, cs.y), T) - ps(q - vec2(0.0, cs.y), T), -(ps(q + vec2(cs.x, 0.0), T) - ps(q - vec2(cs.x, 0.0), T))) * K;
    if (inside > 0.5) { vec2 d = (q - cursor) / cs; float dd = dot(d, d); if (dd < 400.0) v += vel * exp(-dd / 70.0) * 0.55; }
    vec2 src = uv - v * dt / size;
    vec2 a = texture(prev, src).rg * 0.6 + (texture(prev, src + vec2(px.x, 0.0)).rg + texture(prev, src - vec2(px.x, 0.0)).rg + texture(prev, src + vec2(0.0, px.y)).rg + texture(prev, src - vec2(0.0, px.y)).rg) * 0.1;
    float D = a.x * 0.997, R = a.y * 0.992;
    if (u1.y > 0.5) { D *= 0.955; R *= 0.96; }
    float n = 0.5 + ps(q, T) * 0.8;
    float c = coverOf(q, entry, p, m, n, 0.5, 0.7);
    if (c > 0.0) { float tg = c * 0.9; if (D < tg) D += (tg - D) * 0.22; }
    float hc = holdOf(hold, q.x, size.x, n, 0.25);
    if (hc > 0.0 && R < hc) R += (hc - R) * 0.3;
    if (first > 0.5) {
        if (u0.z > 0.0) { vec2 d = (q - u0.xy) / 13.0; float s = u0.z * exp(-dot(d, d)) * step(dot(d, d), 4.0); if (u0.w > 0.5) R += s; else D += s; }
        if (u1.z > 0.0) { vec2 d = (q - cursor) / 5.0; D += u1.z * exp(-dot(d, d)) * step(dot(d, d), 4.0); }
    }
    fragColor = vec4(D, R, 0.0, 1.0);
}
