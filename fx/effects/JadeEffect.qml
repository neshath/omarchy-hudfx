import QtQuick
import ".."

// Crystal Jade (fx2.js:304). The control crystallises facet by facet from the entry point into
// translucent jade; facets catch the cursor's light, a click sends a refraction wave and a ring of
// sparkles, hold glows from within and flares when it completes.
FxEffect {
  id: fx
  readonly property var s: surface
  property real g: 0
  property real clock: 0
  property real flashT: -9
  property var waves: []
  property bool fired: false
  readonly property real flash: Math.max(0, 1 - (clock - flashT) / 0.45)
  readonly property real glowV: (s ? s.hold * 0.5 : 0) + (clock - flashT < 0.5 ? (1 - (clock - flashT) / 0.5) * 0.8 : 0)

  labelColor: "#ecfff6"
  labelMix: Math.min(1, g)
  halo: Math.min(1, g) * 0.9
  haloColor: "#08281d"
  bracketColor: "#7fe0b0"
  busy: g > 0 || waves.length > 0 || sparks.alive

  function frame(dt) {
    var hold = s.hold, tgt = (s.reveal > 0.5 || hold > 0) ? 1.25 : 0
    clock += dt
    g = tgt > g ? Math.min(tgt, g + dt * 2.1) : Math.max(0, g - dt * 3.2)
    var cs = newClicks(), w = waves.slice()
    for (var i = 0; i < cs.length; i++) {
      w.push({ x: cs[i].x, y: cs[i].y, t0: clock })
      sparks.burst(cs[i].x, cs[i].y, 16, "star", [fx.palette ? fx.palette.cyn : "#7dcfff", "#ffffff", fx.palette ? fx.palette.byel : "#e0af68", fx.palette ? fx.palette.bmag : "#bb9af7"], 70, 0, 0.6)
    }
    if (hold > 0.995 && !fired) {
      fired = true; flashT = clock
      sparks.burst(width / 2, height / 2, 30, "star", ["#ffffff", fx.palette ? fx.palette.cyn : "#7dcfff"], 90, 0, 0.85)
    }
    if (hold < 0.5) fired = false
    waves = w.filter(function(q) { return clock - q.t0 < 1 }).slice(-3)
  }
  function wave(i) { var q = waves[i]; return q ? Qt.vector4d(q.x, q.y, clock - q.t0, 0) : Qt.vector4d(0, 0, -1, 0) }
  function reset() { g = 0; waves = []; fired = false }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.g > 0
    property size size: Qt.size(width, height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real m: fx.s ? Math.max(1, fx.s.m) : 1
    property real g: fx.g
    property real hold: fx.s ? fx.s.hold : 0
    property real glow: fx.glowV
    property real clock: fx.clock
    property real seed: fx.s ? fx.s.seed % 97 : 0
    property point light: fx.s && fx.s.inside ? Qt.point(fx.s.cursorX, fx.s.cursorY) : Qt.point(width * (0.5 + 0.45 * Math.sin(fx.clock * 0.7)), -20)
    property real flash: fx.flash
    property vector4d cJade: { var a = Qt.color(fx.palette ? fx.palette.grn : "#9ece6a"), b = Qt.color("#3fb07c"); return Qt.vector4d(a.r + (b.r - a.r) * 0.45, a.g + (b.g - a.g) * 0.45, a.b + (b.b - a.b) * 0.45, 1) }
    property vector4d wv0: fx.wave(0)
    property vector4d wv1: fx.wave(1)
    property vector4d wv2: fx.wave(2)
    fragmentShader: Qt.resolvedUrl("../shaders/jade.frag.qsb")
  }

  Sparks { id: sparks; gravity: 0; running: fx.s ? fx.s.active : false }
}
