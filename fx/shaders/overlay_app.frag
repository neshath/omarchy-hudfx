#version 440
// HUD FX App buttons: draws an effect over a button inside another app's window.
// Dark buttons: the effect's light is added on top (premultiplied colour with most of its alpha removed),
// so the app's own label stays readable. Light buttons: added light would vanish, so the effect's bright
// parts are laid down as ink and its dark backdrop stays transparent. Coloured parts keep their own hue at
// full strength (a candy cane's red stays red); white and grey parts, which would vanish, become a mid grey
// drawn lighter, so the app's label still reads through them.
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
    float mn = min(min(c.r, c.g), c.b);
    float sat = (m - mn) / max(m, 1e-3);
    vec3 hue = c.rgb / max(m, 1e-3);                       // the colour at full brightness
    float lum = dot(hue, vec3(0.2126, 0.7152, 0.0722));
    float target = mix(0.36, 0.55, sat);                   // dark enough to show on a light button
    vec3 deep = hue * min(1.0, target / max(lum, 1e-3));   // saturated colours keep their hue
    float a = clamp(m * 1.5, 0.0, 0.9) * mix(0.6, 1.0, sat);
    vec4 inkOut = vec4(deep * a, a);
    fragColor = mix(lightOut, inkOut, ink) * qt_Opacity;
}
