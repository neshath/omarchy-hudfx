void main() {
    vec2 q = qt_TexCoord0 * uSize;
#ifdef FX_MOTION
    vec2 dq = motionDisp(q, FX_MOTION);
    vec4 c = effect(q + dq);
    if (mEnergy > 0.04) {
        // a passing shock front refracts: red and blue sampled further along the displacement
        float en = mEnergy;
        vec4 c2 = effect(q + dq * 1.45);
        c.r = mix(c.r, c2.r, min(en * 1.5, 1.0));
        c = add(c, mix(cAcc.rgb, vec3(1.0), 0.35), en * en * 0.4 * max(c.a, lvl(q)));
    }
#else
    vec4 c = effect(q);
#endif
    float e = min(min(q.x, uSize.x - q.x), min(q.y, uSize.y - q.y));
    c *= smoothstep(0.0, 1.0, e + 0.25);
    c.rgb *= 1.0 - 0.12 * smoothstep(uSize.y * 0.55, uSize.y, q.y);
    c.rgb += vec3(0.09) * exp(-q.y / 1.2) * c.a;
    c.rgb += (bayer8(floor(q)) - 0.5) / 160.0 * c.a;
    fragColor = max(c, 0.0) * qt_Opacity * min(1.0, uInt);
}
