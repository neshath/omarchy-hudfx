#version 440
// Matrix Rain (fx2.js:70): digital rain inside the control. Columns switch on as the reveal reaches
// them; each carries falling drops with a bright head and a fading tail of changing (sometimes mirrored)
// glyphs, dimmed across the label band. A click flashes and sends a burst of drops from the click; hold
// speeds the rain up and sweeps a scan band.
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
    float mclock;     // rain clock (runs faster while holding)
    float inside;
    vec2 cursor;
    float flashAge;
    vec4 clickA;      // y, rain-clock at click (<0 none)
    vec4 cGrn; vec4 cBg; vec4 cFg;
};
layout(binding = 1) uniform sampler2D atlas;   // 50 glyphs of 8x10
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

const float NG = 50.0;
void main() {
    vec2 q = qt_TexCoord0 * size;
    float cw = 8.0, ch = 10.0;
    float nc = max(1.0, floor(size.x / cw)), sw = size.x / nc;
    float i = floor(q.x / sw);
    float cx = (i + 0.5) * sw;
    float row = floor(q.y / ch);
    vec2 l = vec2(q.x - cx + cw * 0.5, q.y - row * ch);
    vec4 col = vec4(0.0);
    float lv = max(p, hold);
    col = over(col, cBg.rgb, 0.72 * lv);
    float cov = max(coverOf(vec2(cx, size.y * 0.5), entry, p, m, 0.5, 0.6, 0.0), hold);
    float best = 0.0; bool head = false;
    // two drop lanes per column, plus the click burst
    for (int k = 0; k < 3; k++) {
        float v, len, yh;
        if (k < 2) {
            float h1 = hash2(vec2(i, float(k) * 3.1)), h2 = hash2(vec2(i + 9.7, float(k)));
            v = 45.0 + 75.0 * h1; len = 3.0 + floor(7.0 * h2);
            float span = size.y + len * ch + 30.0 + 60.0 * h2;
            yh = mod(mclock * v + h1 * span * 3.0, span) - ch;
        } else {
            if (clickA.y < 0.0) continue;
            v = 110.0 + 120.0 * hash2(vec2(i, 5.5)); len = 3.0 + floor(6.0 * hash2(vec2(i, 6.6)));
            yh = clickA.x + (mclock - clickA.y) * v;
        }
        float hr = floor(yh / ch);
        float kk = hr - row;
        if (kk < 0.0 || kk > len) continue;
        float a = kk < 0.5 ? 1.0 : pow(1.0 - kk / (len + 1.0), 1.3) * (0.5 + 0.4 * cov);
        if (a > best) { best = a; head = kk < 0.5; }
    }
    float gate = smoothstep(0.05, 0.35, cov);
    if (best > 0.0 && gate > 0.0) {
        float gi = mod(row + i * 7.0, 24.0);
        float gl = floor(hash2(vec2(i, gi) + floor(clock * 0.8 + hash2(vec2(gi, i)) * 3.0)) * NG);
        float mir = hash2(vec2(gi, i * 1.3)) < 0.45 ? 1.0 : 0.0;
        float lx = mir > 0.5 ? cw - l.x : l.x;
        float g = (lx >= 0.0 && lx < cw) ? texture(atlas, vec2((gl * cw + lx) / (NG * cw), l.y / ch)).a : 0.0;
        float gy = row * ch + 5.0;
        float lens = inside > 0.5 ? exp(-(pow(cx - cursor.x, 2.0) + pow(gy - cursor.y, 2.0)) / 700.0) : 0.0;
        if (head) {
            col = over(col, vec3(0.925, 1.0, 0.961), g * gate);
            col.rgb += cGrn.rgb * 0.35 * gate * exp(-length(vec2(l.x - cw * 0.5, l.y - ch * 0.5)) / 5.0);
        } else {
            float band = (gy > size.y * 0.28 && gy < size.y * 0.72) ? 0.42 : 1.0;
            vec3 ink = lens > 0.35 ? cFg.rgb : cGrn.rgb;
            col = over(col, ink, clamp((best + lens * 0.45) * band, 0.0, 1.0) * g * gate);
        }
    }
    float fu = flashAge / 0.5;
    if (fu >= 0.0 && fu < 1.0) {
        col = over(col, cGrn.rgb, 0.32 * (1.0 - fu));
        col = over(col, vec3(0.925, 1.0, 0.961), 0.6 * (1.0 - fu) * (1.0 - smoothstep(0.0, 1.5, abs(q.y - size.y * fu))));
    }
    if (hold > 0.0) {
        float yy = mod(clock * 110.0, size.y + 24.0) - 12.0;
        col.rgb += cGrn.rgb * 0.4 * hold * max(0.0, 1.0 - abs(q.y - yy) / 9.0);
        col = over(col, cGrn.rgb, 0.14 * hold * step(q.x, size.x * hold));
    }
    fragColor = col * qt_Opacity;
}
