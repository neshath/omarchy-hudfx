#version 440
// HUD FX shader effect "hologram" (ShaderFx.qml): standard uniforms; effect() returns premultiplied colour.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float uP;        // hover reveal 0..1
    float uHold;     // hold progress 0..1
    float uClock;    // s
    vec2 uSize;      // px
    vec2 uEntry;     // entry point, px
    vec2 uCursor;    // cursor, px
    vec2 uVel;       // cursor velocity, px/s
    float uSince;    // s since the pointer entered
    float uDone;     // s since a hold completed (large if never)
    float uInside;   // 1 while the pointer is inside
    float uSeed;     // per-control seed
    float uM;        // reveal-radius normaliser
    float uInt;      // intensity 0.3..1.5
    float uSpeed;    // cursor speed, px/s
    float uHolding;  // 1 while held
    vec4 uK0; vec4 uK1; vec4 uK2;   // recent clicks: x, y, age (s), valid
    vec4 cAcc; vec4 cFg; vec4 cBg; vec4 cRed; vec4 cYel; vec4 cGrn; vec4 cCyn; vec4 cMag; vec4 cOra; vec4 cBlu;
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

// ---- ShaderFx helpers ----
float cov(vec2 q) { return coverOf(q, uEntry, uP, max(uM, 1.0), vnoise(q * 0.05 + uSeed * 0.013), 0.18, 0.14); }
float hcov(vec2 q) { return holdOf(uHold, q.x, uSize.x, vnoise(q * 0.08 + 3.1), 0.06); }
float lvl(vec2 q) { return max(cov(q), hcov(q)); }
// the cursor while inside, else the entry point
vec2 focus() { return uInside > 0.5 ? uCursor : uEntry; }
float ringAt(vec2 q, vec4 k, float life, float spd, float w) {
    if (k.w < 0.5 || k.z > life) return 0.0;
    float d = abs(length(q - k.xy) - spd * k.z);
    return (1.0 - smoothstep(0.0, w, d)) * (1.0 - k.z / life);
}
float rings(vec2 q, float life, float spd, float w) { return ringAt(q, uK0, life, spd, w) + ringAt(q, uK1, life, spd, w) + ringAt(q, uK2, life, spd, w); }
float burstAt(vec2 q, vec4 k, float life, float spd, float grav, float r) {
    if (k.w < 0.5 || k.z > life) return 0.0;
    float t = k.z, s = 0.0;
    for (int i = 0; i < 12; i++) {
        float fi = float(i);
        float a = fi / 12.0 * 6.2832 + hash1(fi + k.x * 0.37) * 0.5;
        float v = spd * (0.55 + 0.6 * hash1(fi * 1.7 + k.y * 0.11));
        vec2 at = k.xy + vec2(cos(a), sin(a)) * v * t + vec2(0.0, 0.5 * grav * t * t);
        s += 1.0 - smoothstep(r * 0.4, r * 1.2, length(q - at));
    }
    return min(1.0, s) * (1.0 - t / life);
}
float bursts(vec2 q, float life, float spd, float grav, float r) { return burstAt(q, uK0, life, spd, grav, r) + burstAt(q, uK1, life, spd, grav, r) + burstAt(q, uK2, life, spd, grav, r); }
// a flash that fades over `life` after the newest click / after a completed hold
float clickFlash(float life) { return uK0.w > 0.5 ? max(0.0, 1.0 - uK0.z / life) : 0.0; }
float doneFlash(float life) { return max(0.0, 1.0 - uDone / life); }
vec3 pal5(float t) {
    t = fract(t) * 5.0;
    vec3 a = cAcc.rgb, b = cCyn.rgb, c = cMag.rgb, d = cYel.rgb, e = cGrn.rgb;
    if (t < 1.0) return mix(a, b, t);
    if (t < 2.0) return mix(b, c, t - 1.0);
    if (t < 3.0) return mix(c, d, t - 2.0);
    if (t < 4.0) return mix(d, e, t - 3.0);
    return mix(e, a, t - 4.0);
}
// lighting for height-field materials: light from the pointer (or the entry point), viewer straight on
// key light: follows the pointer inside; outside it drifts slowly over the control so materials keep catching light
vec2 lightPos() {
    vec2 drift = vec2(uSize.x * (0.5 + 0.42 * cos(uClock * 0.33 + uSeed)), uSize.y * (0.15 + 0.35 * sin(uClock * 0.47)));
    return mix(drift, uCursor, clamp(uInside, 0.0, 1.0));
}
vec3 lightAt(vec2 q) { return normalize(vec3((lightPos() - q) / max(uSize.y, 1.0), 0.85)); }
float specOf(vec3 n, vec3 l, float pw) { return pow(max(dot(n, normalize(l + vec3(0.0, 0.0, 1.0))), 0.0), pw); }
float grainOf(vec2 q) { return hash2(floor(q) + fract(uClock * 7.0) * 61.0) - 0.5; }
float sdRound(vec2 p, vec2 b, float r) { return sdBox(p, b - r) - r; }
vec3 iri(float t) { return 0.5 + 0.5 * cos(6.2832 * (t + vec3(0.0, 0.33, 0.67))); }
float luma(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }
// 3x5 bitmap font: bits row-major from the top-left (bit 14) to the bottom-right (bit 0)
const float LET[16] = float[](11245.0, 14627.0, 27502.0, 31143.0, 31140.0, 23533.0, 29847.0, 18727.0, 24557.0, 27501.0, 11114.0, 27556.0, 27565.0, 14478.0, 29842.0, 23407.0);   // ACDEFHILMNOPRSTU
const float DIG[10] = float[](31599.0, 11415.0, 25255.0, 25230.0, 23497.0, 31118.0, 14831.0, 29330.0, 31727.0, 31694.0);
const float G_K = 23861.0, G_G = 14699.0, G_Y = 23186.0, G_B = 27566.0, G_W = 23549.0, G_O = 31599.0, G_A = 11245.0;
float gly(float bits, vec2 px) {
    if (px.x < 0.0 || px.y < 0.0 || px.x > 2.0 || px.y > 4.0) return 0.0;
    return mod(floor(bits / exp2((4.0 - px.y) * 3.0 + (2.0 - px.x))), 2.0);
}
// glyph `bits` drawn in a cell: fp = px offset inside the cell, o = glyph origin, s = size of one glyph pixel
float glyIn(vec2 fp, float bits, vec2 o, vec2 s) { return gly(bits, floor((fp - o) / s)); }
float letterOf(float h) { return LET[int(clamp(floor(h * 16.0), 0.0, 15.0))]; }
float digitOf(float d) { return DIG[int(clamp(d, 0.0, 9.0))]; }
// ---- effect ----
// ---- motion layer (opt-in per effect via FX_MOTION = strength): the surface is a physical membrane ----
// The pointer bulges it like a lens, hovering sends a travelling ripple, a slow swell keeps it alive,
// holding draws it toward the press point, clicks blast shock rings through it and the completed hold
// releases one big wave. mEnergy is how hard a shock front is passing (0..1), for glow and colour split.
float mEnergy = 0.0;
vec2 motionDisp(vec2 q, float s) {
    vec2 o = vec2(0.0);
    float e = 0.0, H = max(uSize.y, 1.0);
    vec2 fc = focus(), d = q - fc;
    float r = length(d);
    vec2 n = d / max(r, 1.0);
    o -= d * 0.2 * exp(-dot(d, d) / (H * H * 0.35)) * uInside;
    float it = fract(uClock * 0.42);
    float wv = exp(-pow((r - it * uSize.x * 0.8) / 9.0, 2.0)) * (1.0 - it) * uP;
    o -= n * 3.5 * wv; e += wv * 0.45;
    o += vec2(sin(q.y * 0.09 + uClock * 1.3 + q.x * 0.02), cos(q.x * 0.045 - uClock * 1.05)) * 1.1 * uP;
    o += d * 0.16 * uHold * exp(-dot(d, d) / (H * H * 1.5));
    for (int k = 0; k < 3; k++) {
        vec4 kk = k == 0 ? uK0 : (k == 1 ? uK1 : uK2);
        if (kk.w < 0.5 || kk.z > 1.0) continue;
        vec2 dk = q - kk.xy;
        float rk = length(dk);
        float f = exp(-pow((rk - kk.z * 170.0) / 9.0, 2.0)) * (1.0 - kk.z);
        o -= dk / max(rk, 1.0) * 8.0 * f; e += f;
    }
    if (uDone < 1.4) {
        float f = exp(-pow((r - uDone * uSize.x * 0.9) / 14.0, 2.0)) * (1.0 - uDone / 1.4);
        o -= n * 10.0 * f; e += f;
    }
    mEnergy = clamp(e, 0.0, 1.0) * min(s, 1.0);
    return o * s;
}
// ---- kinetic/flux helpers ----
float dotR(float d, float r) { return 1.0 - smoothstep(r - 0.6, r + 0.6, d); }
float glowR(float d, float w) { return exp(-max(d, 0.0) / w); }
vec3 deepBg() { return mix(cBg.rgb, cAcc.rgb, 0.05) * 0.9; }
float kick(vec2 q, float rad, float life) {   // how hard recent clicks near q still push (0..)
    float s = 0.0;
    for (int k = 0; k < 3; k++) {
        vec4 kk = k == 0 ? uK0 : (k == 1 ? uK1 : uK2);
        if (kk.w < 0.5 || kk.z > life) continue;
        s += exp(-dot(q - kk.xy, q - kk.xy) / (rad * rad)) * (1.0 - kk.z / life);
    }
    return s;
}
// a twinkling star field (cell size cs) sampled at p
float starsAt(vec2 p, float cs, float dens) {
    vec2 ci = floor(p / cs);
    float h = hash2(ci + uSeed * 0.37);
    if (h < 1.0 - dens) return 0.0;
    vec2 sp = (ci + 0.2 + 0.6 * vec2(hash2(ci + 3.1), hash2(ci + 7.7))) * cs;
    float tw = 0.55 + 0.45 * sin(uClock * (1.5 + 3.0 * h) + h * 40.0);
    return dotR(length(p - sp), 0.5 + 0.6 * hash2(ci + 9.9)) * tw;
}
// Hologram: a wireframe cube with a counter-rotating crystal inside spins in mid-air, projected in
// flickering theme-coloured light with scanlines and the odd glitch, over a glowing emitter. The pointer
// turns it, clicks glitch it, holding brightens it into accent left to right and the completed hold
// pulses it.
vec3 vtx(int i) {
    if (i < 8) return vec3(float(i & 1) * 2.0 - 1.0, float((i >> 1) & 1) * 2.0 - 1.0, float((i >> 2) & 1) * 2.0 - 1.0);
    int k = i - 8;
    vec3 v = vec3(0.0); v[k / 2] = (k % 2 == 0 ? 1.0 : -1.0) * 0.9;
    return v;
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    col = over(col, deepBg() * 0.75, 0.88 * lv);
    float gl = clickFlash(0.5);
    vec2 qq = q;
    qq.x += (hash1(floor(q.y / 3.0) + floor(uClock * 20.0)) - 0.5) * 12.0 * gl;
    vec2 c = vec2(W * 0.5, H * 0.46);
    float S = H * 0.27 * (1.0 + 0.15 * doneFlash(1.0));
    float ay = uClock * 0.9 + (uInside > 0.5 ? (uCursor.x / W - 0.5) * 2.5 : 0.0);
    float ax = 0.5 + (uInside > 0.5 ? (uCursor.y / H - 0.5) * 1.5 : sin(uClock * 0.5) * 0.3);
    vec2 P[14];
    for (int i = 0; i < 14; i++) {
        vec3 v = vtx(i);
        float sgn = i < 8 ? 1.0 : -1.6;
        v.xz = rot(ay * sgn) * v.xz;
        v.yz = rot(ax) * v.yz;
        P[i] = c + v.xy * S * (3.0 / (3.6 + v.z));
    }
    float best = 1e9;
    for (int i = 0; i < 8; i++) for (int b = 0; b < 3; b++) {
        int j = i ^ (1 << b);
        if (j > i) best = min(best, sdSegment(qq, P[i], P[j]));
    }
    float best2 = 1e9;
    for (int i = 8; i < 14; i++) for (int j = i + 1; j < 14; j++) if ((i - 8) / 2 != (j - 8) / 2) best2 = min(best2, sdSegment(qq, P[i], P[j]));
    float hc = hcov(q);
    float fl = 0.8 + 0.2 * step(0.1, hash1(floor(uClock * 15.0))) ;
    float scan = 0.75 + 0.25 * step(0.5, fract(q.y / 2.0 - uClock * 4.0));
    vec3 c1 = mix(pal5(0.1 + uClock * 0.03), cAcc.rgb, hc), c2 = mix(pal5(0.55), cAcc.rgb, hc);
    col = add(col, c1, ((1.0 - smoothstep(0.3, 1.0, best)) + glowR(best, 2.5) * 0.35) * fl * scan * (1.0 + hc) * lv);
    col = add(col, c2, ((1.0 - smoothstep(0.3, 1.0, best2)) * 0.8 + glowR(best2, 2.0) * 0.3) * fl * scan * lv);
    vec2 ed = (q - vec2(c.x, H - 2.0)) / vec2(S * 1.4, 2.0);
    col = add(col, c1, glowR(length(ed) - 1.0, 0.4) * 0.8 * lv);
    col = add(col, c1, glowR(abs(q.x - c.x) - S * (1.0 - (H - q.y) / H * 0.3), 3.0) * smoothstep(c.y, H, q.y) * 0.08 * lv);
    return col;
}

void main() {
    vec2 q = qt_TexCoord0 * uSize;
#ifdef FX_MOTION
    vec2 dq = motionDisp(q, FX_MOTION);
    vec4 c = effect(q + dq);
    if (mEnergy > 0.04) {
        // a passing shock front refracts: red and blue sampled further along the displacement
        float en = mEnergy;
        vec4 c2 = effect(q + dq * 1.45);
        c.r = mix(c.r, c2.r, min(en * 1.5, 1.0));
        c = add(c, mix(cAcc.rgb, vec3(1.0), 0.35), en * en * 0.4 * max(c.a, lvl(q)));
    }
#else
    vec4 c = effect(q);
#endif
    float e = min(min(q.x, uSize.x - q.x), min(q.y, uSize.y - q.y));
    c *= smoothstep(0.0, 1.0, e + 0.25);
    c.rgb *= 1.0 - 0.12 * smoothstep(uSize.y * 0.55, uSize.y, q.y);
    c.rgb += vec3(0.09) * exp(-q.y / 1.2) * c.a;
    c.rgb += (bayer8(floor(q)) - 0.5) / 160.0 * c.a;
    fragColor = max(c, 0.0) * qt_Opacity * min(1.0, uInt);
}
