#version 440
// Ornaments (fx3.js:140): baubles hang on threads from the top edge and swing (state from QML).
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float lvl;
    float hold;
    float clock;
    float intensity;
    vec4 a0; vec4 a1; vec4 a2; vec4 a3; vec4 a4; vec4 a5; vec4 a6; vec4 a7;   // anchor x, thread len, angle, radius (0 = hidden)
    vec4 b0; vec4 b1; vec4 b2; vec4 b3; vec4 b4; vec4 b5; vec4 b6; vec4 b7;   // colour index, style, -, -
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

vec3 ornCol(float i) { return i < 0.5 ? vec3(0.784, 0.125, 0.173) : i < 1.5 ? vec3(0.949, 0.757, 0.306)
    : i < 2.5 ? vec3(0.114, 0.541, 0.235) : i < 3.5 ? vec3(0.231, 0.498, 0.941) : vec3(0.804, 0.839, 0.882); }

void main() {
    vec2 q = qt_TexCoord0 * size;
    vec4 col = vec4(0.0);
    vec4 A[8] = vec4[8](a0, a1, a2, a3, a4, a5, a6, a7);
    vec4 B[8] = vec4[8](b0, b1, b2, b3, b4, b5, b6, b7);
    col = over(col, vec3(0.024, 0.031, 0.055), 0.28 * lvl);
    vec3 glow = vec3(0.0);
    for (int i = 0; i < 8; i++) {
        float rad = A[i].w;
        if (rad < 0.3) continue;
        float ax = A[i].x, len = A[i].y, th = A[i].z;
        vec2 cap = vec2(ax + sin(th) * len, cos(th) * len);
        vec2 c = vec2(ax + sin(th) * (len + rad), cos(th) * (len + rad));
        vec3 bc = ornCol(B[i].x);
        // thread
        float td = sdSegment(q, vec2(ax, 0.0), cap);
        col = over(col, vec3(0.937, 0.902, 0.8), 0.75 * (1.0 - smoothstep(0.15, 0.7, td)));
        // glow
        float gr = length(q - c) / (rad * 3.0);
        glow += bc * (0.22 + 0.5 * hold) * lvl * pow(max(0.0, 1.0 - gr), 2.0) * intensity;
        vec2 u = rot(-th) * (q - c);
        // cap
        col = over(col, vec3(0.847, 0.698, 0.353), fill(sdBox(u - vec2(0.0, -rad - 0.5), vec2(1.6, 1.1))));
        // sphere
        float sd = length(u) - rad;
        float body = fill(sd);
        if (body > 0.0) {
            float r = length(u - vec2(-0.35, -0.4) * rad) / rad;
            vec3 sc = r < 0.25 ? mix(mix(bc, vec3(1.0), 0.85), mix(bc, vec3(1.0), 0.25), r / 0.25)
                    : r < 0.7 ? mix(mix(bc, vec3(1.0), 0.25), bc, (r - 0.25) / 0.45)
                    : mix(bc, bc * 0.45, clamp((r - 0.7) / 0.3, 0.0, 1.0));
            if (B[i].y > 0.5 && B[i].y < 1.5) {
                vec3 band = B[i].x > 0.5 && B[i].x < 1.5 ? vec3(0.784, 0.125, 0.173) : vec3(1.0, 0.886, 0.541);
                sc = mix(sc, band, 0.9 * fill(abs(u.y) - rad * 0.16));
            } else if (B[i].y > 1.5) {
                float dm = 9.0;
                for (int k = 0; k < 5; k++) { float a = float(k) * 1.25 + 0.4; dm = min(dm, length(u - vec2(cos(a), sin(a)) * rad * 0.55)); }
                sc = mix(sc, vec3(1.0), 0.85 * fill(dm - 0.55));
            }
            if (hold > 0.0) sc = mix(sc, vec3(1.0), 0.25 * hold * (0.6 + 0.4 * sin(clock * 8.0)));
            float hl = fill(sdEllipse(rot(0.6) * (u - vec2(-0.38, -0.42) * rad), vec2(0.22, 0.12) * rad));
            sc = mix(sc, vec3(1.0), 0.85 * hl);
            col = over(col, sc, body);
        }
    }
    col.rgb += glow;
    col.a = min(1.0, max(col.a, max(glow.r, max(glow.g, glow.b))));
    fragColor = col * qt_Opacity;
}
