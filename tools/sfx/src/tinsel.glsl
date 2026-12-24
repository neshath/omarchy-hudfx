// Tinsel: shimmering metallic fringe along the top and bottom edges, unrolling from the entry side,
// with a glint that follows the pointer; hold fills the control with rippling gold foil.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float sway = sin(uClock * 2.5 + q.x * 0.05) * 0.6 * min(q.y, uSize.y - q.y);
    float strand = floor((q.x + sway) / 3.0);
    float len = 5.0 + 6.0 * hash1(strand + uSeed) + 1.5 * sin(uClock * 3.0 + strand * 0.7);
    float g = max(cov(vec2(q.x, uSize.y * 0.5)), hcov(vec2(q.x, 0.0)));
    float dEdge = min(q.y, uSize.y - q.y);
    float fr = (1.0 - aastep(len * eout(g), dEdge)) * (1.0 - smoothstep(0.25, 0.45, abs(fract((q.x + sway) / 3.0) - 0.5)));
    vec3 gold = mix(cYel.rgb, vec3(1.0, 0.95, 0.75), 0.4);
    vec3 tone = hash1(strand * 0.13 + floor(uClock)) > 0.7 ? mix(cAcc.rgb, vec3(1.0), 0.3) : gold;
    float shim = 0.55 + 0.45 * sin(strand * 0.9 + uClock * 9.0 + q.y * 0.4);
    col = over(col, tone * (0.6 + 0.6 * shim), fr * g);
    // cursor glint on the fringe
    vec2 gp = vec2(uCursor.x, uCursor.y < uSize.y * 0.5 ? 4.0 : uSize.y - 4.0);
    col = add(col, vec3(1.0), star4(q - gp, 7.0 + 2.0 * sin(uClock * 8.0)) * uInside * g);
    // hold: gold foil
    float foil = 0.5 + 0.5 * sin(q.x * 0.25 - q.y * 0.5 + uClock * 5.0 + vnoise(q * 0.15) * 3.0);
    col = over(col, gold * (0.55 + 0.6 * foil), hcov(q) * 0.92);
    col = add(col, vec3(1.0), bursts(q, 0.8, 55.0, 30.0, 1.5));
    col = add(col, gold, 0.3 * doneFlash(0.5));
    return col;
}
