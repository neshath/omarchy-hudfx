#version 440
// Arcade (fx2.js:243): an 80s brick-breaker inside the control. Hovering builds the wall from the entry
// point; the cursor is the paddle; the ball breaks bricks (state from QML); hold cycles the colours and
// fills a power bar; scanlines over everything.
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
    float cyc;
    vec4 grid;        // ox, oy, cols, rows
    vec4 mask;        // alive bits, 20 per component
    vec4 ball;        // x, y, playing (0/1), paddle x
    vec4 tr0; vec4 tr1; vec4 tr2;   // trail positions (x, y) pairs, oldest first
    float flash;
    vec4 c0; vec4 c1; vec4 c2; vec4 c3; vec4 c4; vec4 c5; vec4 c6; vec4 cFg; vec4 cAcc; vec4 cBg3;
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

vec3 pal(float i) { int k = int(mod(i, 7.0)); return k == 0 ? c0.rgb : k == 1 ? c1.rgb : k == 2 ? c2.rgb : k == 3 ? c3.rgb : k == 4 ? c4.rgb : k == 5 ? c5.rgb : c6.rgb; }
float inRect(vec2 q, vec2 o, vec2 s) { return step(o.x, q.x) * step(q.x, o.x + s.x) * step(o.y, q.y) * step(q.y, o.y + s.y); }
void main() {
    vec2 q = qt_TexCoord0 * size;
    vec4 col = vec4(0.0);
    float lv = max(p, hold);
    col = over(col, cBg3.rgb, 0.55 * lv);
    // bricks
    float i = floor((q.x - grid.x) / 12.0), j = floor((q.y - grid.y) / 6.0);
    if (i >= 0.0 && j >= 0.0 && i < grid.z && j < grid.w) {
        float k = j * grid.z + i;
        float comp = floor(k / 20.0), bit = mod(k, 20.0);
        float mv = comp < 0.5 ? mask.x : comp < 1.5 ? mask.y : comp < 2.5 ? mask.z : mask.w;
        bool alive = mod(floor(mv / exp2(bit)), 2.0) > 0.5;
        vec2 bo = vec2(grid.x + i * 12.0, grid.y + j * 6.0);
        float cv = max(coverOf(bo + vec2(6.0, 3.0), entry, p, m, 0.5, 0.4, 0.0), hold);
        if (alive && cv >= 0.02) {
            float sc = eout(clamp(cv * 1.4, 0.0, 1.0));
            vec2 bs = vec2(max(2.0, floor(10.0 * sc / 2.0 + 0.5) * 2.0), max(2.0, floor(4.0 * sc / 2.0 + 0.5) * 2.0));
            vec2 o = bo + (vec2(10.0, 4.0) - bs) * 0.5;
            if (inRect(q, o, bs) > 0.5) {
                vec3 c = pal(j * 2.0 + floor(i / 3.0) + cyc);
                if (q.y < o.y + 1.0) c = mix(c, vec3(1.0), 0.4);
                else if (q.y > o.y + bs.y - 1.0) c = mix(c, vec3(0.0), 0.3);
                col = over(col, c, 1.0);
            }
        }
    }
    if (ball.z > 0.5) {
        vec2 T[5] = vec2[5](tr0.xy, tr0.zw, tr1.xy, tr1.zw, tr2.xy);
        for (int t = 0; t < 5; t++) col = over(col, cFg.rgb, float(t + 1) / 10.0 * inRect(q, floor(T[t]), vec2(3.0)));
        vec2 b = floor(ball.xy);
        col.rgb += c4.rgb * 0.5 * exp(-length(q - b - 1.5) / 3.0);
        col = over(col, vec3(1.0), inRect(q, b, vec2(3.0)));
        float padY = size.y - 5.0, px = floor(ball.w);
        if (inRect(q, vec2(px, padY), vec2(22.0, 3.0)) > 0.5) col = over(col, (q.x < px + 3.0 || q.x > px + 19.0) ? cAcc.rgb : cFg.rgb, 1.0);
    }
    if (hold > 0.0) {
        float segs = floor((size.x - 8.0) / 6.0), k = floor((q.x - 4.0) / 6.0);
        if (k >= 0.0 && k < segs && inRect(q, vec2(4.0 + k * 6.0, size.y - 2.0), vec2(4.0, 2.0)) > 0.5)
            col = k / segs < hold ? over(col, pal(k + cyc), 1.0) : over(col, cFg.rgb, 0.15);
    }
    if (lv > 0.0 && mod(q.y - 1.0, 3.0) < 1.0) col = over(col, vec3(0.0), 0.16 * min(1.0, lv * 3.0));
    if (flash > 0.0) col = over(col, vec3(1.0), 0.35 * flash);
    fragColor = col * qt_Opacity;
}
