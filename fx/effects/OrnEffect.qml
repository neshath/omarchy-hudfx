import QtQuick
import ".."
import "../Interaction.js" as Ix

// Ornaments (fx3.js:140). Baubles drop on threads from the top edge where the reveal reaches, settle on
// a spring and swing like pendulums when brushed; a click knocks the nearest one; hold makes them glow
// and sway together, and a finished hold bursts stars from every bauble.
FxEffect {
  id: fx
  readonly property var s: surface
  property real lvl: 0
  property real clock: 0
  property bool fired: false
  property var list: []
  property real builtW: -1
  property real builtH: -1
  property var av: []
  property var bv: []
  property bool moving: false
  readonly property var cols: ["#c8202c", "#f2c14e", "#1d8a3c", "#3b7ff0", "#cdd6e1"]

  labelColor: "#fff8ec"
  labelMix: lvl * 0.4
  halo: lvl * 0.7
  haloColor: "#06080e"
  bracketColor: "#f2c14e"
  busy: lvl > 0.01 || sparks.alive || moving

  function build() {
    var r = Ix.rng((s.seed * 71 + 3) | 0), n = Math.min(8, Math.max(2, Math.round(width / 64))), out = []
    for (var i = 0; i < n; i++) {
      var rad = 5.4 + r() * 1.8, maxL = Math.max(4, height - 6 - rad * 2)
      var L = 3 + r() * Math.max(1, Math.min(maxL - 3, 15))
      out.push({ x: (i + 0.5) * width / n + (r() - 0.5) * width / n * 0.4, L: L, rad: rad,
                 c: (i * 2 + Math.floor(r() * 5)) % 5, sty: r() < 0.45 ? 1 : r() < 0.5 ? 2 : 0,
                 th: 0, om: 0, drop: 0, dv: 0, bx: -1, by: 0 })
    }
    list = out; builtW = width; builtH = height
  }

  function frame(dt) {
    if (builtW !== width || builtH !== height || !list.length) build()
    var p = s.reveal, hold = s.hold, on = p > 0.05 || hold > 0
    clock += dt
    lvl += ((on ? 1 : 0) - lvl) * (1 - Math.exp(-7 * dt))
    if (lvl < 0.002 && !on) lvl = 0
    var cs = newClicks(), any = false, A = [], B = []
    if (hold > 0.995 && !fired) {
      fired = true
      for (var f = 0; f < list.length; f++) if (list[f].bx >= 0)
        sparks.burst(list[f].bx, list[f].by, 12, "star", ["#ffe28a", "#ffffff", cols[list[f].c]], 90, 30)
    }
    if (hold < 0.5) fired = false
    for (var i = 0; i < 8; i++) {
      var b = list[i]
      if (!b) { A.push(Qt.vector4d(0, 0, 0, 0)); B.push(Qt.vector4d(0, 0, 0, 0)); continue }
      var v = hold > 0 || Ix.coverOf(p, s.entryX, s.entryY, s.m, b.x, height / 2, 0.5, 0.5, 0) > 0.35 ? 1 : 0
      b.dv += (v - b.drop) * 170 * dt - b.dv * 8.5 * dt; b.drop += b.dv * dt
      if (b.drop < 0.02 && !v) { b.bx = -1; b.drop = Math.max(0, b.drop); A.push(Qt.vector4d(0, 0, 0, 0)); B.push(Qt.vector4d(0, 0, 0, 0)); continue }
      any = true
      var len = Math.max(0, b.L * b.drop), g = 9.8 * 36 / (b.L + b.rad + 4)
      b.om += (-g * Math.sin(b.th) - b.om * 1.5) * dt + hold * Math.sin(clock * 4.2) * 7 * dt
      var bx = b.x + Math.sin(b.th) * (len + b.rad), by = Math.cos(b.th) * (len + b.rad)
      b.bx = bx; b.by = by
      if (s.inside) {
        var dx = bx - s.cursorX, dy = by - s.cursorY
        if (dx * dx + dy * dy < (b.rad + 11) * (b.rad + 11)) b.om += Ix.clamp(s.velX, -700, 700) * 0.0032
      }
      for (var k = 0; k < cs.length; k++) if (Math.abs(cs[k].x - bx) < 34) {
        b.om += (cs[k].x < bx ? 1 : -1) * 7
        sparks.burst(bx, by, 14, "star", ["#ffe28a", "#ffffff", cols[b.c]], 80, 30, 0.8)
      }
      b.th = Ix.clamp(b.th + b.om * dt, -1.2, 1.2)
      var sc = Ix.clamp(b.drop * 1.2, 0, 1.15)
      A.push(Qt.vector4d(b.x, len, b.th, b.rad * sc)); B.push(Qt.vector4d(b.c, b.sty, 0, 0))
    }
    av = A; bv = B
    moving = any
  }
  function reset() { lvl = 0; fired = false; list = []; moving = false }
  function at(arr, i) { return arr && arr[i] ? arr[i] : Qt.vector4d(0, 0, 0, 0) }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.lvl > 0.004 || fx.moving
    property size size: Qt.size(width, height)
    property real lvl: fx.lvl
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real intensity: Math.min(1.3, fx.intensity)
    property vector4d a0: fx.at(fx.av, 0)
    property vector4d a1: fx.at(fx.av, 1)
    property vector4d a2: fx.at(fx.av, 2)
    property vector4d a3: fx.at(fx.av, 3)
    property vector4d a4: fx.at(fx.av, 4)
    property vector4d a5: fx.at(fx.av, 5)
    property vector4d a6: fx.at(fx.av, 6)
    property vector4d a7: fx.at(fx.av, 7)
    property vector4d b0: fx.at(fx.bv, 0)
    property vector4d b1: fx.at(fx.bv, 1)
    property vector4d b2: fx.at(fx.bv, 2)
    property vector4d b3: fx.at(fx.bv, 3)
    property vector4d b4: fx.at(fx.bv, 4)
    property vector4d b5: fx.at(fx.bv, 5)
    property vector4d b6: fx.at(fx.bv, 6)
    property vector4d b7: fx.at(fx.bv, 7)
    fragmentShader: Qt.resolvedUrl("../shaders/orn.frag.qsb")
  }

  Sparks { id: sparks; gravity: 120; running: fx.s ? fx.s.active : false }
}
