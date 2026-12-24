import QtQuick
import ".."

// Reaction–Diffusion (fx.js:116). Gray-Scott coral grows from the entry point and random seeds while
// hovered, a click seeds a blob, hold forces growth from the left in red and gold; uncovered areas melt
// away. Simulated on the GPU, six steps per tick.
FxEffect {
  id: fx
  readonly property var s: surface
  property real clock: 0
  property real lastHot: -99
  property vector4d click: Qt.vector4d(0, 0, 0, 0)

  labelColor: palette ? palette.fg : "#ffffff"
  labelMix: s ? Math.min(1, s.hold * 1.5) : 0   // the red hold pattern would swallow a red label
  halo: s ? Math.max(s.reveal, s.hold) * 0.9 : 0
  haloColor: palette ? palette.bg : "#000000"
  bracketColor: palette ? palette.grn : "#9ece6a"
  busy: clock - lastHot < 3

  function frame(dt) {
    clock += dt
    if (s.reveal > 0.01 || s.hold > 0) lastHot = clock
    var cs = newClicks()
    click = cs.length ? Qt.vector4d(cs[cs.length - 1].x, cs[cs.length - 1].y, 1, 0) : Qt.vector4d(0, 0, 0, 0)
    sim.tick()
  }
  function reset() { lastHot = -99; sim.resetNext = true }

  SimChain {
    id: sim
    gw: Math.max(4, Math.ceil(fx.width / 2)); gh: Math.max(4, Math.ceil(fx.height / 2))
    steps: 6
    shader: Qt.resolvedUrl("../shaders/rd_step.frag.qsb")
    size: Qt.size(fx.width, fx.height)
    entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    m: fx.s ? Math.max(1, fx.s.m) : 1
    p: fx.s ? fx.s.reveal : 0
    hold: fx.s ? fx.s.hold : 0
    clock: fx.clock
    u0: fx.click
    u1: fx.s && fx.s.time - fx.s.enterTime < 0.06 ? Qt.vector4d(fx.s.entryX, fx.s.entryY, 1, 0) : Qt.vector4d(0, 0, 0, 0)
  }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.busy
    property variant field: sim.state
    property vector4d cGrn: fx.pv("grn", "#9ece6a")
    property vector4d cCyn: fx.pv("cyn", "#7dcfff")
    property vector4d cRed: fx.pv("red", "#f7768e")
    property vector4d cYel: fx.pv("yel", "#e0af68")
    fragmentShader: Qt.resolvedUrl("../shaders/rd.frag.qsb")
  }
}
