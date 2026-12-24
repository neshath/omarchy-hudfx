#version 440
// Stardust (fx3.js:264): gold tinsel shimmer revealed in a circle from the entry point, twinkling
// four-point sparkles, star-outline bursts on click, and on hold a tree-top star with rays.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 entry;
    float rr;
    float lvl;
    float hold;
    float clock;
    float intensity;
    vec4 bu0; vec4 bu1; vec4 bu2; vec4 bu3;   // bursts: x, y, age 0..1 (<0 none), big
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

const vec3 GOLD2 = vec3(1.0, 0.886, 0.541);

void main() {
    vec2 q = qt_TexCoord0 * size;
    vec2 R = size;
    float T = clock;
    vec4 col = vec4(0.0);
    float inC = 1.0 - aastep(rr, length(q - entry));
    if (inC > 0.0 && lvl > 0.003) {
        float v = q.y / R.y;
        vec3 g = v < 0.5 ? mix(vec3(0.231, 0.165, 0.024), vec3(0.11, 0.078, 0.016), v * 2.0) : mix(vec3(0.11, 0.078, 0.016), vec3(0.29, 0.208, 0.031), (v - 0.5) * 2.0);
        col = over(col, g, mix(0.55, 0.5, 1.0 - abs(v - 0.5) * 2.0) * lvl * inC);
        vec3 glow = vec3(0.0);
        // tinsel: diagonal strands drifting right
        for (int k = 0; k < 7; k++) {
            float fk = float(k);
            float gx = mod(T * (60.0 + fk * 13.0) + fk * 97.0, R.x + 120.0) - 60.0;
            // line from (gx, H) to (gx + 0.6H, 0)
            float lx = gx + (R.y - q.y) * 0.6;
            float d = abs(q.x - lx) * 0.857;
            float w = 0.5 + mod(fk, 3.0) * 0.5;
            glow += GOLD2 * (0.12 + 0.1 * sin(T * 5.0 + fk)) * (1.0 - smoothstep(w - 0.4, w + 0.6, d));
        }
        // twinkles on a jittered grid
        vec2 cs = vec2(16.0, 12.0);
        vec2 cell = floor(q / cs);
        for (int dy = -1; dy <= 1; dy++) for (int dx = -1; dx <= 1; dx++) {
            vec2 c = cell + vec2(float(dx), float(dy));
            float h = hash2(c);
            vec2 sp = (c + vec2(hash2(c + 1.7), hash2(c + 9.2))) * cs;
            float tw = pow(0.5 + 0.5 * sin(T * (2.0 + mod(floor(h * 5.0), 5.0)) + h * 40.0), 10.0);
            if (tw > 0.1) {
                vec3 sc = h > 0.25 ? GOLD2 : vec3(1.0);
                float s4 = star4(q - sp, 1.5 + tw * 2.5);
                col = over(col, sc, s4 * tw * lvl * inC);
                glow += sc * 0.25 * tw * exp(-length(q - sp) / 3.0);
            }
        }
        col.rgb += glow * lvl * inC * intensity;
        col.a = min(1.0, col.a + max(glow.r, glow.g) * 0.4 * lvl * inC);
    }
    // tree-top star on hold
    vec2 sc0 = vec2(R.x - min(34.0, R.x * 0.22), R.y * 0.5);
    if (hold > 0.0) {
        float s = eout(clamp(hold * 1.2, 0.0, 1.0)) * min(1.0, R.y / 38.0);
        vec2 d = q - sc0;
        float ang = atan(d.y, d.x) - T * 0.6;
        float rayk = abs(mod(ang + PI / 10.0, 2.0 * PI / 10.0) - PI / 10.0);
        float L = (30.0 + 90.0 * hold) * s, r = length(d);
        float ray = (1.0 - smoothstep(0.0, 0.07, rayk * 1.0)) * max(0.0, 1.0 - r / max(L, 1.0));
        col.rgb += GOLD2 * 0.5 * hold * ray;
        col.rgb += GOLD2 * 0.9 * max(0.0, 1.0 - r / (40.0 * s)) * max(0.0, 1.0 - r / (40.0 * s)) * hold;
        col.a = min(1.0, col.a + 0.5 * hold * ray);
        float sd = star5d(d, 15.0 * s, 6.2 * s, sin(T * 2.0) * 0.08);
        float st = fill(sd);
        float gr = clamp(length(d - vec2(-3.0, -4.0) * s) / (16.0 * s), 0.0, 1.0);
        vec3 stc = gr < 0.4 ? mix(vec3(1.0, 0.984, 0.902), GOLD2, gr / 0.4) : mix(GOLD2, vec3(0.722, 0.502, 0.102), (gr - 0.4) / 0.6);
        col.rgb += GOLD2 * 0.5 * exp(-max(sd, 0.0) / 4.0) * (1.0 - st) * hold;
        col = over(col, stc, st);
        col = over(col, vec3(1.0), 0.7 * fill(abs(sd) - 0.4));
    }
    // bursts: expanding star outlines
    vec4 BU[4] = vec4[4](bu0, bu1, bu2, bu3);
    for (int i = 0; i < 4; i++) {
        float u = BU[i].z;
        if (u < 0.0 || u > 1.0) continue;
        float big = BU[i].w;
        float r = (big > 0.5 ? 60.0 : 26.0) * eout(clamp(u * 1.6, 0.0, 1.0));
        float sd = star5d(q - BU[i].xy, r, r * 0.42, u * 1.2);
        float a = 1.0 - u;
        col = over(col, GOLD2, a * fill(abs(sd) - 0.7));
        col.rgb += GOLD2 * 0.35 * a * exp(-abs(sd) / 4.0);
        if (big > 0.5 && u < 0.35) col = over(col, vec3(1.0, 0.965, 0.839), 0.5 * (1.0 - u / 0.35));
    }
    fragColor = col * qt_Opacity;
}
