// Chequered Flag: a black-and-white flag rippling like cloth, its folds shaded and catching a sheen
// from the pointer. Holding makes it wave harder and the completed hold sends one big billow through.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float amp = 1.6 + 2.6 * uHold + 5.0 * doneFlash(1.4);
    float k = 0.055, w = 4.0 + 2.5 * uHold;
    float ph = q.x * k - uClock * w + q.y * 0.05;
    float ph2 = q.x * k * 2.3 - uClock * w * 1.37 + 1.3 + q.y * 0.03;
    float grow = 0.25 + 0.75 * smoothstep(0.0, uSize.x * 0.35, q.x);
    float wave = (sin(ph) + 0.35 * sin(ph2)) * amp * grow;
    float dwx = (cos(ph) * k + 0.35 * cos(ph2) * k * 2.3) * amp * grow;
    vec2 uv = vec2(q.x + wave * 0.5, q.y + wave);
    float S = max(6.0, uSize.y / 4.0);
    vec2 cell = floor(uv / S), fr = fract(uv / S);
    float chk = mod(cell.x + cell.y, 2.0);
    vec2 e = min(fr, 1.0 - fr) * S;
    float base = mix(0.5, chk, smoothstep(0.0, 0.9, min(e.x, e.y)));
    vec3 Nrm = normalize(vec3(-dwx * 2.2, -dwx * 0.6, 1.0));
    vec3 L = lightAt(q);
    float diff = 0.45 + 0.7 * max(dot(Nrm, L), 0.0);
    vec3 c = mix(vec3(0.03), vec3(0.66), base) * diff + vec3(1.0) * specOf(Nrm, L, 24.0) * 0.22;
    col = over(col, c, lv * 0.92);
    return col;
}
