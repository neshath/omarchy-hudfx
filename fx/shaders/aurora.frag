#version 440
// Aurora (fx3.js:229): northern-lights curtains ripple across a night sky from the entry point; they
// brighten under the cursor, a click sends a shimmer, and hold blooms them violet and taller.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float ex;         // entry x
    float spread;     // reveal half-width, px
    float lvl;
    float hold;
    float clock;
    float inside;
    vec2 cursor;
    float intensity;
    vec4 r0; vec4 r1; vec4 r2; vec4 r3;   // ripples: x, age (s, <0 none), big, -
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

vec3 lut(float v) {
    v = clamp(v, 0.0, 1.0);
    vec3 a = vec3(0.176, 1.0, 0.627), b = vec3(0.184, 0.890, 0.812), c = vec3(0.541, 0.420, 1.0), d = vec3(1.0, 0.361, 0.784);
    return v < 0.35 ? mix(a, b, v / 0.35) : v < 0.7 ? mix(b, c, (v - 0.35) / 0.35) : mix(c, d, (v - 0.7) / 0.3);
}
float curtain(vec2 q, float T) {
    float X = q.x, H = size.y;
    float y0 = H * (0.62 + 0.2 * snoise(vec2(X * 0.006 - T * 0.12, T * 0.08))) + 3.0 * sin(X * 0.03 + T * 1.3);
    float n1 = 0.5 + 0.5 * snoise(vec2(X * 0.05 + T * 0.3, T * 0.17 + 3.0));
    float ray = (0.3 + 0.7 * n1 * n1) * (0.65 + 0.35 * sin(X * 0.19 + T * 2.1 + snoise(vec2(X * 0.02, T * 0.3)) * 5.0));
    vec4 RP[4] = vec4[4](r0, r1, r2, r3);
    for (int i = 0; i < 4; i++) {
        if (RP[i].y < 0.0) continue;
        float big = RP[i].z, age = RP[i].y, rr = age * (big > 0.5 ? 420.0 : 300.0), d = X - RP[i].x;
        ray *= 1.0 + (big > 0.5 ? 1.4 : 0.9) * exp(-pow(abs(d) - rr, 2.0) / 500.0) * (1.0 - age / 1.4);
    }
    float Y = q.y;
    float f = Y > y0 ? exp(-(Y - y0) / 2.6) : exp(-(y0 - Y) / (H * (0.5 + 0.3 * hold)));
    float cur = inside > 0.5 ? exp(-dot(q - cursor, q - cursor) / 1400.0) * 0.6 : 0.0;
    float cov = clamp((spread - abs(X - ex)) / 50.0, 0.0, 1.0);
    float I = clamp((ray * f + cur * f) * cov * lvl * (1.05 + 0.5 * hold), 0.0, 1.0);
    return I;
}

void main() {
    vec2 q = qt_TexCoord0 * size;
    vec4 col = vec4(0.0);
    if (lvl < 0.004) { fragColor = col; return; }
    float H = size.y, T = clock;
    // sky
    col = over(col, mix(vec3(0.016, 0.031, 0.086), vec3(0.043, 0.082, 0.188), q.y / H), mix(0.78, 0.6, q.y / H) * lvl);
    // stars in the upper 70%
    vec2 cell = floor(q / 9.0);
    float h = hash2(cell);
    if (h > 0.72 && q.y < H * 0.7) {
        vec2 sp = (cell + vec2(hash2(cell + 7.1), hash2(cell + 3.3))) * 9.0;
        float tw = 0.4 + 0.6 * pow(0.5 + 0.5 * sin(T * 2.3 + h * 18.0), 4.0);
        col = over(col, vec3(1.0), tw * lvl * 0.85 * fill(sdBox(q - sp, vec2(0.55))));
    }
    // curtain colour follows height above the fold line
    float X = q.x;
    float y0 = H * (0.62 + 0.2 * snoise(vec2(X * 0.006 - T * 0.12, T * 0.08))) + 3.0 * sin(X * 0.03 + T * 1.3);
    float I = curtain(q, T);
    // a soft blurred copy for the bloom
    float Ib = 0.25 * (curtain(q + vec2(5.0, 4.0), T) + curtain(q + vec2(-5.0, 4.0), T) + curtain(q + vec2(4.0, -5.0), T) + curtain(q + vec2(-4.0, -5.0), T));
    vec3 c = lut((y0 - q.y) / (H * 0.62) + hold * 0.35);
    float a = clamp((I + 0.8 * Ib) * intensity, 0.0, 1.5);
    col.rgb += c * a;
    col.a = min(1.0, col.a + a * 0.8);
    fragColor = col * qt_Opacity;
}
