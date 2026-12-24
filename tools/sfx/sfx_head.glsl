#version 440
// HUD FX shader effect "%ID%" (ShaderFx.qml): standard uniforms; effect() returns premultiplied colour.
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
//#common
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
