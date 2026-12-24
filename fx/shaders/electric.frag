#version 440
// Electric (fx2.js:197): arcs crawl along the inside of the border, the cursor throws sparks to the
// border, a click strikes bolts and flashes, hold charges more arcs and cross-bolts.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float lvl;        // max(p, hold)
    float bg;         // background tint alpha
    float hold;
    float clock;
    float flash;
    vec4 cCyn; vec4 cBlu;
    vec4 ar0; vec4 ar1; vec4 ar2; vec4 ar3; vec4 ar4;   // arcs: (s, len) pairs
    vec4 za0; vec4 za1; vec4 za2; vec4 za3; vec4 za4; vec4 za5;   // zaps: x1, y1, x2, y2
    vec4 zb0; vec4 zb1; vec4 zb2; vec4 zb3; vec4 zb4; vec4 zb5;   // zaps: fade 0..1 (<=0 none), width k, seed, blue (0/1)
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

const float INS = 1.5;
vec2 RW() { return size - 2.0 * INS; }
float PER() { vec2 r = RW(); return 2.0 * (r.x + r.y); }
float paramOf(vec2 q, out float ed) {
    vec2 r = RW(); float x = INS, y = INS;
    float dt = abs(q.y - y), dr = abs(q.x - (x + r.x)), db = abs(q.y - (y + r.y)), dl = abs(q.x - x);
    ed = min(min(dt, dr), min(db, dl));
    if (ed == dt) return clamp(q.x - x, 0.0, r.x);
    if (ed == dr) return r.x + clamp(q.y - y, 0.0, r.y);
    if (ed == db) return r.x + r.y + clamp(x + r.x - q.x, 0.0, r.x);
    return 2.0 * r.x + r.y + clamp(y + r.y - q.y, 0.0, r.y);
}
// glow stroke: halo in colour c (width 4.4k with a soft blur) and a white core
void stroke(inout vec4 col, float d, float k, vec3 c, float a) {
    col.rgb += c * a * (0.4 * (1.0 - smoothstep(0.0, 2.2 * k, d)) + 0.55 * exp(-d / (4.0 * k)));
    col.a = min(1.0, col.a + a * 0.5 * exp(-d / (3.0 * k)));
    col = over(col, vec3(1.0), 0.95 * a * (1.0 - smoothstep(0.2, 0.45 * sqrt(k) + 0.3, d)));
}
float jag(float t, float seed, float T) {   // jitter for a bolt / arc, -1..1
    return snoise(vec2(t * 7.0 + seed, floor(T * 30.0) * 0.37)) * 0.6 + snoise(vec2(t * 19.0 - seed, floor(T * 30.0) * 0.71)) * 0.3;
}
void main() {
    vec2 q = qt_TexCoord0 * size;
    vec4 col = vec4(0.0);
    col = over(col, cBlu.rgb, bg);
    // border glow line
    vec2 e = min(q, size - q);
    float bd = abs(min(e.x, e.y) - 1.0);
    stroke(col, bd, 0.6, cCyn.rgb, 0.4 * lvl);
    // crawling arcs
    float ed; float sq = paramOf(q, ed);
    float P = PER();
    vec4 AR[5] = vec4[5](ar0, ar1, ar2, ar3, ar4);
    float T = clock;
    for (int i = 0; i < 10; i++) {
        vec4 a = AR[i / 2];
        float s0 = (i - (i / 2) * 2) == 0 ? a.x : a.z, len = (i - (i / 2) * 2) == 0 ? a.y : a.w;
        if (len <= 0.0) continue;
        float t = mod(sq - s0, P);
        if (t > len) continue;
        float j = jag(t / 5.0, float(i) * 3.3, T) * 3.5 * sin(PI * t / len);
        float d = abs(ed - (j + 0.0));
        stroke(col, d, 1.0 + hold * 0.6, cCyn.rgb, 0.9);
    }
    // zaps
    vec4 ZA[6] = vec4[6](za0, za1, za2, za3, za4, za5);
    vec4 ZB[6] = vec4[6](zb0, zb1, zb2, zb3, zb4, zb5);
    for (int i = 0; i < 6; i++) {
        float f = ZB[i].x; if (f <= 0.0) continue;
        vec2 A = ZA[i].xy, B = ZA[i].zw, ab = B - A;
        float L = length(ab); if (L < 1.0) continue;
        vec2 dir = ab / L, nrm = vec2(-dir.y, dir.x);
        float t = clamp(dot(q - A, dir) / L, 0.0, 1.0);
        float off = jag(t * L / 12.0, ZB[i].z, T) * L * 0.16 * sin(PI * t);
        float d = length(q - (A + dir * t * L + nrm * off));
        stroke(col, d, ZB[i].y, ZB[i].w > 0.5 ? cBlu.rgb : cCyn.rgb, f);
    }
    if (flash > 0.0) col = over(col, vec3(1.0), 0.5 * flash * flash);
    fragColor = col * qt_Opacity;
}
