#version 440
// Thermal heat field, one step: heat rises and spreads from below, decays, and is fed by the cursor
// (a moving torch), clicks, the entry reveal and the hold sweep.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 grid;        // cells
    vec2 size;        // px
    vec2 entry;
    float m;
    float p;
    float hold;
    float clock;
    float inside;
    vec2 cursor;
    float torch;      // cursor heat this step
    vec4 click;       // x, y, amount (this step only)
    float reset;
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

float H(vec2 uv) { return texture(prev, uv).r; }
void main() {
    if (reset > 0.5) { fragColor = vec4(0.0); return; }
    vec2 uv = qt_TexCoord0, px = 1.0 / grid;
    vec2 cell = floor(uv * grid);
    uv = (cell + 0.5) * px;
    float h = H(uv) * 0.52 + H(uv + vec2(0.0, px.y)) * 0.2 + H(uv - vec2(0.0, px.y)) * 0.06 + (H(uv - vec2(px.x, 0.0)) + H(uv + vec2(px.x, 0.0))) * 0.11;
    h *= 0.982;
    vec2 q = uv * size, cs = size / grid;
    if (inside > 0.5 && torch > 0.0) { vec2 d = (q - cursor) / cs; h += torch * exp(-dot(d, d) / pow(9.0 / cs.x, 2.0)); }
    if (click.z > 0.0) { vec2 d = (q - click.xy) / cs; h += click.z * exp(-dot(d, d) / pow(16.0 / cs.x, 2.0)); }
    float fl = 0.85 + 0.15 * sin(clock * 17.0);
    float n = 0.5 + 0.5 * snoise(vec2(q.x * 0.05, q.y * 0.05 + clock)) * 0.7;
    float w = coverOf(q, entry, p, m, n, 0.5, 0.6);
    float t = 0.52 * p * fl * w;
    if (w > 0.0 && h < t) h += (t - h) * 0.16;
    float hn = 0.5 + 0.5 * snoise(vec2(q.x * 0.06 - clock, q.y * 0.06)) * 0.7;
    float hw = holdOf(hold, q.x, size.x, hn, 0.25);
    if (hw > 0.0) { float th = (0.5 + 0.62 * hold) * hw; if (h < th) h += (th - h) * 0.3; }
    fragColor = vec4(clamp(h, 0.0, 1.5), 0.0, 0.0, 1.0);
}
