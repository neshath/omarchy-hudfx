import QtQuick
import ".."

// Pixel-Sort Melt (fx.js:218). Columns of theme colours drip down from the top edge, longest near the
// entry point and spreading with the reveal; hold melts the control red from the left.
FxEffect {
  id: fx
  readonly property var s: surface
  property real clock: 0

  labelColor: "#ffffff"
  labelMix: s ? Math.min(1, s.reveal) * 0.8 : 0
  halo: s ? Math.max(s.reveal, s.hold) : 0
  haloColor: "#000000"
  bracketColor: palette ? palette.mag : "#bb9af7"
  busy: false

  function frame(dt) { clock += dt }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.s && (fx.s.reveal > 0.003 || fx.s.hold > 0)
    property size size: Qt.size(width, height)
    property real ex: fx.s ? fx.s.entryX : 0
    property real p: fx.s ? fx.s.reveal : 0
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real seed: fx.s ? fx.s.seed % 1000 : 0
    property vector4d c0: fx.pv("red", "#f7768e")
    property vector4d c1: fx.pv("yel", "#e0af68")
    property vector4d c2: fx.pv("ora", "#ff9e64")
    property vector4d c3: fx.pv("mag", "#bb9af7")
    property vector4d c4: fx.pv("grn", "#9ece6a")
    property vector4d c5: fx.pv("blu", "#7aa2f7")
    property vector4d c6: fx.pv("cyn", "#7dcfff")
    fragmentShader: Qt.resolvedUrl("../shaders/melt.frag.qsb")
  }
}
