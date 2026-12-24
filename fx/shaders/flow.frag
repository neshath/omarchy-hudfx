#version 440
// Flow Field (fx.js:302): the control becomes a rushing stream flowing away from the entry side. Moving
// caustics, streaks advected through curl-noise turbulence (brighter where faster), the cursor is a rock
// that sheds eddies, clicks splash, hold turns it to rapids.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float lvl;
    float flowX;      // signed current speed, px/s
    float turb;
    float clock;
    float travel;     // integrated current, px
    float inside;
    vec2 cursor;
    vec4 cDeep; vec4 cMid;
    vec4 sp0; vec4 sp1; vec4 sp2;   // splashes: x, y, age 0..1 (<0 none)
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

const vec3 FOAM = vec3(0.918, 1.0, 0.973);
float pn(vec2 p) { return snoise(p) * 0.7; }
void main() {
    vec2 q = qt_TexCoord0 * size;
    vec4 col = vec4(0.0);
    if (lvl < 0.004) { fragColor = col; return; }
    float T = clock, v = q.y / size.y;
    vec3 g = v < 0.45 ? mix(cMid.rgb, cDeep.rgb, v / 0.45) : mix(cDeep.rgb, mix(cDeep.rgb, cMid.rgb, 0.3), (v - 0.45) / 0.55);
    float ga = v < 0.45 ? mix(0.2, 0.8, v / 0.45) : mix(0.8, 0.55, (v - 0.45) / 0.55);
    col = over(col, g, ga * lvl);
    // caustics
    vec2 cc = q / 4.0;
    float cu = cc.x * 0.11 - travel * 0.012 / 0.55, cv2 = cc.y * 0.2;
    float ca = pow(1.0 - abs(pn(vec2(cu, cv2 + T * 0.6)) + pn(vec2(cu * 1.9 + 3.0, cv2 * 1.7 - T * 0.9)) * 0.6), 14.0);
    col.rgb = 1.0 - (1.0 - col.rgb) * (1.0 - FOAM * clamp(ca * 0.32 * lvl, 0.0, 1.0));
    // streaks: lanes of dashes carried by the current, bent by turbulence and the rock
    vec2 p = q;
    if (inside > 0.5) {
        vec2 d = p - cursor; float dd = length(d);
        float k = exp(-dd * dd / 800.0);
        p = cursor + rot(k * 2.2 * sin(T * 7.5)) * d + normalize(d + 0.001) * 10.0 * k;
    }
    float sc = 0.022;
    vec2 adv = vec2((p.x - travel) * sc, p.y * sc * 1.6);
    float bend = pn(adv) + 0.6 * pn(adv * 2.3 + 7.0);
    float y2 = p.y + bend * turb * 0.12;
    float lane = floor(y2 / 3.0);
    float h = hash1(lane * 1.7);
    float spd = 1.0 + abs(bend) * 1.6 + (inside > 0.5 ? exp(-dot(q - cursor, q - cursor) / 900.0) * 1.5 : 0.0);
    float dash = fract((p.x - travel * (0.8 + 0.4 * h)) / (26.0 + 30.0 * h) + h * 7.0);
    float on = step(dash, 0.35 + 0.2 * h) * (1.0 - smoothstep(0.3, 0.9, abs(fract(y2 / 3.0) - 0.5) * 3.0));
    vec3 sc3 = spd > 2.7 ? FOAM : spd > 1.9 ? cMid.rgb : mix(cDeep.rgb, cMid.rgb, 0.6);
    float sa = spd > 2.7 ? 0.9 : spd > 1.9 ? 0.7 : 0.5;
    col = over(col, sc3, on * sa * lvl * (0.5 + 0.5 * h));
    // splashes
    vec4 SP[3] = vec4[3](sp0, sp1, sp2);
    for (int i = 0; i < 3; i++) {
        float u = SP[i].z; if (u < 0.0 || u > 1.0) continue;
        vec2 r = vec2(6.0 + u * 120.0, 3.0 + u * 34.0);
        float e = abs(length((q - SP[i].xy) / r) - 1.0) * min(r.x, r.y);
        col = over(col, FOAM, 0.55 * (1.0 - u) * (1.0 - smoothstep(0.3, 1.2, e)));
    }
    // surface line
    float yy = 1.5 + sin(q.x * 0.08 - travel * 0.05 / 0.55) * 1.2;
    col = over(col, FOAM, 0.35 * lvl * (1.0 - smoothstep(0.2, 0.9, abs(q.y - yy))));
    fragColor = col * qt_Opacity;
}
