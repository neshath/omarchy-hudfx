#version 440
// Candy Cane (fx3.js:111): peppermint stripes revealed in a circle from the entry point, rolling like a
// barber pole; gloss, a dark centre band for the label, a moving sheen, and dropped peppermint swirls.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;        // px
    vec2 entry;       // px
    float rr;         // reveal circle radius, px
    float lvl;        // 0..1 overall level
    float off;        // stripe roll offset, px
    float hold;       // 0..1
    float sheenX;     // sheen centre, px
    float intensity;
    vec4 sw0; vec4 sw1; vec4 sw2; vec4 sw3;   // swirls: x, y, age 0..1 (<0 not started), live (0/1)
    vec4 sw4; vec4 sw5; vec4 sw6; vec4 sw7;
};

const vec3 CREAM = vec3(1.0, 0.957, 0.941);
const vec3 RED   = vec3(0.784, 0.125, 0.173);
const vec3 GREEN = vec3(0.114, 0.541, 0.235);

// src-over in premultiplied space
vec4 over(vec4 dst, vec3 c, float a) { return vec4(c * a + dst.rgb * (1.0 - a), a + dst.a * (1.0 - a)); }

float aastep(float edge, float x) { float w = fwidth(x) * 0.75; return smoothstep(edge - w, edge + w, x); }

void main() {
    vec2 p = qt_TexCoord0 * size;
    float H = size.y;
    vec4 col = vec4(0.0);

    float inCircle = 1.0 - aastep(rr, length(p - entry));
    if (inCircle > 0.0 && lvl > 0.001) {
        float a = 0.9 * lvl;
        col = over(col, CREAM, a);
        // 45-degree stripes: s runs along x, shifted by height so stripes lean right going up.
        float s = mod(p.x - (H - p.y) - off, 24.0);
        float redA = aastep(0.0, s) * (1.0 - aastep(10.0, s));
        float grnA = aastep(15.0, s) * (1.0 - aastep(17.5, s));
        col = over(col, RED, a * redA);
        col = over(col, GREEN, a * grnA);
        // gloss: white top, clear middle, dark red bottom
        float v = p.y / H;
        float gw = mix(0.55, 0.08, smoothstep(0.0, 0.28, v)) * (1.0 - smoothstep(0.28, 0.55, v));
        col = over(col, vec3(1.0), gw * lvl);
        col = over(col, vec3(60.0, 0.0, 8.0) / 255.0, 0.38 * smoothstep(0.55, 1.0, v) * lvl);
        // dark band through the vertical centre keeps the label readable
        float band = 0.34 * (1.0 - smoothstep(0.0, 0.32, abs(v - 0.5)));
        col = over(col, vec3(70.0, 0.0, 10.0) / 255.0, band * lvl);
        // moving sheen
        float sh = max(0.0, 1.0 - abs(p.x - sheenX) / 40.0);
        col = over(col, vec3(1.0), sh * (0.18 + 0.3 * hold) * lvl);
        col *= inCircle;
    }

    // peppermint swirls (inside the reveal circle, like the reference's arc clip)
    vec4 sws[8] = vec4[8](sw0, sw1, sw2, sw3, sw4, sw5, sw6, sw7);
    for (int i = 0; i < 8; i++) {
        vec4 q = sws[i];
        if (q.w < 0.5 || q.z < 0.0) continue;
        float u = q.z;
        float rad = H * 0.42 * (1.0 - pow(1.0 - clamp(u * 3.0, 0.0, 1.0), 3.0));
        float alpha = 1.0 - clamp((u - 0.55) / 0.45, 0.0, 1.0);
        if (rad < 0.5 || alpha <= 0.0) continue;
        vec2 d = p - q.xy;
        float r = length(d);
        // soft shadow under the disc
        float sh = (1.0 - smoothstep(rad, rad + 4.0, length(d - vec2(0.0, 1.0)))) * 0.4 * alpha;
        col = over(col, vec3(0.0), sh * inCircle);
        float disc = 1.0 - aastep(rad, r);
        if (disc <= 0.0) continue;
        float ang = atan(d.y, d.x) - u * 7.0;
        float seg = mod(ang, 1.0471976);                     // 60-degree sectors
        float wedge = aastep(0.0, seg) * (1.0 - aastep(0.55, seg)) * (1.0 - aastep(rad * 0.92, r));
        vec3 c = mix(vec3(1.0), RED, wedge);
        // highlight ellipse at (-0.3r, -0.35r), rotated -0.5
        vec2 hd = d - vec2(-0.3, -0.35) * rad;
        float cs = cos(0.5), sn = sin(0.5);
        hd = vec2(cs * hd.x - sn * hd.y, sn * hd.x + cs * hd.y);
        float hl = 1.0 - smoothstep(0.9, 1.0, length(hd / vec2(0.35 * rad, 0.18 * rad)));
        c = mix(c, vec3(1.0), 0.6 * hl);
        col = over(col, c, disc * alpha * inCircle);
    }

    fragColor = col * qt_Opacity * clamp(intensity, 0.0, 1.0);
}
