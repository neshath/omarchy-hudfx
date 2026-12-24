import QtQuick
import ".."

// Flow Field (fx.js:302). The control becomes a rushing stream flowing away from the side the cursor
// entered: caustics, streaks bent by turbulence, the cursor is a rock that sheds eddies, a click splashes
// and hold turns it into rapids.
FxEffect {
  id: fx
  readonly property var s: surface
  property real lvl: 0
  property real clock: 0
  property real travel: 0
  property real dir: 1
  property var splashes: []

  labelColor: "#eafff8"
  labelMix: lvl * 0.6
  halo: lvl * 0.8
  haloColor: "#0a1a24"
  bracketColor: palette ? palette.cyn : "#7dcfff"
  busy: lvl > 0.01 || splashes.length > 0

  function frame(dt) {
    var p = s.reveal, hold = s.hold, on = p > 0.05 || hold > 0
    clock += dt
    if (lvl < 0.01 && on) dir = s.entryX < width / 2 ? 1 : -1
    lvl += ((on ? 1 : 0) - lvl) * (1 - Math.exp(-6 * dt))
    if (lvl < 0.003 && !on) lvl = 0
    travel += (42 + 78 * p + 200 * hold) * dir * dt * 0.55
    var cs = newClicks(), sp = splashes.slice()
    for (var i = 0; i < cs.length; i++) sp.push({ x: cs[i].x, y: cs[i].y, t0: clock })
    splashes = sp.filter(function(q) { return clock - q.t0 < 0.9 }).slice(-3)
  }
  function splash(i) { var q = splashes[i]; return q ? Qt.vector4d(q.x, q.y, (clock - q.t0) / 0.9, 0) : Qt.vector4d(0, 0, -1, 0) }
  function reset() { lvl = 0; splashes = [] }
  function mixv(a, b, t) { var x = Qt.color(a), y = Qt.color(b); return Qt.vector4d(x.r + (y.r - x.r) * t, x.g + (y.g - x.g) * t, x.b + (y.b - x.b) * t, 1) }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.lvl > 0.004 || fx.splashes.length > 0
    property size size: Qt.size(width, height)
    property real lvl: fx.lvl
    property real flowX: 0
    property real turb: fx.s ? (110 + 120 * fx.s.hold) * (0.5 + 0.5 * fx.s.reveal) : 110
    property real clock: fx.clock
    property real travel: fx.travel
    property real inside: fx.s && fx.s.inside ? 1 : 0
    property point cursor: Qt.point(fx.s ? fx.s.cursorX : 0, fx.s ? fx.s.cursorY : 0)
    property vector4d cDeep: fx.mixv(fx.palette ? fx.palette.bg3 : "#16161e", fx.palette ? fx.palette.blu : "#7aa2f7", 0.28)
    property vector4d cMid: fx.mixv(fx.palette ? fx.palette.cyn : "#7dcfff", fx.palette ? fx.palette.grn : "#9ece6a", 0.45)
    property vector4d sp0: fx.splash(0)
    property vector4d sp1: fx.splash(1)
    property vector4d sp2: fx.splash(2)
    fragmentShader: Qt.resolvedUrl("../shaders/flow.frag.qsb")
  }
}
