import QtQuick
import ".."

// ASCII Stream (fx.js:355). A character grid: drifting noise leaves faint glyphs, the reveal ramps them
// up from the entry point into solid accent cells (the label flips to the background colour there),
// hold turns them red from the left, and a click sends a ring of random characters.
FxEffect {
  id: fx
  readonly property var s: surface
  property real lvl: 0
  property real clock: 0
  property var waves: []

  labelColor: palette ? palette.bg : "#000000"
  labelMix: s ? Math.min(1, Math.max(0, s.reveal - 0.7) * 3.4 + (s.hold > 0.99 ? 1 : 0)) : 0
  halo: 0
  bracketColor: palette ? palette.acc : "#7aa2f7"
  busy: lvl > 0.01 || waves.length > 0

  function frame(dt) {
    var on = s.reveal > 0.02 || s.hold > 0
    clock += dt
    lvl += ((on ? 1 : 0) - lvl) * (1 - Math.exp(-6 * dt))
    if (lvl < 0.003 && !on) lvl = 0
    var cs = newClicks(), w = waves.slice()
    for (var i = 0; i < cs.length; i++) w.push({ x: cs[i].x, y: cs[i].y, t0: clock })
    waves = w.filter(function(q) { return clock - q.t0 < 1.2 }).slice(-3)
  }
  function wave(i) { var q = waves[i]; return q ? Qt.vector4d(q.x, q.y, (clock - q.t0) / 1.2, 0) : Qt.vector4d(0, 0, -1, 0) }
  function reset() { lvl = 0; waves = [] }

  GlyphAtlas { id: atlas; glyphs: " .,:;-=+*#%@"; cellW: 7; cellH: 12; fontPx: 10 }
  ShaderEffectSource { id: atlasSrc; width: 0; height: 0; sourceItem: atlas; hideSource: true; smooth: false }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.lvl > 0.003 || fx.waves.length > 0
    property size size: Qt.size(width, height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real m: fx.s ? Math.max(1, fx.s.m) : 1
    property real p: fx.s ? fx.s.reveal : 0
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real lvl: fx.lvl
    property vector4d cMut: fx.pv("mut", "#565f89")
    property vector4d cAcc: fx.pv("acc", "#7aa2f7")
    property vector4d cRed: fx.pv("red", "#f7768e")
    property vector4d cFg: fx.pv("fg", "#c0caf5")
    property vector4d w0: fx.wave(0)
    property vector4d w1: fx.wave(1)
    property vector4d w2: fx.wave(2)
    property variant atlas: atlasSrc
    fragmentShader: Qt.resolvedUrl("../shaders/ascii.frag.qsb")
  }
}
