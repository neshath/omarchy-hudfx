import QtQuick
import ".."
import "../Interaction.js" as Ix

// Candy Cane (fx3.js:111). Best on wide rows and buttons. There is only ever one peppermint: a click drops
// it at the cursor and it rolls a little way; holding rolls it across the control with the fill, spinning
// as it goes, and a finished hold sends it rolling off the edge with a star burst.
FxEffect {
  id: fx
  readonly property var s: surface
  property real lvl: 0
  property real off: 0
  property real rr: 0
  property real clock: 0
  property bool fired: false
  // the peppermint: centre, radius, roll angle, opacity, speed
  property real mx: 0
  property real my: 0
  property real mr: 0
  property real ma: 0
  property real mAlpha: 0
  property real mv: 0
  property bool rolling: false
  property bool done: false

  labelColor: "#ffffff"
  labelMix: lvl
  halo: lvl * 0.95
  haloColor: "#5a0610"
  bracketColor: palette ? palette.acc : "#7aa2f7"
  busy: lvl > 0.01 || mAlpha > 0.01 || sparks.alive

  function frame(dt) {
    var p = s.reveal, hold = s.hold, on = p > 0.05 || hold > 0
    clock += dt
    lvl += ((on ? 1 : 0) - lvl) * (1 - Math.exp(-8 * dt))
    if (lvl < 0.001 && !on) lvl = 0
    off += dt * (22 + 40 * p + 260 * hold * hold)
    var R = height * 0.42, cs = newClicks()
    // follow the fill while holding, and back down after an early release; after it fires, roll free
    if (done && hold < 0.02) done = false
    if (s.holding || (hold > 0.02 && !done)) {
      // roll across with the fill
      var nx = R + hold * Math.max(0, width - 2 * R)
      if (mAlpha < 0.05 || !rolling) { mx = R; ma = 0 }
      ma += (nx - mx) / R; mx = nx; my = height / 2; mr = R
      mAlpha = Math.min(1, mAlpha + dt * 8); mv = 0; rolling = true
    } else if (cs.length) {
      var c = cs[cs.length - 1]
      mx = Math.max(R * 0.6, Math.min(width - R * 0.6, c.x)); my = height / 2; mr = R * 0.9
      ma = 0; mAlpha = 1; rolling = false
      mv = (c.x < s.entryX ? -1 : 1) * 140
    }
    if (hold > 0.995 && !fired) {
      fired = true; done = true; rolling = false; mv = 320
      sparks.burst(mx, my, 26, "star", ["#ffffff", "#ff4a4a", "#4fd06f"], 120, 20)
    }
    if (hold < 0.5) fired = false
    if (!s.holding && (hold <= 0.02 || done)) {
      if (Math.abs(mv) > 0.5) { var dx = mv * dt; mx += dx; ma += dx / Math.max(1, mr); mv *= Math.exp(-(fired ? 0.4 : 2.2) * dt) }
      mAlpha = Math.max(0, mAlpha - dt * (rolling ? 4 : 0.95))
      if (mAlpha <= 0) { rolling = false; mv = 0 }
    }
    var target = hold > 0 ? 1e4 : s.m * p * 1.25
    rr += (target - rr) * (1 - Math.exp(-12 * dt))
  }
  function reset() { lvl = 0; rr = 0; fired = false; done = false; mAlpha = 0; mv = 0; rolling = false }

  ShaderEffect {
    id: shader
    anchors.fill: parent
    visible: fx.lvl > 0.005 || fx.mAlpha > 0.005
    property size size: Qt.size(width, height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real rr: Math.min(fx.rr, 1e4)
    property real lvl: fx.lvl
    property real off: fx.off
    property real hold: fx.s ? fx.s.hold : 0
    property real sheenX: (fx.clock * (90 + 500 * hold)) % (width + 160) - 80
    property real intensity: Math.min(1, fx.intensity)
    property vector4d mint: Qt.vector4d(fx.mx, fx.my, fx.mr, fx.ma)
    property real mintA: fx.mAlpha
    fragmentShader: Qt.resolvedUrl("../shaders/candy.frag.qsb")
  }

  Sparks { id: sparks; gravity: 120; running: fx.s ? fx.s.active : false }
}
