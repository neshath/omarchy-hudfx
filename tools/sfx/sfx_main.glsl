void main() {
    vec2 q = qt_TexCoord0 * uSize;
    vec4 c = effect(q);
    // finishing: soft 1 px edge instead of a hard clip, a faint glass bevel (lit top rim, shaded floor)
    // and ordered dither so smooth gradients don't band
    float e = min(min(q.x, uSize.x - q.x), min(q.y, uSize.y - q.y));
    c *= smoothstep(0.0, 1.0, e + 0.25);
    c.rgb *= 1.0 - 0.12 * smoothstep(uSize.y * 0.55, uSize.y, q.y);
    c.rgb += vec3(0.09) * exp(-q.y / 1.2) * c.a;
    c.rgb += (bayer8(floor(q)) - 0.5) / 160.0 * c.a;
    fragColor = max(c, 0.0) * qt_Opacity * min(1.0, uInt);
}
