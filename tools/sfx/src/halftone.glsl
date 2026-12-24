// Halftone: a rotated dot screen whose dots swell toward the pointer, shaded across theme colours;
// hold grows every dot until they merge, left to right; a click sends a ring of swollen dots outward.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float sp = 6.0;
    vec2 r = rot(0.26) * q;
    vec2 cid = floor(r / sp), f = r - (cid + 0.5) * sp;
    vec2 cc = rot(-0.26) * ((cid + 0.5) * sp);
    float cv = cov(cc);
    float near = 1.0 - smoothstep(0.0, uSize.y * 2.2, length(cc - focus()));
    float hc = holdOf(uHold, cc.x, uSize.x, 0.5, 0.08);
    float ring = rings(cc, 0.8, 140.0, 8.0);
    float s = clamp(cv * (0.25 + 0.6 * near) + hc * 0.85 + ring * 0.5, 0.0, 0.85);
    float rad = s * sp * 0.75;
    float dot_ = fill(length(f) - rad);
    vec3 tone = mix(cAcc.rgb, cMag.rgb, cc.x / max(uSize.x, 1.0));
    col = over(col, tone, dot_ * 0.95);
    return col;
}
