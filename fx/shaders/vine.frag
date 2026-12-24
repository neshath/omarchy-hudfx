#version 440
// Vine Bloom / Holly (fx.js:473, fx3.js:108): two vines grow along the inside of the border from the
// entry point, in both directions, with leaves and blooms (flowers in theme colours, or holly leaves
// with red berry clusters). Hold washes the control and makes the blooms swell.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float s0;         // perimeter position of the entry
    float grown;          // grown length (per direction)
    float hglow;          // hold glow 0..1
    float holdP;      // raw hold for the wash stop
    float clock;
    float ph;
    float seed;
    float holly;      // 0 = vine bloom, 1 = holly
    float intensity;
    vec4 c0; vec4 c1; vec4 c2; vec4 c3;   // bloom colours
    vec4 wash1; vec4 wash2;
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

const float INS = 4.0;
vec2 RW() { return size - 2.0 * INS; }
float PER() { vec2 r = RW(); return 2.0 * (r.x + r.y); }
// point on the inset perimeter at s, and the edge angle
vec3 at(float s) {
    vec2 r = RW(); float P = PER(); s = mod(s, P);
    if (s < r.x) return vec3(INS + s, INS, 0.0); s -= r.x;
    if (s < r.y) return vec3(INS + r.x, INS + s, PI * 0.5); s -= r.y;
    if (s < r.x) return vec3(INS + r.x - s, INS + r.y, PI); s -= r.x;
    return vec3(INS, INS + r.y - s, -PI * 0.5);
}
float paramOf(vec2 q, out float edgeD) {
    vec2 r = RW(); float x = INS, y = INS;
    float dt = abs(q.y - y), dr = abs(q.x - (x + r.x)), db = abs(q.y - (y + r.y)), dl = abs(q.x - x);
    edgeD = min(min(dt, dr), min(db, dl));
    if (edgeD == dt) return clamp(q.x - x, 0.0, r.x);
    if (edgeD == dr) return r.x + clamp(q.y - y, 0.0, r.y);
    if (edgeD == db) return r.x + r.y + clamp(x + r.x - q.x, 0.0, r.x);
    return 2.0 * r.x + r.y + clamp(y + r.y - q.y, 0.0, r.y);
}
float amp(float s, float T) {
    float env = min(1.0, s / 16.0);
    return env * (1.6 * sin(s * 0.13 + ph) + 0.9 * sin(s * 0.31 + ph * 2.3) + 0.5 * sin(T * 1.3 + s * 0.05));
}
// stem point at arc s along direction dir: xy = position, z = heading
vec3 stemAt(float s, float dir, float T) {
    vec3 a = at(s0 + dir * s);
    vec2 n = vec2(-sin(a.z), cos(a.z));
    return vec3(a.xy + n * amp(s, T), a.z + (dir < 0.0 ? PI : 0.0));
}
float hollyHW(float x) {   // half-width profile of a holly leaf, x in 0..1
    if (x < 0.16) return mix(0.0, 0.75, x / 0.16);
    if (x < 0.3) return mix(0.75, 0.42, (x - 0.16) / 0.14);
    if (x < 0.47) return mix(0.42, 1.05, (x - 0.3) / 0.17);
    if (x < 0.63) return mix(1.05, 0.45, (x - 0.47) / 0.16);
    if (x < 0.8) return mix(0.45, 0.9, (x - 0.63) / 0.17);
    return mix(0.9, 0.0, (x - 0.8) / 0.2);
}
vec3 bloomCol(int i) { i = i - (i / 4) * 4; return i == 0 ? c0.rgb : i == 1 ? c1.rgb : i == 2 ? c2.rgb : c3.rgb; }

