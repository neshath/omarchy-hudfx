// Oil Slick: a thin film of oil swirls on dark water, its interference colours sliding through the theme
// palette as the film thins and thickens. The pointer drags the film into a swirl, clicks drop a bead that
// spreads in rainbow rings, holding thins it brighter left to right and the completed hold flashes it.
vec4 effect(vec2 q) {
    vec4 col = vec4(0.0);
    float lv = lvl(q);
    if (lv < 0.002) return col;
    float W = uSize.x, H = uSize.y;
    vec2 fc = focus();
    vec2 p = q / H;
    vec2 d = q - fc;
    float sw = exp(-dot(d, d) / (H * H * 1.2)) * uInside;
    p = fc / H + rot(sw * 2.5 * sin(uClock * 0.7)) * (p - fc / H);
    vec2 w = vec2(fbm(p * 1.4 + vec2(uClock * 0.12, 0.0)), fbm(p * 1.4 + vec2(5.2, -uClock * 0.1)));
    float th = fbm(p * 1.1 + w * 1.6 + uClock * 0.05);
    if (uK0.w > 0.5 && uK0.z < 1.6) { float r = length(q - uK0.xy) / H; th += 0.6 * exp(-pow(r - uK0.z * 1.2, 2.0) * 8.0) * (1.0 - uK0.z / 1.6) * sin(r * 30.0); }
    float hc = holdOf(uHold, q.x, W, 0.5, 0.05);
    col = over(col, cBg.rgb * 0.35, 0.92 * lv);
    vec3 film = pal5(th * 2.2 + uClock * 0.03);
    film = mix(film, iri(th * 3.0), 0.25);
    float amt = smoothstep(0.25, 0.65, th) * (0.55 + 0.45 * hc) + doneFlash(1.0) * 0.5;
    col = add(col, film, amt * 0.8 * lv);
    vec2 L = lightPos();
    col = add(col, vec3(1.0), glowR(length(q - L), H * 0.4) * 0.12 * amt * lv);
    return col;
}
