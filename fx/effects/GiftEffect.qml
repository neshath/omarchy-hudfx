import QtQuick
import ".."

// Gift Wrap (fx3.js:185). Paper wraps the control in a circle from the entry point, with a gold ribbon
// and a bow that springs in. Click wiggles the bow and throws confetti; hold tears the paper open over a
// golden glow and finishes with a big confetti burst.
FxEffect {
  id: fx
  readonly property var s: surface
  property real lvl: 0
  property real rr: 0
  property real bow: 0
  property real bowV: 0
  property real wig: -9
  property real clock: 0
  property bool fired: false

  readonly property real open: s ? eio(Math.max(0, Math.min(1, (s.hold - 0.2) / 0.8))) : 0
  function eio(t) { return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2 }

  labelColor: "#fff8ec"
  labelMix: lvl * (1 - open)
  halo: lvl * 0.9
  haloColor: "#3a0710"
  bracketColor: "#f2c14e"
  busy: lvl > 0.01 || sparks.alive || Math.abs(bow) > 0.01 || clock - wig < 0.6

  function frame(dt) {
    var p = s.reveal, hold = s.hold, on = p > 0.05 || hold > 0
    clock += dt
    lvl += ((on ? 1 : 0) - lvl) * (1 - Math.exp(-8 * dt))
    if (lvl < 0.002 && !on) lvl = 0
    bowV += ((p > 0.6 || hold > 0 ? 1 : 0) - bow) * 220 * dt - bowV * 10 * dt; bow += bowV * dt
    if (!on && Math.abs(bow) < 0.01 && Math.abs(bowV) < 0.05) { bow = 0; bowV = 0 }
    var cs = newClicks()
    for (var i = 0; i < cs.length; i++) {
      wig = clock
      sparks.burst(cs[i].x, cs[i].y, 16, "conf", ["#ffe28a", "#ff4a4a", "#4fd06f", "#ffffff"], 90, 60, 0.8)
    }
    if (hold > 0.995 && !fired) {
      fired = true
      sparks.burst(width / 2, height / 2, 70, "conf", ["#ffe28a", "#ff4a4a", "#4fd06f", "#4aa3ff"], 170, 80, 1.2)
      sparks.burst(width / 2, height / 2, 18, "star", ["#ffe28a", "#ffffff"], 120, 30)
    }
    if (hold < 0.5) fired = false
    var target = hold > 0 ? 1e4 : s.m * p * 1.25
    rr += (target - rr) * (1 - Math.exp(-11 * dt))
  }
  function reset() { lvl = 0; rr = 0; bow = 0; bowV = 0; fired = false }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.lvl > 0.004
    property size size: Qt.size(width, height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real rr: Math.min(fx.rr, 1e4)
    property real lvl: fx.lvl
    property real open: fx.open
    property real bowS: fx.bow
    property real bowRot: (fx.clock - fx.wig < 0.6 ? Math.sin((fx.clock - fx.wig) * 30) * 0.25 * (1 - (fx.clock - fx.wig) / 0.6) : 0) - fx.open * 1.5
    property real clock: fx.clock
    property real intensity: Math.min(1, fx.intensity)
    fragmentShader: Qt.resolvedUrl("../shaders/gift.frag.qsb")
  }

  Sparks { id: sparks; gravity: 160; running: fx.s ? fx.s.active : false }
}
