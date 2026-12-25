import QtQuick
import ".."

// Electric (fx2.js:197). Arcs crawl along the inside of the border (more and faster while holding), the
// cursor throws sparks to the nearest stretch of border, a click strikes three bolts and flashes, a
// finished hold fires bolts across the control.
FxEffect {
  id: fx
  readonly property var s: surface
  property real clock: 0
  property real flashT: -9
  property real nextZap: 0
  property var arcs: []
  property var zaps: []          // { a: [x1,y1,x2,y2], t0, life, k, seed, blue }
  property bool fired: false
  readonly property real per: 2 * (width - 3) + 2 * (height - 3)
  readonly property real lv: s ? Math.max(s.reveal, s.hold) : 0

  labelColor: "#e8f8ff"
  labelMix: lv * 0.5
  halo: lv * 0.9
  haloColor: "#06101e"
  bracketColor: palette ? palette.cyn : "#7dcfff"
  busy: zaps.length > 0 || clock - flashT < 0.3 || sparks.alive

  function at(sv) {
    var w = width - 3, h = height - 3
    sv = ((sv % per) + per) % per
    if (sv < w) return [1.5 + sv, 1.5]; sv -= w
    if (sv < h) return [1.5 + w, 1.5 + sv]; sv -= h
    if (sv < w) return [1.5 + w - sv, 1.5 + h]; sv -= w
    return [1.5, 1.5 + h - sv]
  }
  function paramOf(px, py) {
    var w = width - 3, h = height - 3, x = 1.5, y = 1.5
    var c = [[Math.abs(py - y), Math.max(0, Math.min(w, px - x))], [Math.abs(px - (x + w)), w + Math.max(0, Math.min(h, py - y))],
             [Math.abs(py - (y + h)), w + h + Math.max(0, Math.min(w, x + w - px))], [Math.abs(px - x), 2 * w + h + Math.max(0, Math.min(h, y + h - py))]]
    c.sort(function(a, b) { return a[0] - b[0] })
    return c[0][1]
  }
  function zap(x1, y1, x2, y2, k, life, blue) { var z = zaps.slice(); z.push({ a: [x1, y1, x2, y2], t0: clock, life: life, k: k, seed: Math.random() * 100, blue: blue ? 1 : 0 }); zaps = z.slice(-6) }

  function frame(dt) {
    var p = s.reveal, hold = s.hold
    clock += dt
    var want = p > 0.3 || hold > 0 ? Math.min(10, Math.round(2 + 2 * p + hold * 5)) : 0, ar = arcs.slice()
    while (ar.length < want) ar.push({ s: paramOf(s.entryX, s.entryY) + (Math.random() - 0.5) * 50, v: (Math.random() < 0.5 ? -1 : 1) * (100 + Math.random() * 170), len: 40 + Math.random() * 60 })
    if (ar.length > want) ar.length = want
    for (var i = 0; i < ar.length; i++) { ar[i].s += ar[i].v * dt * (1 + hold * 1.6); if (Math.random() < 0.035) ar[i].s += (Math.random() - 0.5) * 140 }
    arcs = ar
    var cs = newClicks()
    for (var c = 0; c < cs.length; c++) {
      flashT = clock
      for (var b = 0; b < 3; b++) { var t = at(Math.random() * per); zap(cs[c].x, cs[c].y, t[0], t[1], 1.7, 0.26, false) }
    }
    if (hold > 0.995 && !fired) {
      fired = true; flashT = clock
      for (var k = 0; k < 4; k++) { var a1 = at(Math.random() * per), a2 = at(Math.random() * per); zap(a1[0], a1[1], a2[0], a2[1], 1.6, 0.3, false) }
    }
    if (hold < 0.5) fired = false
    if (hold > 0 && Math.random() < hold * 0.5) { var h1 = at(Math.random() * per), h2 = at(Math.random() * per); zap(h1[0], h1[1], h2[0], h2[1], 0.8, 0.12, true) }
    if (s.inside && p > 0.5 && clock > nextZap) {
      nextZap = clock + 0.07 + Math.random() * 0.22
      var tg = at(paramOf(s.cursorX, s.cursorY) + (Math.random() - 0.5) * 90)
      zap(s.cursorX, s.cursorY, tg[0], tg[1], 1.1, 0.16, false)
    }
    if (p > 0.5 && Math.random() < (0.5 + hold) * 0.3) sparks.burst(Math.random() * width, Math.random() < 0.5 ? 0 : height, 2, "dot", ["#e8f8ff"], 60, 0, 0.25)
    zaps = zaps.filter(function(z) { return clock - z.t0 < z.life })
  }
  function arcPair(i) {
    var a = arcs[i * 2], b = arcs[i * 2 + 1]
    return Qt.vector4d(a ? a.s : 0, a ? a.len : 0, b ? b.s : 0, b ? b.len : 0)
  }
  function za(i) { var z = zaps[i]; return z ? Qt.vector4d(z.a[0], z.a[1], z.a[2], z.a[3]) : Qt.vector4d(0, 0, 0, 0) }
  function zb(i) { var z = zaps[i]; return z ? Qt.vector4d(1 - (clock - z.t0) / z.life, z.k, z.seed, z.blue) : Qt.vector4d(0, 0, 0, 0) }
  function reset() { arcs = []; zaps = []; fired = false }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.lv > 0.003 || fx.busy
    property size size: Qt.size(width, height)
    property real lvl: fx.lv
    property real bg: fx.s ? Math.max(fx.s.reveal * 0.1, fx.s.hold * 0.26) * (0.75 + 0.25 * Math.random()) : 0
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real flash: Math.max(0, 1 - (fx.clock - fx.flashT) / 0.28)
    property vector4d cCyn: fx.pv("cyn", "#7dcfff")
    property vector4d cBlu: fx.pv("blu", "#7aa2f7")
    property vector4d ar0: fx.arcPair(0)
    property vector4d ar1: fx.arcPair(1)
    property vector4d ar2: fx.arcPair(2)
    property vector4d ar3: fx.arcPair(3)
    property vector4d ar4: fx.arcPair(4)
    property vector4d za0: fx.za(0)
    property vector4d za1: fx.za(1)
    property vector4d za2: fx.za(2)
    property vector4d za3: fx.za(3)
    property vector4d za4: fx.za(4)
    property vector4d za5: fx.za(5)
    property vector4d zb0: fx.zb(0)
    property vector4d zb1: fx.zb(1)
    property vector4d zb2: fx.zb(2)
    property vector4d zb3: fx.zb(3)
    property vector4d zb4: fx.zb(4)
    property vector4d zb5: fx.zb(5)
    fragmentShader: Qt.resolvedUrl("../shaders/electric.frag.qsb")
  }

  Sparks { id: sparks; gravity: 0; running: fx.s ? fx.s.active : false }
}
