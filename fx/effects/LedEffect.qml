import QtQuick
import ".."

// LED Matrix (fx.js:278). A 6 px LED grid lights a soft spot that follows the cursor (from the entry
// point), stray LEDs twinkle, a click sends a ring through the matrix and hold fills it red from the left.
FxEffect {
  id: fx
  readonly property var s: surface
  property real lvl: 0
  property real clock: 0
  property var rings: []

  labelColor: palette ? palette.fg : "#ffffff"
  labelMix: 0
  halo: lvl * 0.8
  haloColor: palette ? palette.bg : "#000000"
  bracketColor: palette ? palette.acc : "#7aa2f7"
  busy: lvl > 0.01 || rings.length > 0

  function frame(dt) {
    var on = s.reveal > 0.02 || s.hold > 0
    clock += dt
    lvl += ((on ? 1 : 0) - lvl) * (1 - Math.exp(-6 * dt))
    if (lvl < 0.003 && !on) lvl = 0
    var cs = newClicks(), r = rings.slice()
    for (var i = 0; i < cs.length; i++) r.push({ x: cs[i].x, y: cs[i].y, t0: clock })
    rings = r.filter(function(q) { return clock - q.t0 < 1.3 }).slice(-4)
  }
  function ring(i) { var q = rings[i]; return q ? Qt.vector4d(q.x, q.y, (clock - q.t0) / 1.3, 0) : Qt.vector4d(0, 0, -1, 0) }
  function reset() { lvl = 0; rings = [] }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.lvl > 0.003 || fx.rings.length > 0
    property size size: Qt.size(width, height)
    property point origin: fx.s && fx.s.inside ? Qt.point(fx.s.cursorX, fx.s.cursorY) : Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real p: fx.s ? fx.s.reveal : 0
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real m: fx.s ? Math.max(1, fx.s.m) : 1
    property real lvl: fx.lvl
    property vector4d c0: fx.pv("acc", "#7aa2f7")
    property vector4d c1: fx.pv("bmag", "#bb9af7")
    property vector4d c2: fx.pv("bcyn", "#7dcfff")
    property vector4d c3: fx.pv("red", "#f7768e")
    property vector4d cFg: fx.pv("fg", "#c0caf5")
    property vector4d r0: fx.ring(0)
    property vector4d r1: fx.ring(1)
    property vector4d r2: fx.ring(2)
    property vector4d r3: fx.ring(3)
    fragmentShader: Qt.resolvedUrl("../shaders/led.frag.qsb")
  }
}
