#version 440
// HUD FX App buttons: draws an effect over a button inside another app's window.
// Dark buttons: the effect's light is added on top (premultiplied colour with most of its alpha removed),
// so the app's own label stays readable. Light buttons: added light would vanish, so the effect's bright
// parts are laid down as a deeper ink of their own colour, and its dark backdrop stays transparent.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float keep;
    float gain;
    float ink;
};
layout(binding = 1) uniform sampler2D source;
void main() {
    vec4 c = texture(source, qt_TexCoord0);
    vec4 lightOut = vec4(c.rgb * gain, c.a * keep);
    float m = max(max(c.r, c.g), c.b);
    float a = clamp(m * 1.5, 0.0, 0.9);
    vec3 hue = c.rgb / max(m, 1e-3);
    vec3 deep = mix(hue * 0.42, vec3(0.16, 0.17, 0.22), 0.25);
    vec4 inkOut = vec4(deep * a, a);
    fragColor = mix(lightOut, inkOut, ink) * qt_Opacity;
}
