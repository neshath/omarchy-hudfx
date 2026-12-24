#version 440
// ASCII Stream (fx.js:355): a 7x12 character grid. Drifting noise leaves faint glyphs; the reveal from
// the entry point ramps the characters up to solid accent cells; hold turns them red from the left;
// clicks send a ring of random foreground characters.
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
    float lvl;
    vec4 cMut; vec4 cAcc; vec4 cRed; vec4 cFg;
    vec4 w0; vec4 w1; vec4 w2;   // waves: x, y, age 0..1 (<0 none)
};
layout(binding = 1) uniform sampler2D atlas;   // ramp " .,:;-=+*#%@", 12 cells of 7x12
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
    vec2 cs = vec2(7.0, 12.0);
    vec2 cell = floor(q / cs), l = q - cell * cs;
    vec2 c = cell * cs + cs * 0.5;
    float T = clock;
    float n = 0.5 + 0.5 * snoise(vec2(c.x * 0.011 - T * 0.55, c.y * 0.028 + T * 0.06)) * 0.7 + 0.25 * snoise(vec2(c.x * 0.03 + T * 0.3, c.y * 0.05)) * 0.7;
    float a = smoothstep(0.72, 1.0, n) * 0.3 * lvl;
    int mode = 0;
    float cv = coverOf(c, entry, p, m, n * 0.8, 0.45, 0.45);
    if (cv >= 0.999) { mode = 2; a = 1.0; } else if (cv > a) { a = cv; mode = 1; }
    float hc = holdOf(hold, c.x, size.x, n, 0.25);
    if (hc > 0.0) { mode = hc > 0.99 ? 3 : 4; a = hc; }
    vec4 W[3] = vec4[3](w0, w1, w2);
    for (int i = 0; i < 3; i++) {
        float u = W[i].z; if (u < 0.0 || u > 1.0) continue;
        float d = length(c - W[i].xy), k = exp(-pow((d - eout(u) * m * 2.4) / 26.0, 2.0)) * (1.0 - u);
        if (k > 0.2 && mode < 2) { a = max(a, k); mode = 5; }
    }
    vec4 col = vec4(0.0);
    if (mode == 2 || mode == 3) {
        // the filled state keeps a faint, slowly drifting glyph texture and a lit-from-above gradient
        vec3 base = mode == 2 ? cAcc.rgb : cRed.rgb;
        float gr = hash2(cell + floor(T * 3.0 + hash2(cell) * 3.0) * 3.7);
        float gt = texture(atlas, vec2(((1.0 + floor(gr * 11.0)) * 7.0 + l.x) / 84.0, l.y / 12.0)).a;
        vec3 fc = base * (1.06 - 0.14 * q.y / size.y) * (1.0 - 0.13 * gt);
        fragColor = vec4(fc, 1.0) * qt_Opacity;
        return;
    }
    if (a < 0.06) { fragColor = col; return; }
    float r = hash2(cell + floor(T * 24.0) * 7.13);
    float gi = mode == 5 ? 1.0 + floor(r * 11.0) : min(11.0, 1.0 + floor(a * 11.0));
    float g = texture(atlas, vec2((gi * 7.0 + l.x) / 84.0, l.y / 12.0)).a;
    vec3 ink = mode == 1 ? cAcc.rgb : mode == 4 ? cRed.rgb : mode == 5 ? cFg.rgb : cMut.rgb;
    float ia = mode == 0 ? 0.55 : 1.0;
    fragColor = vec4(ink, 1.0) * g * ia * qt_Opacity;
}
