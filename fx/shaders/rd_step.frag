#version 440
// Reaction-diffusion (Gray-Scott), one step (fx.js:116). Covered cells run coral-growth parameters and
// get random seeds; uncovered cells decay. The hold mask is kept in the blue channel for colouring.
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
    vec4 u0;          // click: x, y, live
    vec4 u1;          // entry seed: x, y, live
    float reset;
    float first;
    float stepIndex;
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

vec2 S(vec2 uv) { return texture(prev, uv).rg; }
void main() {
    vec2 px = 1.0 / grid;
    vec2 cell = floor(qt_TexCoord0 * grid);
    vec2 uv = (cell + 0.5) * px;
    if (reset > 0.5) { fragColor = vec4(1.0, 0.0, 0.0, 1.0); return; }
    vec2 c = S(uv);
    vec2 lap = 0.2 * (S(uv + vec2(px.x, 0.0)) + S(uv - vec2(px.x, 0.0)) + S(uv + vec2(0.0, px.y)) + S(uv - vec2(0.0, px.y)))
             + 0.05 * (S(uv + px) + S(uv - px) + S(uv + vec2(px.x, -px.y)) + S(uv + vec2(-px.x, px.y))) - c;
    vec2 q = uv * size;
    float M = coverOf(q, entry, p, m, 0.5, 0.4, 0.0);
    float hm = holdOf(hold, q.x, size.x, 0.5, 0.2);
    if (hm > 0.0) M = 1.0;
    float f = mix(0.018, 0.0545, M), k = mix(0.075, 0.062, M);
    float a = c.x, b = c.y, abb = a * b * b;
    a = clamp(a + lap.x - abb + f * (1.0 - a), 0.0, 1.0);
    b = clamp(b + 0.5 * lap.y + abb - (k + f) * b, 0.0, 1.0);
    if (first > 0.5) {
        // random seeds inside the covered area, more while holding
        vec2 blob = floor(cell / 3.0);
        float r = hash2(blob + floor(clock * 20.0) * 3.17);
        float rate = (0.7 * p + 3.0 * hold) / max(1.0, grid.x * grid.y / 9.0);
        if (r < rate && (M > 0.6 || hm > 0.0)) b = 1.0;
        if (u1.z > 0.5 && length((q - u1.xy) / (size / grid)) < 2.5) b = 1.0;
        if (u0.z > 0.5 && length((q - u0.xy) / (size / grid)) < 3.2) b = 1.0;
    }
    fragColor = vec4(a, b, max(hm, texture(prev, uv).b * 0.9), 1.0);
}
