import QtQuick
import ".."

// Liquid (fx.js:167). The control becomes a water surface: the cursor drags a wake, the entry point
// bobs, a click drops a stone; caustics, highlights and shading come from a GPU wave simulation. On an
// ambient surface with no pointer (panel previews) a ghost point wanders and drips instead.
FxEffect {
  id: fx
  readonly property var s: surface
  property real clock: 0
  property real lastHot: -99
  property vector4d cur: Qt.vector4d(0, 0, 0, 1)
  property vector4d click: Qt.vector4d(0, 0, 0, 1)
  property vector4d bob: Qt.vector4d(0, 0, 0, 1)
  property real nextDrip: 0
  readonly property bool ghost: s ? s.ambient && !s.inside : false

  labelColor: palette ? palette.fg : "#ffffff"
  labelMix: 0
  halo: s ? s.reveal * 0.6 : 0
  haloColor: palette ? palette.bg : "#000000"
  bracketColor: palette ? palette.acc : "#7aa2f7"
  busy: clock - lastHot < 3

  function frame(dt) {
    clock += dt
    if (s.reveal > 0.01 || s.hold > 0 || s.inside) lastHot = clock
    var cs = newClicks()
    click = cs.length ? Qt.vector4d(cs[cs.length - 1].x, cs[cs.length - 1].y, -2.6, 2) : Qt.vector4d(0, 0, 0, 1)
    cur = s.inside && s.speed > 2 ? Qt.vector4d(s.cursorX, s.cursorY, -Math.min(0.3, s.speed * 0.00045), 5 / 3) : Qt.vector4d(0, 0, 0, 1)
    if (ghost && !cs.length && clock >= nextDrip) {
      nextDrip = clock + 1.1 + Math.random() * 1.2
      click = Qt.vector4d(width * (0.15 + 0.7 * Math.random()), height * (0.2 + 0.6 * Math.random()), -1.6, 1.6)
    }
    if (ghost) cur = Qt.vector4d(width * (0.5 + 0.42 * Math.sin(clock * 0.9)), height * (0.5 + 0.34 * Math.sin(clock * 1.37 + 1)), -0.12, 5 / 3)
    bob = s.inside && s.reveal > 0.05 ? Qt.vector4d(s.entryX, s.entryY, Math.sin(clock * 11) * 0.08 * s.reveal + (s.hold > 0 ? Math.sin(clock * 17) * 0.3 * s.hold : 0), 5 / 3) : Qt.vector4d(0, 0, 0, 1)
    sim.tick()
  }
  function reset() { lastHot = -99; sim.resetNext = true }

  SimChain {
    id: sim
    gw: Math.max(5, Math.ceil(fx.width / 3)); gh: Math.max(5, Math.ceil(fx.height / 3))
    steps: 2
    shader: Qt.resolvedUrl("../shaders/wave_step.frag.qsb")
    size: Qt.size(fx.width, fx.height)
    // drop radii are in cells: scale them to px for the shader (cell = 3 px)
    u0: Qt.vector4d(fx.cur.x, fx.cur.y, fx.cur.z, fx.cur.w * 3)
    u1: Qt.vector4d(fx.click.x, fx.click.y, fx.click.z, fx.click.w * 3)
    u2: Qt.vector4d(fx.bob.x, fx.bob.y, fx.bob.z, fx.bob.w * 3)
  }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.busy
    property size grid: sim.grid
    property size size: Qt.size(width, height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real m: fx.s ? Math.max(1, fx.s.m) : 1
    property real p: fx.s ? fx.s.reveal : 0
    property variant field: sim.state
    property vector4d cAcc: fx.pv("acc", "#7aa2f7")
    property vector4d cMag: fx.pv("mag", "#bb9af7")
    property vector4d cBg3: fx.pv("bg3", "#16161e")
    fragmentShader: Qt.resolvedUrl("../shaders/wave.frag.qsb")
  }
}
