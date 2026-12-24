void main() {
    vec2 q = qt_TexCoord0 * uSize;
    fragColor = effect(q) * qt_Opacity * min(1.0, uInt);
}
