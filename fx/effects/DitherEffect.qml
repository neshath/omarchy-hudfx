import QtQuick
import ".."

// Flow Dither (fx.js:9). An ordered-dither noise field: the reveal floods in from the entry point in the
// theme's accent (slightly lighter at the core), the cursor glows in the foreground, a click sends a
// light-accent ring, and hold sweeps red across from the left.
FxEffect {
  id: fx
  readonly property var s: surface
  property real lvl: 0
  property real clock: 0
  property var waves: []

  labelColor: palette ? palette.bg : "#000000"
  labelMix: s ? Math.max(0, s.reveal - 0.6) * 2.2 : 0
  halo: 0
  bracketColor: palette ? palette.acc : "#7aa2f7"
  busy: lvl > 0.01 || waves.length > 0

  function frame(dt) {
    var on = s.reveal > 0.02 || s.hold > 0 || s.inside
    clock += dt
    lvl += ((on ? 1 : 0) - lvl) * (1 - Math.exp(-6 * dt))
    if (lvl < 0.003 && !on) lvl = 0
    var cs = newClicks(), w = waves.slice()
    for (var i = 0; i < cs.length; i++) w.push({ x: cs[i].x, y: cs[i].y, t0: clock })
    waves = w.filter(function(q) { return clock - q.t0 < 1.5 }).slice(-4)
  }
  function wave(i) { var q = waves[i]; return q ? Qt.vector4d(q.x, q.y, (clock - q.t0) / 1.5, 0) : Qt.vector4d(0, 0, -1, 0) }
  function reset() { lvl = 0; waves = [] }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.lvl > 0.003 || fx.waves.length > 0
    property size size: Qt.size(width, height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real m: fx.s ? Math.max(1, fx.s.m) : 1
    property real p: fx.s ? fx.s.reveal : 0
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real inside: fx.s && fx.s.inside ? 1 : 0
    property point cursor: Qt.point(fx.s ? fx.s.cursorX : 0, fx.s ? fx.s.cursorY : 0)
    property real lvl: fx.lvl
    property vector4d cMuted: fx.pv("muted", "#565f89")
    property vector4d cAcc: fx.pv("acc", "#7aa2f7")
    property vector4d cYel: fx.pv("yel", "#e0af68")
    property vector4d cOra: fx.pv("ora", "#ff9e64")
    property vector4d cRed: fx.pv("red", "#f7768e")
    property vector4d cFg: fx.pv("fg", "#c0caf5")
    property vector4d w0: fx.wave(0)
    property vector4d w1: fx.wave(1)
    property vector4d w2: fx.wave(2)
    property vector4d w3: fx.wave(3)
    fragmentShader: Qt.resolvedUrl("../shaders/dither.frag.qsb")
  }
}
