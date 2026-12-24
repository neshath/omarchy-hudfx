// Swiss: an International Typographic Style poster on black. A red disc snaps between the columns of a
// six-column grid as the pointer moves, with bold white bars, hairline rules and a column of small type.
// Holding pushes the bars across; the completed hold inverts the poster for a beat.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    float inv = step(uDone, 0.35) * (1.0 - uHolding);
    vec3 paper = vec3(0.035), ink = vec3(0.94, 0.93, 0.9);
    vec3 red = mix(vec3(0.9, 0.12, 0.08), cRed.rgb, 0.35);
    float cell = W / 6.0;
    float g = clamp(focus().x, 0.0, W) / cell - 0.5;
    float cx = (floor(g) + eio(fract(g)) + 0.5) * cell;
    float R = H * (0.36 + 0.1 * uHold);
    float disc = fill(length(q - vec2(cx, H * 0.5)) - R);
    float gx = abs(fract(q.x / cell + 0.5) - 0.5) * cell;
    float hair = max((1.0 - smoothstep(0.25, 0.75, gx)) * 0.18, (1.0 - smoothstep(0.25, 0.75, abs(q.y - H * 0.84))) * 0.45 * step(q.x, W - cell * 1.9));
    float bh = max(2.0, floor(H * 0.09));
    float b1 = (1.0 - aastep(bh * 0.5, abs(q.y - H * 0.15))) * step(cell * 0.15, q.x) * (1.0 - aastep(cell * (1.1 + 2.7 * uHold), q.x));
    float b2 = (1.0 - aastep(bh * 0.5, abs(q.y - H * 0.84))) * aastep(W - cell * (1.6 + 2.6 * uHold), q.x) * (1.0 - aastep(W - cell * 0.15, q.x));
    vec2 tp = q - vec2(W - cell * 0.85, H * 0.32);
    float tr = floor(tp.y / 6.0), tcx = floor(tp.x / 4.0);
    float typ = (tp.x >= 0.0 && tp.y >= 0.0 && tr < max(1.0, floor(H * 0.35 / 6.0)) && tcx < floor(cell * 0.7 / 4.0))
              ? glyIn(tp - vec2(tcx * 4.0, tr * 6.0), letterOf(hash2(vec2(tcx, tr) + uSeed)), vec2(0.0), vec2(1.0)) : 0.0;
    float sq = fill(sdBox(q - vec2(cell * 4.5, H * 0.15), vec2(bh)));
    vec3 c = inv > 0.5 ? red : paper;
    c = mix(c, ink, hair);
    c = mix(c, inv > 0.5 ? paper : red, disc);
    c = mix(c, inv > 0.5 ? paper : ink, max(b1, b2));
    c = mix(c, ink, typ * 0.85);
    c = mix(c, cAcc.rgb, sq);
    col = over(col, c, lv * 0.97);
    return col;
}
