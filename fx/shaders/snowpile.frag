#version 440
// Snowfall's ground layer: night tint, click puffs, and the settled pile (64 heights, normalised to 0.3 h)
// with a cool gradient, a soft glow along the crest and twinkles.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float lvl;
    float hold;
    float clock;
    vec4 h0; vec4 h1; vec4 h2; vec4 h3; vec4 h4; vec4 h5; vec4 h6; vec4 h7;
    vec4 h8; vec4 h9; vec4 h10; vec4 h11; vec4 h12; vec4 h13; vec4 h14; vec4 h15;
    vec4 puff0; vec4 puff1; vec4 puff2; vec4 puff3;   // x, y, age 0..1, live
};

float hAt(int i) {
    i = clamp(i, 0, 63);
    vec4 v;
    int q = i / 4;
    if (q == 0) v = h0; else if (q == 1) v = h1; else if (q == 2) v = h2; else if (q == 3) v = h3;
    else if (q == 4) v = h4; else if (q == 5) v = h5; else if (q == 6) v = h6; else if (q == 7) v = h7;
    else if (q == 8) v = h8; else if (q == 9) v = h9; else if (q == 10) v = h10; else if (q == 11) v = h11;
    else if (q == 12) v = h12; else if (q == 13) v = h13; else if (q == 14) v = h14; else v = h15;
    int r = i - q * 4;
    return r == 0 ? v.x : r == 1 ? v.y : r == 2 ? v.z : v.w;
}

// Catmull-Rom across the 64 samples
float pileAt(float x) {
    float f = clamp(x / size.x, 0.0, 1.0) * 63.0;
    int i = int(floor(f));
    float t = f - float(i);
    float p0 = hAt(i - 1), p1 = hAt(i), p2 = hAt(i + 1), p3 = hAt(i + 2);
    float v = 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t * t * t);
    return max(0.0, v);
}

vec4 over(vec4 dst, vec3 c, float a) { return vec4(c * a + dst.rgb * (1.0 - a), a + dst.a * (1.0 - a)); }

void main() {
    vec2 p = qt_TexCoord0 * size;
    float v = p.y / size.y;
    vec4 col = vec4(0.0);
    // night tint: deep blue at the top, pale blue at the floor (brighter while holding)
    vec3 tint = mix(vec3(10.0, 20.0, 38.0) / 255.0, vec3(156.0, 194.0, 255.0) / 255.0, v);
    float ta = mix(0.35 * lvl, 0.12 * lvl + 0.18 * hold, v);
    col = over(col, tint, ta);

    // puffs
    vec4 pf[4] = vec4[4](puff0, puff1, puff2, puff3);
    for (int i = 0; i < 4; i++) {
        if (pf[i].w < 0.5) continue;
        float u = pf[i].z;
        float r = 8.0 + u * 60.0;
        float a = 0.55 * (1.0 - u) * max(0.0, 1.0 - length(p - pf[i].xy) / r);
        col = over(col, vec3(1.0), a);
    }

    // the pile
    float pmax = size.y * 0.3;
    float ph = pileAt(p.x) * pmax;
    float top = size.y - ph;
    float d = p.y - top;                               // > 0 inside the snow
    float aa = fwidth(p.y) * 0.8;
    if (ph > 0.05) {
        float glow = (1.0 - smoothstep(0.0, 9.0, -d)) * step(d, 0.0) * 0.55 * min(1.0, ph / 3.0);
        col = over(col, vec3(207.0, 228.0, 255.0) / 255.0, glow);
        float inside = smoothstep(-aa, aa, d);
        vec3 snow = mix(vec3(1.0), vec3(198.0, 217.0, 242.0) / 255.0, clamp((p.y - (size.y - pmax)) / pmax, 0.0, 1.0));
        col = over(col, snow, inside);
        // twinkles: one candidate every 12 px along the crest
        float cell = floor(p.x / 12.0);
        float cx = cell * 12.0 + 6.0;
        float tw = pow(0.5 + 0.5 * sin(clock * 3.0 + cell * 10.2), 14.0);
        float cy = size.y - pileAt(cx) * pmax + 1.5;
        vec2 q = abs(p - vec2(cx, cy));
        float star = max(1.0 - smoothstep(0.0, 1.0, q.x * 6.0 / 2.6 + q.y / 2.6), 1.0 - smoothstep(0.0, 1.0, q.y * 6.0 / 2.6 + q.x / 2.6));
        if (tw > 0.15 && pileAt(cx) * pmax > 2.0) col = over(col, vec3(1.0), star * tw);
    }
    fragColor = col * qt_Opacity;
}
