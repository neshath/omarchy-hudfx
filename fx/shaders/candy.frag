#version 440
// Candy Cane (fx3.js:111): peppermint stripes revealed in a circle from the entry point, rolling like a
// barber pole; gloss, a dark centre band for the label, a moving sheen, and one rolling peppermint.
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
    vec4 mint;        // centre x, y, radius, roll angle
    float mintA;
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

    // the peppermint (one disc, rolling: its sectors turn with the distance travelled)
    if (mintA > 0.003 && mint.z > 0.5) {
        float rad = mint.z;
        vec2 d = p - mint.xy;
        float r = length(d);
        float sh = (1.0 - smoothstep(rad, rad + 4.0, length(d - vec2(0.0, 1.5)))) * 0.45 * mintA;
        col = over(col, vec3(0.0), sh);
        float disc = 1.0 - aastep(rad, r);
        if (disc > 0.0) {
            float ang = atan(d.y, d.x) - mint.w;
            float seg = mod(ang, 1.0471976);                     // 60-degree sectors
            float wedge = aastep(0.0, seg) * (1.0 - aastep(0.55, seg)) * (1.0 - aastep(rad * 0.9, r));
            vec3 c = mix(vec3(1.0), RED, wedge);
            c = mix(c, RED * 0.8, 1.0 - aastep(rad * 0.14, r));  // red hub
            float rim = aastep(rad * 0.9, r);                    // white rim, slightly shaded
            c = mix(c, vec3(0.93), rim);
            vec2 hd = d - vec2(-0.3, -0.35) * rad;
            float cs = cos(0.5), sn = sin(0.5);
            hd = vec2(cs * hd.x - sn * hd.y, sn * hd.x + cs * hd.y);
            float hl = 1.0 - smoothstep(0.9, 1.0, length(hd / vec2(0.35 * rad, 0.18 * rad)));
            c = mix(c, vec3(1.0), 0.55 * hl);
            col = over(col, c, disc * mintA);
        }
    }

    fragColor = col * qt_Opacity * clamp(intensity, 0.0, 1.0);
}
