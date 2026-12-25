#version 440
// Crystal Jade (fx2.js:304): the control crystallises into faceted translucent jade, facet by facet
// outward from the entry point. Facets catch the cursor's light, a click sends a refraction wave, hold
// glows from within until it flares.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 entry;
    float m;
    float g;          // growth 0..1.25
    float hold;
    float glow;       // hold + flare glow
    float clock;
    float seed;
    vec2 light;       // light position
    float flash;
    vec4 cJade;
    vec4 wv0; vec4 wv1; vec4 wv2;   // waves: x, y, age s (<0 none)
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

vec2 grid() { return vec2(max(2.0, floor(size.x / 13.0 + 0.5)), max(2.0, floor(size.y / 13.0 + 0.5))); }
vec2 vtx(vec2 ij) {
    vec2 G = grid(), cs = size / G;
    vec2 p = ij * cs;
    vec2 jit = vec2(hash2(ij + seed), hash2(ij + seed + 31.7)) - 0.5;
    if (ij.x > 0.0 && ij.x < G.x) p.x += jit.x * cs.x * 0.7;
    if (ij.y > 0.0 && ij.y < G.y) p.y += jit.y * cs.y * 0.7;
    return p;
}
float cross2(vec2 a, vec2 b) { return a.x * b.y - a.y * b.x; }
bool inTri(vec2 p, vec2 a, vec2 b, vec2 c) {
    float d1 = cross2(b - a, p - a), d2 = cross2(c - b, p - b), d3 = cross2(a - c, p - c);
    bool neg = d1 < 0.0 || d2 < 0.0 || d3 < 0.0, pos = d1 > 0.0 || d2 > 0.0 || d3 > 0.0;
    return !(neg && pos);
}
void main() {
    vec2 q = qt_TexCoord0 * size;
    vec4 col = vec4(0.0);
    if (g <= 0.0) { fragColor = col; return; }
    vec2 G = grid(), cs = size / G;
    vec2 cc = floor(q / cs);
    vec2 A, B, C, id; bool found = false;
    for (int dy = -1; dy <= 1 && !found; dy++) for (int dx = -1; dx <= 1 && !found; dx++) {
        vec2 ij = cc + vec2(float(dx), float(dy));
        if (ij.x < 0.0 || ij.y < 0.0 || ij.x >= G.x || ij.y >= G.y) continue;
        vec2 a = vtx(ij), b = vtx(ij + vec2(1, 0)), c = vtx(ij + vec2(1, 1)), d = vtx(ij + vec2(0, 1));
        bool diag = hash2(ij + seed * 1.7) < 0.5;
        vec2 t0a = a, t0b = b, t0c = diag ? c : d, t1a = diag ? a : b, t1b = c, t1c = d;
        if (inTri(q, t0a, t0b, t0c)) { A = t0a; B = t0b; C = t0c; id = ij * 2.0; found = true; }
        else if (inTri(q, t1a, t1b, t1c)) { A = t1a; B = t1b; C = t1c; id = ij * 2.0 + vec2(1.0, 0.0); found = true; }
    }
    if (!found) { fragColor = col; return; }
    vec2 cen = (A + B + C) / 3.0;
    float d = length(cen - entry) / m;
    float k = clamp((g - d) / 0.22, 0.0, 1.0);
    if (k <= 0.0) { fragColor = col; return; }
    float sc = eout(k);
    vec2 u = cen + (q - cen) / max(sc, 0.01);
    if (!inTri(u, A, B, C)) { fragColor = col; return; }
    // jade body (warped noise)
    vec2 tp = q + seed * vec2(13.0, 7.0);
    float w = fbmS(tp * vec2(0.015, 0.03), 3) * 30.0;
    float v = clamp(0.5 + fbmS((tp + w) * vec2(0.02, 0.05), 4) * 1.3, 0.0, 1.0);
    vec3 deep = vec3(0.043, 0.208, 0.149), mid = mix(cJade.rgb, vec3(0.184, 0.604, 0.424), 0.5), lite = vec3(0.788, 0.961, 0.875);
    vec3 body = v < 0.55 ? mix(deep, mid, v / 0.55) : mix(mid, lite, (v - 0.55) / 0.45 * 0.8);
    col = over(col, body, 0.92);
    // facet lighting
    vec3 nrm = normalize(vec3((hash2(id + seed * 3.3) - 0.5) * 2.1, (hash2(id + seed * 5.1) - 0.5) * 2.1, 1.0));
    vec3 L = normalize(vec3(light - cen, 46.0));
    float dif = max(0.0, dot(nrm, L));
    vec3 H = normalize(L + vec3(0.0, 0.0, 1.0));
    float spec = pow(max(0.0, dot(nrm, H)), 28.0);
    float wv = 0.0;
    vec4 WV[3] = vec4[3](wv0, wv1, wv2);
    for (int i = 0; i < 3; i++) { if (WV[i].z < 0.0 || WV[i].z > 1.0) continue; float rr = WV[i].z * 230.0, dd = length(cen - WV[i].xy); wv += exp(-pow(dd - rr, 2.0) / 120.0) * (1.0 - WV[i].z); }
    float mm = clamp(0.5 + fbmS(cen * vec2(0.02, 0.05), 3) * 1.6, 0.0, 1.0);
    float b = clamp(0.02 + pow(dif, 1.6) * 0.8 + mm * 0.16 + glow * 0.35 + wv * 0.7, 0.0, 1.0);
    vec3 dp = vec3(0.031, 0.157, 0.114), lt = vec3(0.847, 0.984, 0.914);
    vec3 fc = b < 0.55 ? mix(dp, cJade.rgb, b / 0.55) : mix(cJade.rgb, lt, (b - 0.55) / 0.45 * 0.85);
    col = over(col, fc, 0.62 + 0.25 * (1.0 - k));
    col = over(col, vec3(1.0), clamp(spec * 0.9 + wv * 0.35, 0.0, 1.0));
    // facet edges
    float ed = min(min(sdSegment(u, A, B), sdSegment(u, B, C)), sdSegment(u, C, A)) * sc;
    col = over(col, vec3(0.894, 1.0, 0.949), clamp(0.16 + dif * 0.25 + wv * 0.5 + glow * 0.3, 0.0, 1.0) * k * (1.0 - smoothstep(0.0, 0.7, ed)));
    // inner light
    float lr = length(q - light) / (60.0 + glow * 120.0);
    col.rgb += vec3(0.839, 1.0, 0.918) * (0.28 + glow * 0.35) * max(0.0, 1.0 - lr) * 0.8;
    if (glow > 0.0) {
        vec2 c2 = size * 0.5; vec2 dv = q - c2;
        float a = atan(dv.y, dv.x) - clock * 0.35;
        float rk = abs(mod(a + PI / 9.0, 2.0 * PI / 9.0) - PI / 9.0);
        col.rgb += vec3(0.91, 1.0, 0.957) * 0.16 * glow * (1.0 - smoothstep(0.0, 0.05, rk * length(dv) / max(length(size), 1.0) * 6.0)) * max(0.0, 1.0 - length(dv) / (length(size) * 0.6));
    }
    // vertex sparkles
    vec2 vn = floor(q / cs + 0.5);
    vec2 vp = vtx(vn);
    float hv = hash2(vn + seed * 9.1);
    if (hv < 0.35 && length(vp - entry) / m < g) {
        float tw = pow(0.5 + 0.5 * sin(clock * (1.6 + mod(floor(hv * 50.0), 5.0) * 0.4) + hv * 40.0), 6.0) * min(1.0, g) * (0.6 + hold * 0.8);
        if (tw > 0.08) col = over(col, vec3(1.0), tw * star4(q - vp, 2.5 + tw * 4.0));
    }
    // rim: light top-left, dark bottom-right
    col = over(col, vec3(0.925, 1.0, 0.965), 0.45 * min(1.0, g) * max(1.0 - smoothstep(0.0, 1.0, q.x), 1.0 - smoothstep(0.0, 1.0, q.y)));
    col = over(col, vec3(0.0), 0.35 * max(1.0 - smoothstep(0.0, 1.0, size.x - q.x), 1.0 - smoothstep(0.0, 1.0, size.y - q.y)));
    if (flash > 0.0) col = over(col, vec3(0.949, 1.0, 0.973), 0.55 * flash);
    fragColor = col * qt_Opacity;
}
