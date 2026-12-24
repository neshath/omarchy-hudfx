import QtQuick
import ".."
import "../Interaction.js" as Ix

// Vine Bloom (fx.js:473) and, for the "holly" id, Holly (fx3.js:108). Two vines grow along the inside of
// the border from the entry point, one each way, with leaves and blooms. Classic blooms take the theme's
// colours; holly has spiky glossy leaves and red berry clusters. Click scatters petals (berries); hold
// washes the control (gold and green for holly) and swells the blooms.
FxEffect {
  id: fx
  readonly property var s: surface
  readonly property bool holly: surface ? surface.effect === "holly" : false
  property real grown: 0
  property real hglow: 0
  property real s0: 0
  property real ph: 0
  property real seedV: 0
  property real clock: 0
  readonly property real per: 2 * Math.max(1, width - 8) + 2 * Math.max(1, height - 8)
  readonly property var pal: palette

  labelColor: holly ? "#fff8ec" : (pal ? pal.fg : "#ffffff")
  labelMix: holly ? Math.min(1, grown / 40) * 0.5 : 0
  halo: Math.min(1, grown / 40) * 0.6
  haloColor: holly ? "#04140a" : (pal ? pal.bg : "#000000")
  bracketColor: holly ? "#4fd06f" : (pal ? pal.grn : "#9ece6a")
  busy: grown > 0 || hglow > 0 || sparks.alive

  function paramOf(px, py) {
    var w = width - 8, h = height - 8, x = 4, y = 4
    var c = [[Math.abs(py - y), Ix.clamp(px - x, 0, w)], [Math.abs(px - (x + w)), w + Ix.clamp(py - y, 0, h)],
             [Math.abs(py - (y + h)), w + h + Ix.clamp(x + w - px, 0, w)], [Math.abs(px - x), 2 * w + h + Ix.clamp(y + h - py, 0, h)]]
    c.sort(function(a, b) { return a[0] - b[0] })
    return c[0][1]
  }
  function frame(dt) {
    var hold = s.hold, grow = s.reveal > 0.5 || hold > 0
    clock += dt
    if (grown <= 0 && grow) { s0 = paramOf(s.entryX, s.entryY); seedV = Math.floor(Math.random() * 1000); ph = Math.random() * 6 }
    grown = Ix.clamp(grown + (grow ? (hold > 0 ? 420 : 230) : -480) * dt, 0, per * 0.5 + 2)
    hglow = Ix.clamp(hglow + (hold > 0 ? 1.4 : -2.5) * dt, 0, 1)
    var cs = newClicks()
    for (var i = 0; i < cs.length; i++) {
      if (holly) sparks.burst(cs[i].x, cs[i].y, 18, "dot", ["#ff2b2b", "#ffb3a8", "#8a0b14", "#4fd06f"], 70, 30, 1.0)
      else sparks.burst(cs[i].x, cs[i].y, 18, "conf", [c(0), c(1), c(2), c(3)], 70, 30, 1.0)
    }
  }
  function c(i) {
    if (!pal) return "#bb9af7"
    var set = hglow > 0.3 ? [pal.red, pal.bmag, pal.mag, pal.yel] : [pal.mag, pal.bmag, pal.blu, pal.cyn]
    return set[i]
  }
  function v4(col, a) { var q = Qt.color(col); return Qt.vector4d(q.r, q.g, q.b, a) }
  function reset() { grown = 0; hglow = 0 }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.grown > 1 || fx.hglow > 0
    property size size: Qt.size(width, height)
    property real s0: fx.s0
    property real grown: fx.grown
    property real hglow: fx.hglow
    property real holdP: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real ph: fx.ph
    property real seed: fx.seedV
    property real holly: fx.holly ? 1 : 0
    property real intensity: Math.min(1.3, fx.intensity)
    property vector4d c0: fx.v4(fx.c(0), 1)
    property vector4d c1: fx.v4(fx.c(1), 1)
    property vector4d c2: fx.v4(fx.c(2), 1)
    property vector4d c3: fx.v4(fx.c(3), 1)
    property vector4d wash1: fx.holly ? fx.v4("#f2c14e", 0.13 * 0.55) : fx.v4(fx.pal ? fx.pal.red : "#f7768e", 0.13)
    property vector4d wash2: fx.holly ? fx.v4("#1d8a3c", 0.08 * 0.55) : fx.v4(fx.pal ? fx.pal.mag : "#bb9af7", 0.08)
    fragmentShader: Qt.resolvedUrl("../shaders/vine.frag.qsb")
  }

  Sparks { id: sparks; gravity: 90; running: fx.s ? fx.s.active : false }
}
