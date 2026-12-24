#version 440
// HUD FX Everywhere: draws an effect over another app's button. The effect's light is added on top
// (premultiplied colour with most of its alpha removed), so the button's own label stays readable,
// while a little of the backdrop alpha keeps the light from washing out on bright buttons.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float keep;
    float gain;
};
layout(binding = 1) uniform sampler2D source;
void main() {
    vec4 c = texture(source, qt_TexCoord0);
    fragColor = vec4(c.rgb * gain, c.a * keep) * qt_Opacity;
}
