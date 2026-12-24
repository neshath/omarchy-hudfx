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
// ---- effect ----
