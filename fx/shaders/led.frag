#version 440
// LED Matrix (fx.js:278): a 6 px LED grid. Hovering lights a soft spot that follows the cursor, a click
// sends a ring through the matrix, hold fills it red from the left; stray LEDs twinkle.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 origin;      // cursor when inside, else entry
    float p;
    float hold;
    float clock;
    float m;
    float lvl;
    vec4 c0; vec4 c1; vec4 c2; vec4 c3; vec4 cFg;
    vec4 r0; vec4 r1; vec4 r2; vec4 r3;   // rings: x, y, age 0..1 (<0 none)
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

vec3 ledCol(int ci) { return ci == 0 ? c0.rgb : ci == 1 ? c1.rgb : ci == 2 ? c2.rgb : c3.rgb; }
float ledVal(vec2 ij, out int ci) {
    const float P = 6.0;
    vec2 X = (ij + 0.5) * P;
    float t = 0.0; ci = 0;
    if (hash2(ij + floor(clock * 5.0) * 17.31) > 0.994) { t = 0.3 * lvl; ci = 2; }
    float d = length(X - origin), s = 16.0 + 70.0 * p;
    float v = p * (0.1 + 0.5 * exp(-d * d / (2.0 * s * s))) + 0.05 * p * sin(X.x * 0.07 + X.y * 0.05 - clock * 8.0);
    if (v > t) { t = v; ci = 0; }
    if (hold > 0.0 && X.x / size.x < hold) { t = 1.0; ci = 3; }
    vec4 RG[4] = vec4[4](r0, r1, r2, r3);
    for (int i = 0; i < 4; i++) {
        float u = RG[i].z; if (u < 0.0 || u > 1.0) continue;
        float R = eout(u) * m * 1.6, dd = length(X - RG[i].xy);
        float k = exp(-pow((dd - R) / 9.0, 2.0)) * (1.0 - u);
        if (k > t) { t = k; ci = 1; }
    }
    return t;
}
void main() {
    vec2 q = qt_TexCoord0 * size;
    const float P = 6.0;
    vec2 ij = floor(q / P);
    vec2 l = q - ij * P;
    vec4 col = vec4(0.0);
    // unlit LED dots
    float dotm = fill(max(abs(l.x - 3.0), abs(l.y - 3.0)) - 1.0);
    col = over(col, cFg.rgb, 0.055 * dotm * lvl);
    int ci;
    float b = ledVal(ij, ci);
    if (b > 0.04) {
        float sq = fill(max(abs(l.x - 3.0), abs(l.y - 3.0)) - 1.5);
        col = over(col, ledCol(ci), clamp(b, 0.0, 1.0) * sq);
    }
    // glow from bright neighbours
    vec3 glow = vec3(0.0);
    for (int dy = -2; dy <= 2; dy++) for (int dx = -2; dx <= 2; dx++) {
        vec2 nb = ij + vec2(float(dx), float(dy));
        int cj; float bn = ledVal(nb, cj);
        if (bn < 0.5) continue;
        float r = length(q - (nb + 0.5) * P) / 12.0;
        float g = r < 0.35 ? mix(0.9, 0.28, r / 0.35) : mix(0.28, 0.0, clamp((r - 0.35) / 0.65, 0.0, 1.0));
        glow += ledCol(cj) * g * (bn - 0.4) * 0.7;
    }
    col.rgb += glow;
    col.a = min(1.0, col.a + max(glow.r, max(glow.g, glow.b)) * 0.8);
    fragColor = col * qt_Opacity;
}