void vine(inout vec4 col, inout vec3 glow, vec2 q, float sq, float dir, float T, float off) {
    float P = PER();
    float s = dir > 0.0 ? mod(sq - s0, P) : mod(s0 - sq, P);
    bool HO = holly > 0.5;
    vec3 stemC = HO ? vec3(0.169, 0.353, 0.204) : vec3(0.247, 0.49, 0.306);
    vec3 leafA = HO ? vec3(0.059, 0.29, 0.141) : vec3(0.31, 0.604, 0.373);
    vec3 leafB = HO ? vec3(0.184, 0.604, 0.29) : vec3(0.651, 0.863, 0.561);
    // stem
    if (s <= grown) {
        vec3 sp = stemAt(s, dir, T);
        float d = length(q - sp.xy);
        float w = mix(1.9 + hglow * 0.6, 0.55, s / max(grown, 1.0));
        glow += vec3(0.498, 0.843, 0.565) * 0.5 * exp(-max(d - w * 0.5, 0.0) / (2.5 + 2.0 * hglow));
        col = over(col, stemC, fill(d - w * 0.5));
    }
    // leaves every 13 along the stem
    float kf = floor((s - 8.0) / 13.0 + 0.5);
    for (int dk = -1; dk <= 1; dk++) {
        float k = kf + float(dk);
        float sk = 8.0 + 13.0 * k;
        if (k < 0.0 || sk > grown - 3.0) continue;
        float age = clamp((grown - sk) / 26.0, 0.0, 1.0);
        float side = mod(k, 2.0) < 0.5 ? -1.0 : 1.0;
        float sz = (0.75 + 0.5 * hash1(k + seed * 0.37)) * (HO ? 1.45 : 1.0);
        float len = 6.2 * age * sz, wid = 2.7 * age * sz;
        if (len < 0.4) continue;
        vec3 bp = stemAt(sk, dir, T);
        float ang = bp.z + side * (0.85 + 0.25 * hash1(k * 2.0 + seed)) + sin(T * 2.0 + k * 1.7) * 0.08;
        vec2 u = rot(-ang) * (q - bp.xy);
        float x = u.x / len;
        if (x < 0.0 || x > 1.0) continue;
        float hw = HO ? hollyHW(x) : 1.15 * sin(PI * pow(x, 0.85));
        float d = abs(u.y) - wid * hw;
        float a = fill(d);
        glow += vec3(0.616, 0.961, 0.659) * 0.25 * (1.0 + hglow) * exp(-max(d, 0.0) / 3.0) * age;
        vec3 lc = mix(leafA, leafB, x);
        if (HO) lc = mix(lc, vec3(1.0), 0.22 * fill(sdEllipse(u - vec2(len * 0.4, -wid * 0.3), vec2(len * 0.28, wid * 0.2 + 0.01))));
        lc = mix(lc, vec3(0.894, 1.0, 0.847), 0.45 * (1.0 - smoothstep(0.1, 0.4, abs(u.y))) * step(0.08, x) * step(x, 0.85));
        col = over(col, lc, a);
    }
    // blooms
    float bs0 = HO ? 20.0 : 22.0, bstep = HO ? 34.0 : 40.0, bopen = HO ? 26.0 : 34.0;
    float bk = floor((s - bs0) / bstep + 0.5);
    for (int dk = -1; dk <= 1; dk++) {
        float k = bk + float(dk);
        float sb = bs0 + bstep * k;
        if (k < 0.0 || sb > grown) continue;
        float open = eout(clamp((grown - sb) / bopen, 0.0, 1.0));
        if (open < 0.03) continue;
        float kk = k + off;
        vec2 p = stemAt(sb, dir, T).xy;
        if (HO) {
            float pulse = 1.0 + 0.12 * hglow * sin(T * 6.0 + kk);
            float hr = 11.0 * open * (1.0 + 0.35 * hglow);
            float hd = length(q - p) / hr;
            glow += vec3(1.0, 0.231, 0.231) * (0.38 + 0.08 * hglow) * max(0.0, 1.0 - hd) * max(0.0, 1.0 - hd) * 1.6;
            for (int b = 0; b < 3; b++) {
                float a = kk * 1.7 + float(b) * 2.09;
                vec2 bc = p + vec2(cos(a), sin(a)) * 2.6 * open;
                float rb = 2.5 * open * pulse;
                float d = length(q - bc) - rb;
                float r = clamp(length(q - bc + vec2(0.35, 0.4) * rb) / rb, 0.0, 1.0);
                vec3 c = r < 0.35 ? mix(vec3(1.0, 0.702, 0.659), vec3(1.0, 0.169, 0.169), r / 0.35) : mix(vec3(1.0, 0.169, 0.169), vec3(0.541, 0.043, 0.078), (r - 0.35) / 0.65);
                glow += vec3(1.0, 0.188, 0.188) * 0.5 * exp(-max(d, 0.0) / (3.0 + 3.0 * hglow));
                col = over(col, c, fill(d));
                col = over(col, vec3(1.0), 0.85 * fill(length(q - bc + vec2(0.35, 0.4) * rb) - rb * 0.22));
            }
            if (hglow > 0.2) for (int g = 0; g < 2; g++) {
                float rise = mod(T * 9.0 + float(g) * 7.0 + kk * 5.0, 18.0);
                vec2 spk = p + vec2(sin(T * 1.3 + kk + float(g) * 2.0) * 5.0, -4.0 - rise);
                col = over(col, vec3(1.0, 0.886, 0.541), star4(q - spk, 2.2) * hglow * (1.0 - rise / 18.0));
            }
        } else {
            int ci = int(mod(kk + seed, 4.0));
            vec3 c = bloomCol(ci);
            float sc = 1.0 + 0.35 * hglow + 0.06 * sin(T * 3.0 + kk);
            float r = 4.3 * open * sc * (0.85 + 0.3 * hash1(kk * 5.0 + seed));
            float n = 5.0 + mod(kk + seed, 2.0);
            vec2 u = rot(-(kk * 1.3 + sin(T * 1.4 + kk) * 0.14)) * (q - p);
            float rho = length(u), th = atan(u.y, u.x);
            float halo = max(0.0, 1.0 - rho / (r * (3.4 + hglow)));
            glow += c * (0.3 + 0.2 * hglow) * halo * halo;
            float petal = r * 1.3 * pow(abs(cos(th * n * 0.5)), 0.6 + 0.4 * (1.0 - open));
            float pd = rho - petal;
            vec3 pc = mix(vec3(1.0), c, smoothstep(0.0, 0.3, rho / (r * 1.45)));
            col = over(col, pc, 0.95 * fill(pd));
            glow += c * 0.2 * exp(-max(pd, 0.0) / 4.0);
            float cd = rho - r * 0.3;
            col = over(col, vec3(1.0, 0.914, 0.541), fill(cd));
        }
    }
}

void main() {
    vec2 q = qt_TexCoord0 * size;
    vec4 col = vec4(0.0);
    if (hglow > 0.0) {   // hold wash
        float t = q.x / size.x, stop = clamp(holdP, 0.01, 1.0);
        vec4 w = t < stop ? mix(wash1, wash2, t / stop) : mix(wash2, vec4(wash2.rgb, 0.0), (t - stop) / max(1.0 - stop, 0.01));
        col = over(col, w.rgb, w.a * hglow);
    }
    if (grown > 1.0) {
        float ed;
        float sq = paramOf(q, ed);
        if (ed < 18.0) {
            vec3 glow = vec3(0.0);
            vine(col, glow, q, sq, 1.0, clock, 0.0);
            vine(col, glow, q, sq, -1.0, clock + 3.0, 7.0);
            glow *= intensity * 0.6;
            col.rgb += glow;
            col.a = min(1.0, col.a + max(glow.r, max(glow.g, glow.b)) * 0.6);
        }
    }
    fragColor = col * qt_Opacity;
}
