#version 440
// Frost (fx2.js:111): ice crystals creep in from the edges and the entry point. The crystal tree is
// rasterised once per hover into a texture (R = appearance time, G = thickness class); this shader
// reveals it as the frost level grows, adds the frosted haze, rim, sparkles and click cracks.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 entry;
    float m;
    float g;          // frost level 0..~1.05
    float hold;
    float clock;
    float crackAge;   // 0..1 (>1 none)
    float intensity;
    vec4 cyan;
};
layout(binding = 1) uniform sampler2D crystal;
layout(binding = 2) uniform sampler2D cracks;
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

float seen(vec2 uv) {
    vec4 c = texture(crystal, uv);
    if (c.a < 0.02) return 0.0;
    float t = c.r / c.a * 1.5;
    return c.a * clamp((g - t) / 0.025, 0.0, 1.0);
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 q = uv * size;
    vec4 col = vec4(0.0);
    float gg = min(1.0, g);
    vec3 cy = cyan.rgb;
    if (g > 0.0) {
        float r = length(q - entry) / (m * (g * 1.25 + 0.05));
        if (r < 1.0) {
            vec3 c = r < 0.8 ? mix(vec3(0.902, 0.949, 1.0), cy, r / 0.8) : cy;
            float a = r < 0.8 ? mix(0.17 + 0.2 * hold, 0.1 + 0.1 * hold, r / 0.8) : mix(0.1 + 0.1 * hold, 0.0, (r - 0.8) / 0.2);
            col = over(col, c, a);
        }
        // frosted haze
        float v = clamp(0.5 + (fbm(q * 0.11) - 0.5) * 2.2, 0.0, 1.0);
        col = over(col, mix(vec3(0.78, 0.86, 0.95), vec3(0.961, 0.961, 1.0), v), pow(v, 2.2) * 0.6 * (0.3 * gg + 0.15 * hold));
        // rim
        vec2 e = min(q, size - q);
        float rd = abs(min(e.x, e.y) - 1.0);
        col.rgb += cy * 0.35 * gg * exp(-rd / 3.0);
        col = over(col, vec3(0.941, 0.973, 1.0), 0.4 * gg * (1.0 - smoothstep(0.4, 1.2, rd)));
        col.a = min(1.0, col.a + 0.2 * gg * exp(-rd / 3.0));
    }
    // crystals
    vec4 c = texture(crystal, uv);
    if (c.a > 0.02 && g > 0.0) {
        float cls = c.g / c.a;
        float a = seen(uv);
        vec3 lc = cls < 0.55 ? vec3(0.839, 0.922, 1.0) : cls < 0.9 ? vec3(0.933, 0.969, 1.0) : vec3(1.0);
        float la = cls < 0.55 ? 0.7 : cls < 0.9 ? 0.88 : 0.96;
        col = over(col, lc, a * la);
    }
    // glow from nearby crystals
    vec2 px = 1.0 / size;
    float gl = seen(uv + px * vec2(2.0, 0.0)) + seen(uv - px * vec2(2.0, 0.0)) + seen(uv + px * vec2(0.0, 2.0)) + seen(uv - px * vec2(0.0, 2.0));
    col.rgb += cy * gl * 0.18 * intensity;
    col.a = min(1.0, col.a + gl * 0.08);
    // sparkles
    if (gg > 0.01) {
        vec2 cs = vec2(14.0);
        vec2 cell = floor(q / cs);
        float h = hash2(cell);
        vec2 sp = (cell + vec2(hash2(cell + 2.3), hash2(cell + 5.9))) * cs;
        float tw = 0.5 + 0.5 * sin(clock * (2.0 + h * 3.0) + h * 37.0);
        float a = gg * tw * tw * 0.95;
        vec2 d = abs(q - sp);
        float dotp = fill(max(d.x, d.y) - 0.6);
        float cross = tw > 0.93 ? max(fill(max(d.x - 2.6, d.y - 0.25)), fill(max(d.y - 2.6, d.x - 0.25))) : 0.0;
        col = over(col, vec3(1.0), a * max(dotp, cross));
    }
    // cracks
    if (crackAge < 1.0) {
        col = over(col, vec3(1.0), 0.28 * (1.0 - clamp(crackAge * 3.0, 0.0, 1.0)));
        vec4 k = texture(cracks, uv);
        if (k.a > 0.02) {
            float prog = k.r / k.a, gr = eout(clamp(crackAge * 4.0, 0.0, 1.0));
            float a = k.a * step(prog, gr) * (1.0 - crackAge);
            col.rgb += cy * 0.4 * a;
            col = over(col, vec3(1.0), 0.95 * a);
        }
    }
    fragColor = col * qt_Opacity;
}
