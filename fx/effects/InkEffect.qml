import QtQuick
import ".."

// Ink Bleed (fx.js:52). Ink floods in from the entry point and is carried by a slow curl-noise current;
// the cursor stirs it and leaves a trail when moving fast, a click splats ink (red on danger controls),
// hold bleeds red in from the left. When the hover ends the ink fades out. Simulated on the GPU.
FxEffect {
  id: fx
  readonly property var s: surface
  property real clock: 0
  property real lastHot: -99
  property real dtv: 0.016
  property vector4d splat: Qt.vector4d(0, 0, 0, 0)

  labelColor: palette ? palette.fg : "#ffffff"
  labelMix: 0
  halo: s ? Math.max(s.reveal, s.hold) * 0.9 : 0
  haloColor: palette ? palette.bg : "#000000"
  bracketColor: palette ? palette.blu : "#7aa2f7"
  busy: clock - lastHot < 2.5

  function frame(dt) {
    clock += dt; dtv = dt
    if (s.reveal > 0.01 || s.hold > 0 || s.inside) lastHot = clock
    var cs = newClicks()
    splat = cs.length ? Qt.vector4d(cs[cs.length - 1].x, cs[cs.length - 1].y, 1.5, s.holdToAct ? 1 : 0) : Qt.vector4d(0, 0, 0, 0)
    sim.tick()
  }
  function reset() { lastHot = -99; sim.resetNext = true }

  SimChain {
    id: sim
    gw: Math.max(4, Math.ceil(fx.width / 3)); gh: Math.max(4, Math.ceil(fx.height / 3))
    steps: 1
    shader: Qt.resolvedUrl("../shaders/ink_step.frag.qsb")
    size: Qt.size(fx.width, fx.height)
    entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    m: fx.s ? Math.max(1, fx.s.m) : 1
    p: fx.s ? fx.s.reveal : 0
    hold: fx.s ? fx.s.hold : 0
    clock: fx.clock
    inside: fx.s && fx.s.inside ? 1 : 0
    cursor: Qt.point(fx.s ? fx.s.cursorX : 0, fx.s ? fx.s.cursorY : 0)
    vel: Qt.point(fx.s ? fx.s.velX : 0, fx.s ? fx.s.velY : 0)
    u0: fx.splat
    u1: Qt.vector4d(fx.dtv, fx.s && !fx.s.inside && fx.s.hold <= 0 ? 1 : 0, fx.s && fx.s.inside && fx.s.speed > 40 ? Math.min(0.12, fx.s.speed * 0.00018) : 0, 0)
  }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.busy
    property size grid: sim.grid
    property variant field: sim.state
    property vector4d cInk: { var a = Qt.color(fx.palette ? fx.palette.blu : "#7aa2f7"), b = Qt.color(fx.palette ? fx.palette.acc : "#7aa2f7"); return Qt.vector4d(a.r * 0.75 + b.r * 0.25, a.g * 0.75 + b.g * 0.25, a.b * 0.75 + b.b * 0.25, 1) }
    property vector4d cRim: fx.pv("byel", "#e0af68")
    property vector4d cDeep: fx.pv("mag", "#bb9af7")
    property vector4d cRed: fx.pv("red", "#f7768e")
    fragmentShader: Qt.resolvedUrl("../shaders/ink.frag.qsb")
  }
}
