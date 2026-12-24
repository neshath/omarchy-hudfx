import QtQuick
import ".."

// Thermal (fx.js:188). A heat camera: the reveal warms the control from the entry point, the cursor is a
// torch that leaves a trail, a click is a hot spot, hold pours heat in from the left; heat rises and
// cools. The field is simulated on the GPU (a half-float texture fed back into itself each tick).
FxEffect {
  id: fx
  readonly property var s: surface
  readonly property int gw: Math.max(4, Math.ceil(width / 4))
  readonly property int gh: Math.max(4, Math.ceil(height / 4))
  property real clock: 0
  property real lastHot: -99
  property vector4d click: Qt.vector4d(0, 0, 0, 0)
  property real torch: 0
  property bool resetNext: true

  labelColor: palette ? palette.bg : "#000000"
  labelMix: s ? Math.min(1, s.hold * 1.4) : 0
  halo: s ? Math.max(s.reveal, s.hold) * 0.7 : 0
  haloColor: palette ? palette.bg : "#000000"
  bracketColor: palette ? palette.ora : "#ff9e64"
  busy: clock - lastHot < 4

  function frame(dt) {
    clock += dt
    if (s.reveal > 0.01 || s.hold > 0 || s.inside) lastHot = clock
    var cs = newClicks()
    click = cs.length ? Qt.vector4d(cs[cs.length - 1].x, cs[cs.length - 1].y, 0.9, 0) : Qt.vector4d(0, 0, 0, 0)
    torch = s.inside ? Math.max(0, Math.min(0.22, 0.035 + s.speed * 0.00055)) : 0
    state.scheduleUpdate()
    if (resetNext) Qt.callLater(function() { fx.resetNext = false })
  }
  function reset() { lastHot = -99; resetNext = true }

  ShaderEffect {
    id: step
    width: fx.gw; height: fx.gh
    property variant prev: state
    property size grid: Qt.size(fx.gw, fx.gh)
    property size size: Qt.size(fx.width, fx.height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real m: fx.s ? Math.max(1, fx.s.m) : 1
    property real p: fx.s ? fx.s.reveal : 0
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real inside: fx.s && fx.s.inside ? 1 : 0
    property point cursor: Qt.point(fx.s ? fx.s.cursorX : 0, fx.s ? fx.s.cursorY : 0)
    property real torch: fx.torch
    property vector4d click: fx.click
    property real reset: fx.resetNext ? 1 : 0
    fragmentShader: Qt.resolvedUrl("../shaders/thermal_step.frag.qsb")
  }
  ShaderEffectSource {
    id: state
    width: 0; height: 0
    sourceItem: step; recursive: true; live: false; hideSource: true; smooth: true
    format: ShaderEffectSource.RGBA16F
    textureSize: Qt.size(fx.gw, fx.gh)
  }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.busy
    property size grid: Qt.size(fx.gw, fx.gh)
    property variant heat: state
    property vector4d s0: fx.pv("bg", "#1a1b26", 0)
    property vector4d s1: fx.pv("bgL", "#24283b", 0.35)
    property vector4d s2: fx.pv("sel", "#33467c", 0.62)
    property vector4d s3: fx.pv("grn", "#9ece6a", 0.78)
    property vector4d s4: fx.pv("yel", "#e0af68", 0.88)
    property vector4d s5: fx.pv("red", "#f7768e", 0.94)
    property vector4d s6: fx.pv("ora", "#ff9e64", 1)
    property vector4d s7: fx.pv("fg", "#c0caf5", 1)
    property vector4d cIso: fx.pv("fg", "#c0caf5")
    fragmentShader: Qt.resolvedUrl("../shaders/thermal.frag.qsb")
  }
}
