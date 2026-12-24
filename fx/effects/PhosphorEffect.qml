import QtQuick
import ".."

// Phosphor (fx.js:252). On entry a bright beam rasters down the control and leaves glowing 2 px
// scanlines in the accent; they fade with the reveal. Hold paints cyan from the left; a click flashes.
FxEffect {
  id: fx
  readonly property var s: surface
  property real clock: 0
  property real flashT: -9
  readonly property real flash: Math.max(0, Math.exp(-(clock - flashT) * 11) - 0.01)

  labelColor: palette ? palette.bg : "#000000"
  // the lit scanlines are bright, so the label goes dark over them (as in the reference)
  labelMix: s ? Math.min(1, Math.max(s.reveal * 1.15, s.hold * 1.5)) : 0
  halo: s ? s.reveal * 0.6 : 0
  haloColor: palette ? palette.bg : "#000000"
  bracketColor: palette ? palette.acc : "#7aa2f7"
  busy: flash > 0.01

  function frame(dt) {
    clock += dt
    if (newClicks().length) flashT = clock
  }
  function reset() { flashT = -9 }

  ShaderEffect {
    anchors.fill: parent
    visible: (fx.s && (fx.s.reveal > 0.003 || fx.s.hold > 0)) || fx.flash > 0.01
    property size size: Qt.size(width, height)
    property real p: fx.s ? fx.s.reveal : 0
    property real since: fx.s ? fx.s.time - fx.s.enterTime : 9
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real flash: fx.flash
    property vector4d cAcc: fx.pv("acc", "#7aa2f7")
    property vector4d cCyan: fx.pv("bcyn", "#7dcfff")
    fragmentShader: Qt.resolvedUrl("../shaders/phosphor.frag.qsb")
  }
}
