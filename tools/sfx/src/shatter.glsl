// Shatter: a pane of glass over the control. Hovering lets hairline cracks run out from the pointer,
// holding spreads the fracture left to right with glints along the cracks, and the completed hold bursts
// the pane into shards that fly out and fade.
vec3 vor(vec2 q, float cs) {
    vec2 g = q / cs, gi = floor(g);
    float d1 = 9.0, d2 = 9.0; vec2 id = vec2(0.0);
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
        vec2 c = gi + vec2(float(i), float(j));
        vec2 pt = c + vec2(hash2(c + uSeed), hash2(c * 1.31 + 7.0 + uSeed));
        float d = length(g - pt);
        if (d < d1) { d2 = d1; d1 = d; id = c; } else if (d < d2) d2 = d;
    }
    return vec3((d2 - d1) * cs, id);
}
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = max(lvl(q), step(uDone, 1.2) * (1.0 - uHolding));
    if (lv < 0.002) return col;
    vec2 fc = focus();
    float H = uSize.y;
    float cs = 15.0;
    vec2 imp = fc;
    vec2 p = q;
    float flying = 0.0;
    if (uDone < 1.2 && uHolding < 0.5) {
        float t = uDone;
        flying = 1.0;
        p = imp + (q - imp - vec2(0.0, 60.0 * t * t)) / (1.0 + 2.2 * t);
    }
    vec3 v = vor(p, cs);
    float edge = v.x;
    float hc = hcov(q);
    float reach = H * (0.25 + 0.9 * uP) * uInside;
    float dist = length(p - imp);
    float crackOn = max(1.0 - smoothstep(reach * 0.6, reach, dist), hc);
    crackOn = max(crackOn, flying);
    vec3 L = lightAt(q);
    float tiltS = hash2(v.yz * 1.7);
    vec3 n = normalize(vec3((hash2(v.yz) - 0.5) * 0.3, (tiltS - 0.5) * 0.3, 1.0));
    float glint = specOf(n, L, 60.0) * 0.5;
    vec3 c = vec3(0.75, 0.82, 0.95);
    float pane = 0.06 + 0.06 * crackOn + glint * crackOn;
    float crack = (1.0 - smoothstep(0.0, 1.0, edge)) * crackOn;
    if (flying > 0.5) {
        float gap = uDone * 6.0;
        float inShard = smoothstep(gap, gap + 1.0, edge);
        float fade = 1.0 - uDone / 1.2;
        col = over(col, c, (pane * 1.5 + 0.08) * inShard * fade);
        col = add(col, vec3(1.0), (1.0 - smoothstep(0.0, 1.2, abs(edge - gap - 0.8))) * fade * 0.6);
        return col;
    }
    col = over(col, c, pane * lv);
    col = add(col, mix(vec3(1.0), cAcc.rgb, 0.3), crack * (0.5 + 1.5 * specOf(normalize(vec3(L.xy * 0.3, 1.0)), L, 4.0) * 0.5) * lv);
    col = add(col, vec3(1.0), exp(-pow((q.x - fc.x) + (q.y - fc.y) * 1.3, 2.0) / (H * H * 0.4)) * 0.05 * lv);
    return col;
}
