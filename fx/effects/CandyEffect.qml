import QtQuick
import ".."
import "../Interaction.js" as Ix

// Candy Cane (fx3.js:111). Best on wide rows and buttons. Click drops a peppermint swirl; a finished hold
// drops five swirls along the control and a star burst, and the stripes spin up while holding.
FxEffect {
  id: fx
  readonly property var s: surface
  property real lvl: 0
  property real off: 0
  property real rr: 0
  property real clock: 0
  property var swirls: []      // { x, y, t0 }
  property bool fired: false

  labelColor: "#ffffff"
  labelMix: lvl
  halo: lvl * 0.95
  haloColor: "#5a0610"
  bracketColor: palette ? palette.acc : "#7aa2f7"
  busy: lvl > 0.01 || swirls.length > 0 || sparks.alive

  function frame(dt) {
    var p = s.reveal, hold = s.hold, on = p > 0.05 || hold > 0
    clock += dt
    lvl += ((on ? 1 : 0) - lvl) * (1 - Math.exp(-8 * dt))
    if (lvl < 0.001 && !on) lvl = 0
    off += dt * (22 + 40 * p + 260 * hold * hold)
    var cs = newClicks(), sw = swirls.slice()
    for (var i = 0; i < cs.length; i++) sw.push({ x: cs[i].x, y: cs[i].y, t0: clock })
    if (hold > 0.995 && !fired) {
      fired = true
      for (var k = 0; k < 5; k++) sw.push({ x: width * (0.12 + 0.19 * k), y: height / 2, t0: clock + k * 0.05 })
      sparks.burst(width / 2, height / 2, 26, "star", ["#ffffff", "#ff4a4a", "#4fd06f"], 120, 20)
    }
    if (hold < 0.5) fired = false
    swirls = sw.filter(function(q) { return clock - q.t0 < 1.1 }).slice(-8)
    var target = hold > 0 ? 1e4 : s.m * p * 1.25
    rr += (target - rr) * (1 - Math.exp(-12 * dt))
  }
  function swirlAt(i) {
    var q = swirls[i]
    return q ? Qt.vector4d(q.x, q.y, (clock - q.t0) / 1.1, 1) : Qt.vector4d(0, 0, -1, 0)
  }
  function reset() { lvl = 0; rr = 0; swirls = []; fired = false }

  ShaderEffect {
    id: shader
    anchors.fill: parent
    visible: fx.lvl > 0.005 || fx.swirls.length > 0
    property size size: Qt.size(width, height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real rr: Math.min(fx.rr, 1e4)
    property real lvl: fx.lvl
    property real off: fx.off
    property real hold: fx.s ? fx.s.hold : 0
    property real sheenX: (fx.clock * (90 + 500 * hold)) % (width + 160) - 80
    property real intensity: Math.min(1, fx.intensity)
    property vector4d sw0: fx.swirlAt(0)
    property vector4d sw1: fx.swirlAt(1)
    property vector4d sw2: fx.swirlAt(2)
    property vector4d sw3: fx.swirlAt(3)
    property vector4d sw4: fx.swirlAt(4)
    property vector4d sw5: fx.swirlAt(5)
    property vector4d sw6: fx.swirlAt(6)
    property vector4d sw7: fx.swirlAt(7)
    fragmentShader: Qt.resolvedUrl("../shaders/candy.frag.qsb")
  }

  Sparks { id: sparks; gravity: 120; running: fx.s ? fx.s.active : false }
}
