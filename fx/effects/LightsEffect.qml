import QtQuick
import ".."

// String Lights (fx3.js:61). A garland strings itself along the top edge from the entry point; bulbs
// chase, swing when the cursor brushes them, and a click flashes outward. Hold turns every bulb on and
// finishes with a star burst.
FxEffect {
  id: fx
  readonly property var s: surface
  property real lvl: 0
  property real clock: 0
  property real flashT: -99
  property point flashPos: Qt.point(0, 0)
  property bool fired: false
  property var th: []          // swing angle per bulb
  property var om: []          // angular velocity per bulb
  property var thv: [Qt.vector4d(0,0,0,0), Qt.vector4d(0,0,0,0), Qt.vector4d(0,0,0,0), Qt.vector4d(0,0,0,0),
                     Qt.vector4d(0,0,0,0), Qt.vector4d(0,0,0,0), Qt.vector4d(0,0,0,0), Qt.vector4d(0,0,0,0)]
  readonly property real seg: width / Math.max(1, Math.round(width / 60))
  readonly property real sag: Math.min(7, height * 0.16)
  readonly property int count: Math.min(32, Math.max(0, Math.floor((width - 20) / 15) + 1))

  labelColor: "#fff8ec"
  labelMix: lvl * 0.6
  halo: lvl * 0.8
  haloColor: "#04060d"
  bracketColor: "#ffe28a"
  busy: lvl > 0.01 || sparks.alive || clock - flashT < 1 || swinging
  property bool swinging: false

  function frame(dt) {
    var p = s.reveal, hold = s.hold, on = p > 0.05 || hold > 0
    clock += dt
    lvl += ((on ? 1 : 0) - lvl) * (1 - Math.exp(-7 * dt))
    if (lvl < 0.002 && !on) lvl = 0
    var cs = newClicks()
    if (cs.length) { flashT = clock; flashPos = Qt.point(cs[cs.length - 1].x, cs[cs.length - 1].y) }
    if (hold > 0.995 && !fired) {
      fired = true; flashT = clock; flashPos = Qt.point(width / 2, 0)
      sparks.burst(width / 2, height / 2, 30, "star", ["#ffe28a", "#ffffff", "#ff4a4a", "#4fd06f"], 120, 20)
    }
    if (hold < 0.5) fired = false
    // pendulum swing, brushed by the cursor's horizontal speed
    var n = count, t2 = th.slice(), o2 = om.slice(), moving = false
    while (t2.length < n) { t2.push(0); o2.push(0) }
    for (var k = 0; k < n; k++) {
      var X = 8 + 15 * k, tt = (X % seg) / seg, by = 2 + sag * 4 * tt * (1 - tt)
      if (s.inside) {
        var dx = X - s.cursorX, dy = by + 7 - s.cursorY
        if (dx * dx + dy * dy < 320) o2[k] += Math.max(-500, Math.min(500, s.velX)) * 0.01
      }
      o2[k] += (-t2[k] * 110 - o2[k] * 3.5) * dt
      t2[k] = Math.max(-1.1, Math.min(1.1, t2[k] + o2[k] * dt))
      if (Math.abs(t2[k]) > 0.002 || Math.abs(o2[k]) > 0.01) moving = true
      else { t2[k] = 0; o2[k] = 0 }
    }
    th = t2; om = o2; swinging = moving
    var v = []
    for (var j = 0; j < 8; j++) v.push(Qt.vector4d(t2[j * 4] || 0, t2[j * 4 + 1] || 0, t2[j * 4 + 2] || 0, t2[j * 4 + 3] || 0))
    thv = v
  }
  function reset() { lvl = 0; fired = false; th = []; om = []; swinging = false; flashT = -99 }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.lvl > 0.004
    property size size: Qt.size(width, height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real m: fx.s ? Math.max(1, fx.s.m) : 1
    property real p: fx.s ? fx.s.reveal : 0
    property real lvl: fx.lvl
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real flashAge: fx.clock - fx.flashT
    property point flashPos: fx.flashPos
    property real seg: fx.seg
    property real sag: fx.sag
    property real intensity: Math.min(1.3, fx.intensity)
    property vector4d th0: fx.thv[0]
    property vector4d th1: fx.thv[1]
    property vector4d th2: fx.thv[2]
    property vector4d th3: fx.thv[3]
    property vector4d th4: fx.thv[4]
    property vector4d th5: fx.thv[5]
    property vector4d th6: fx.thv[6]
    property vector4d th7: fx.thv[7]
    fragmentShader: Qt.resolvedUrl("../shaders/lights.frag.qsb")
  }

  Sparks { id: sparks; gravity: 120; running: fx.s ? fx.s.active : false }
}
