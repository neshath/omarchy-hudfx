// Split-Flap: a departure board of split-flap cards. Hovering sets the flaps clacking through letters in a
// cascade from the pointer, holding flips them over onto accent cards left to right and the completed
// hold riffles the whole board once more.
float charAt(float i, float k) { return letterOf(hash2(vec2(i, k) + uSeed)); }
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float H = uSize.y;
    float ch = min(H - 4.0, 22.0), cw = floor(ch * 0.72);
    float pitch = cw + 2.0;
    float n = floor((uSize.x - 2.0) / pitch);
    float x0 = (uSize.x - n * pitch) * 0.5 + 1.0;
    float i = floor((q.x - x0) / pitch);
    if (i < 0.0 || i >= n) return col;
    vec2 cc = vec2(x0 + (i + 0.5) * pitch, H * 0.5);
    vec2 p = q - cc;
    vec2 hs = vec2(cw, ch) * 0.5;
    float card = fill(sdRound(p, hs, 2.0));
    if (card < 0.01) return col;
    float dur = 0.07;
    float flips, ts, set;
    float tDone = uDone - (cc.x / uSize.x) * 0.35;
    float tHold = uHold * 1.2 - (cc.x / uSize.x) * 0.9;
    float tHov = uSince - length(cc - uEntry) / uSize.x * 0.5;
    if (uDone < 1.5 && tDone > 0.0) { ts = tDone; flips = 4.0; set = 200.0; }
    else if (tHold > 0.0) { ts = tHold; flips = 4.0; set = 100.0; }
    else { ts = tHov; flips = 3.0 + floor(hash1(i * 1.9) * 6.0); set = 0.0; }
    float k = clamp(floor(ts / dur), 0.0, flips);
    float t = ts >= flips * dur || ts < 0.0 ? 0.0 : fract(ts / dur);
    float oldC = charAt(i, set + k), newC = charAt(i, set + k + 1.0);
    if (ts >= flips * dur || ts < 0.0) { oldC = 0.0; newC = 0.0; }   // settled cards rest blank so the label reads
    float acc = max(holdOf(uHold, cc.x, uSize.x, 0.5, 0.02), step(uDone, 1.5) * (1.0 - uHolding));
    vec3 cardC = mix(vec3(0.13, 0.13, 0.15), mix(cAcc.rgb, vec3(0.1), 0.3), acc);
    vec3 inkC = mix(vec3(0.72, 0.71, 0.68), vec3(0.95), acc);
    float gs = max(2.0, floor(ch * 0.7 / 5.0));
    vec2 go = vec2(-1.5 * gs, -2.5 * gs);
    bool top = p.y < 0.0;
    float showC = top ? (t > 0.0 ? newC : oldC) : oldC;
    vec2 gp = p;
    float flap = 0.0;
    if (t > 0.0 && t < 0.5 && top) { float s = cos(t * 3.14159); if (-p.y <= hs.y * s) { flap = 1.0; gp.y = p.y / max(s, 0.05); showC = oldC; } }
    if (t >= 0.5 && !top) { float s = -cos(t * 3.14159); if (p.y <= hs.y * s) { flap = 1.0; gp.y = p.y / max(s, 0.05); showC = newC; } else showC = oldC; }
    float g = glyIn(gp, showC, go, vec2(gs));
    float shade = flap > 0.5 ? 0.75 + 0.25 * abs(cos(t * 3.14159)) : (top ? 1.0 : 0.85);
    vec3 c = mix(cardC, inkC, g) * shade;
    c *= 1.0 - (1.0 - smoothstep(0.3, 0.9, abs(p.y))) * 0.8;
    c += vec3(1.0) * (1.0 - smoothstep(0.0, 1.5, p.y + hs.y)) * 0.08;
    col = over(col, c, card * lv);
    col = add(col, vec3(1.0), (1.0 - smoothstep(0.3, 1.0, abs(sdRound(p, hs, 2.0) + 0.5))) * 0.12 * card * lv);
    return col;
}
