#version 440
// Gift Wrap (fx3.js:185): patterned paper wraps the control from the entry point, with a gold ribbon
// and bow. Hold tears the paper into two halves over a golden glow.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 entry;
    float rr;         // wrap circle radius
    float lvl;
    float open;       // 0..1 tear-open
    float bowS;       // bow scale (spring)
    float bowRot;     // bow wiggle + open rotation
    float clock;
    float intensity;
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

const vec3 GOLD = vec3(0.949, 0.757, 0.306), GOLD2 = vec3(1.0, 0.886, 0.541);

vec4 paper(vec2 q) {
    vec2 t = mod(q, 26.0);
    vec3 c = vec3(0.576, 0.102, 0.141);
    float dl = abs(mod(t.x + t.y + 6.5, 13.0) - 6.5);              // diagonal pinstripes
    c = mix(c, c * 0.88, 1.0 - smoothstep(0.5, 1.4, dl));
    float sp = max(star4(t - vec2(6.5), 3.6), star4(t - vec2(19.5), 3.6));
    c = mix(c, GOLD2, sp);
    float dots = max(fill(length(t - vec2(19.5, 6.5)) - 0.9), fill(length(t - vec2(6.5, 19.5)) - 0.9));
    c = mix(c, vec3(1.0), 0.85 * dots);
    return vec4(c, 1.0);
}

// one bow loop: a teardrop from the knot out to x = 15 (side s = -1 or 1), in bow space
float loopD(vec2 u, float s) {
    vec2 v = vec2(u.x * s, u.y);
    return sdEllipse(rot(0.18) * (v - vec2(8.0, -2.2)), vec2(7.6, 4.6));
}
float tailD(vec2 u, float s) {
    vec2 v = vec2(u.x * s, u.y);
    return sdSegment(v, vec2(1.0, 1.0), vec2(5.0, 12.0)) - 1.6;
}

void main() {
    vec2 q = qt_TexCoord0 * size;
    vec2 R = size;
    vec4 col = vec4(0.0);
    float cx = R.x * 0.5, cy = R.y * 0.5, rbx = min(54.0, R.x * 0.14);
    float shift = open * R.x * 0.58;

    if (open > 0.0) {   // golden glow behind the paper
        float r = length(q - vec2(cx, cy)) / (R.x * 0.5);
        vec3 g = r < 0.35 ? mix(vec3(1.0, 0.953, 0.769), GOLD, r / 0.35) : mix(GOLD, vec3(0.227, 0.137, 0.0), (r - 0.35) / 0.65);
        float ga = r < 0.35 ? mix(0.95, 0.7, r / 0.35) : mix(0.7, 0.5, clamp((r - 0.35) / 0.65, 0.0, 1.0));
        col = over(col, g, ga * open);
        for (int k = 0; k < 14; k++) {
            float a = float(k) * 2.4 + clock, rr2 = mod(clock * 30.0 + float(k) * 23.0, R.x * 0.5);
            vec2 sp = vec2(cx + cos(a) * rr2, cy + sin(a) * rr2 * 0.3);
            col = over(col, vec3(1.0), star4(q - sp, 2.5) * open * (1.0 - rr2 / (R.x * 0.5)));
        }
    }
    for (int side = -1; side <= 1; side += 2) {
        float sd = float(side);
        vec2 u = q - vec2(sd * shift, 0.0);
        // zigzag tear down the middle
        float j = floor((u.y + 2.0) / 5.0), f = fract((u.y + 2.0) / 5.0);
        float zx = cx + mix(mod(j, 2.0) < 0.5 ? -3.5 : 3.5, mod(j, 2.0) < 0.5 ? 3.5 : -3.5, f);
        float inHalf = side < 0 ? (u.x <= zx ? 1.0 : 0.0) : (u.x > zx ? 1.0 : 0.0);
        if (open < 0.001) inHalf = side < 0 ? 1.0 : 0.0;
        if (inHalf < 0.5) continue;
        float inC = 1.0 - aastep(rr, length(u - entry));
        if (inC <= 0.0) continue;
        vec4 pc = paper(u);
        float sh = u.y / R.y;
        vec3 c = pc.rgb + (sh < 0.5 ? vec3(0.18 * (1.0 - sh * 2.0)) : vec3(0.0));
        c *= sh > 0.5 ? 1.0 - 0.3 * (sh - 0.5) * 2.0 : 1.0;
        float rib = 1.0 - smoothstep(3.5, 4.5, abs(u.x - rbx));
        if (side < 0 || rbx > cx) {
            float rg = abs(u.x - rbx) / 4.0;
            c = mix(c, mix(vec3(1.0, 0.886, 0.541), vec3(0.612, 0.427, 0.086), rg), rib);
        }
        col = over(col, c, 0.94 * lvl * inC);
    }
    // the bow
    if (bowS > 0.02) {
        float sc = clamp(bowS, 0.0, 1.3) * min(1.0, R.y / 34.0);
        vec2 u = rot(-bowRot) * (q - vec2(rbx - shift, cy - open * 34.0)) / max(sc, 0.05);
        float d = min(min(loopD(u, -1.0), loopD(u, 1.0)), min(tailD(u, -1.0), tailD(u, 1.0)));
        d = min(d, length(u) - 3.0);
        float a = fill(d * sc) * (1.0 - open * 0.9);
        float rim = fill((abs(d) - 0.35) * sc);
        vec3 g = mix(vec3(1.0, 0.941, 0.69), vec3(0.659, 0.471, 0.118), clamp((u.x + u.y + 20.0) / 40.0, 0.0, 1.0));
        g = mix(g, vec3(0.478, 0.329, 0.063), rim);
        col = over(col, g, a);
    }
    fragColor = col * qt_Opacity;
}
