// Contributions: a year of activity as a grid of rounded squares in four shades of the theme green. The
// square under the pointer lifts and outlines while a wave ripples out from it; holding paints an
// all-green streak left to right and the completed hold sweeps a flash across the year.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float rows = clamp(floor((uSize.y - 2.0) / 7.0), 3.0, 7.0);
    float pitch = (uSize.y - 2.0) / rows;
    float cols = floor((uSize.x - 2.0) / pitch);
    vec2 pad = vec2((uSize.x - cols * pitch) * 0.5, 1.0);
    vec2 cell = floor((q - pad) / pitch);
    if (cell.x < 0.0 || cell.y < 0.0 || cell.x >= cols || cell.y >= rows) return col;
    vec2 cc = pad + (cell + 0.5) * pitch;
    float week = cell.x + floor(uSeed * 11.0);
    float act = vnoise(vec2(week * 0.35, 1.7)) * 0.75 + hash2(cell + uSeed) * 0.6 - ((cell.y == 0.0 || cell.y == rows - 1.0) ? 0.3 : 0.0);
    float level = clamp(floor(act * 4.4 - 0.7), 0.0, 4.0) / 4.0;
    vec2 fcell = floor((focus() - pad) / pitch);
    float dist = length(cell - fcell);
    float wave = uInside * exp(-pow(dist - mod(uSince * 10.0, 16.0), 2.0) * 0.6) * exp(-dist * 0.12);
    float hcC = holdOf(uHold, cc.x, uSize.x, 0.5, 0.03);
    float sweep = uDone < 1.4 ? exp(-pow(cell.x - uDone * cols * 1.3, 2.0) / 3.0) : 0.0;
    float lf = max(max(level, hcC), max(wave * 0.8, sweep));
    lf = ceil(lf * 4.0 - 0.05) / 4.0;
    float isF = (cell.x == fcell.x && cell.y == fcell.y) ? uInside : 0.0;
    float hh = pitch * (0.38 + 0.07 * isF);
    float d = sdRound(q - cc, vec2(hh), pitch * 0.17);
    vec3 empty = mix(cBg.rgb, cFg.rgb, 0.09);
    vec3 c = lf < 0.05 ? empty : mix(cGrn.rgb * 0.3, mix(cGrn.rgb, vec3(1.0), 0.18), lf);
    float a = clamp(max(cov(cc) * 1.4, hcC), 0.0, 1.0);
    col = over(col, c, fill(d) * a * 0.95);
    col = add(col, vec3(1.0), (1.0 - smoothstep(0.3, 1.1, abs(d))) * isF * 0.85);
    col = add(col, cGrn.rgb, exp(-max(d, 0.0) / 2.0) * (1.0 - fill(d)) * lf * lf * 0.35 * a);
    return col;
}
