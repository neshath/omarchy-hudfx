import QtQuick
import ".."

// Aurora (fx3.js:229). Northern-lights curtains ripple across a starry sky, spreading from the entry
// point; they brighten under the cursor, a click sends a shimmer along them, and hold blooms them violet.
FxEffect {
  id: fx
  readonly property var s: surface
  property real lvl: 0
  property real clock: 0
  property var rips: []        // { x, t0, big }
  property bool fired: false

  labelColor: "#e9fff6"
  labelMix: lvl * 0.7
  halo: lvl * 0.8
  haloColor: "#040816"
  bracketColor: "#2fe3cf"
  busy: lvl > 0.01 || sparks.alive

  function frame(dt) {
    var p = s.reveal, hold = s.hold, on = p > 0.05 || hold > 0
    clock += dt
    lvl += ((on ? 1 : 0) - lvl) * (1 - Math.exp(-5 * dt))
    if (lvl < 0.002 && !on) lvl = 0
    var cs = newClicks(), r = rips.slice()
    for (var i = 0; i < cs.length; i++) r.push({ x: cs[i].x, t0: clock, big: 0 })
    if (hold > 0.995 && !fired) {
      fired = true; r.push({ x: width / 2, t0: clock, big: 1 })
      sparks.burst(width / 2, height / 2, 24, "star", ["#c9ffe6", "#ffffff", "#d8c4ff"], 130, 10)
    }
    if (hold < 0.5) fired = false
    rips = r.filter(function(q) { return clock - q.t0 < 1.4 }).slice(-4)
  }
  function rip(i) { var q = rips[i]; return q ? Qt.vector4d(q.x, clock - q.t0, q.big, 0) : Qt.vector4d(0, -1, 0, 0) }
  function reset() { lvl = 0; rips = []; fired = false }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.lvl > 0.004
    property size size: Qt.size(width, height)
    property real ex: fx.s ? fx.s.entryX : 0
    property real spread: fx.s ? (fx.s.hold > 0 ? 1e5 : fx.s.reveal * width * 1.35) : 0
    property real lvl: fx.lvl
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real inside: fx.s && fx.s.inside ? 1 : 0
    property point cursor: Qt.point(fx.s ? fx.s.cursorX : 0, fx.s ? fx.s.cursorY : 0)
    property real intensity: Math.min(1.3, fx.intensity)
    property vector4d r0: fx.rip(0)
    property vector4d r1: fx.rip(1)
    property vector4d r2: fx.rip(2)
    property vector4d r3: fx.rip(3)
    fragmentShader: Qt.resolvedUrl("../shaders/aurora.frag.qsb")
  }

  Sparks { id: sparks; gravity: 60; running: fx.s ? fx.s.active : false }
}
