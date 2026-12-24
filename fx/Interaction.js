.pragma library
// The interaction maths of the reference engine (core.js, lines 71-175), as pure functions.
// Coordinates are control-local item px; times are seconds.

var K_REVEAL = 9          // reveal easing rate
var CLICK_LIFE = 3        // seconds a click event stays visible to effects
var HOLD_DECAY = 2.6      // per second, after a cancelled or finished hold
var HOLD_GRACE = 0.5      // seconds after a finished hold before it decays

function clamp(v, a, b) {
  if (a === undefined) a = 0
  if (b === undefined) b = 1
  return Math.max(a, Math.min(b, v))
}

// p += (target - p) * (1 - e^(-k dt)); snaps within 0.002
function easeReveal(p, target, dt, k) {
  var n = p + (target - p) * (1 - Math.exp(-(k || K_REVEAL) * dt))
  return Math.abs(target - n) < 0.002 ? target : n
}

// Largest distance from the entry point to the four corners: normalises the reveal radius.
function maxCornerDistance(ex, ey, w, h) {
  return Math.max(Math.hypot(ex, ey), Math.hypot(w - ex, ey), Math.hypot(ex, h - ey), Math.hypot(w - ex, h - ey)) || 1
}

// Nearest edge ("l", "r", "t", "b") to a point inside a w x h rect.
function nearestEdge(x, y, w, h) {
  var d = [["l", x], ["r", w - x], ["t", y], ["b", h - y]]
  d.sort(function(a, b) { return a[1] - b[1] })
  return d[0][0]
}

// One hold step. state: { hold, holding, done }; returns "fired" the frame the hold completes.
function stepHold(state, dt, t, duration) {
  if (state.holding) {
    state.hold = Math.min(1, state.hold + dt / (duration || 1))
    if (state.hold >= 1) { state.holding = false; state.done = t; return "fired" }
  } else if (t - state.done > HOLD_GRACE) {
    state.hold = Math.max(0, state.hold - dt * HOLD_DECAY)
  }
  return ""
}

// Radial reveal from the entry point with a noisy edge (n = noise 0..1 at x, y).
function coverOf(p, ex, ey, m, x, y, n, band, na) {
  if (band === undefined) band = 0.35
  if (na === undefined) na = 0.35
  var d = Math.hypot(x - ex, y - ey) / m
  return clamp((p * (1 + band) - d + (n - 0.5) * na) / band)
}

// Left-to-right hold fill.
function holdOf(hold, w, x, n, band) {
  if (band === undefined) band = 0.25
  if (hold <= 0) return 0
  return clamp((hold * (1 + band) - x / w + (n - 0.5) * 0.25) / band)
}

// mulberry32, as the reference's rng(seed): deterministic per control.
function rng(seed) {
  var s = seed | 0
  return function() {
    s = (s + 0x6D2B79F5) | 0
    var t = Math.imul(s ^ (s >>> 15), 1 | s)
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

// A stable seed from a string (the control's label or id).
function seedOf(str) {
  var h = 2166136261
  var s = String(str)
  for (var i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 16777619) }
  return h >>> 0
}

// Text scramble: characters resolve left to right over the progress; spaces stay.
function scramble(text, progress, glyphs, seed, t) {
  if (progress >= 1 || progress < 0) return text
  var r = rng(seed * 7 + Math.floor(t * 30))
  var g = Array.from(glyphs)
  var chars = Array.from(text)
  var out = ""
  for (var i = 0; i < chars.length; i++) {
    var ch = chars[i]
    out += (ch === " " || i < progress * chars.length) ? ch : g[Math.floor(r() * g.length)]
  }
  return out
}

function easeOut(t) { return 1 - Math.pow(1 - t, 3) }
