import QtQuick
import ".."
import "../Interaction.js" as Ix

// Frost (fx2.js:111), also used for Frost (Christmas). Ice crystals branch in from the entry point and
// from all four edges; hold thickens them; a click cracks the ice. The crystal tree is built and drawn
// once per hover into a hidden Canvas; the shader reveals it, so animating costs no CPU drawing.
FxEffect {
  id: fx
  readonly property var s: surface
  property real g: 0
  property real clock: 0
  property real crackT: -9
  property var segs: []
  property var crackLines: []
  property bool built: false
  readonly property var pal: palette

  labelColor: "#f4faff"
  labelMix: Math.min(1, g) * 0.6
  halo: Math.min(1, g) * 0.6
  haloColor: "#0b1a2e"
  bracketColor: pal ? pal.cyn : "#7dcfff"
  busy: g > 0 || clock - crackT < 0.9

  function build() {
    var r = Ix.rng((s.seed * 977 + 13 + Math.floor(s.entryX * 7 + s.entryY * 3)) | 0), out = []
    var W = width, Hh = height, ex = s.entryX, ey = s.entryY, m = Math.max(1, s.m), ks = Ix.clamp(height / 44, 0.6, 1)
    function grow(x0, y0, a, len, depth, t0) {
      var px = x0, py = y0, d = 0, st = 2.6
      while (d < len) {
        var nx = px + Math.cos(a) * st, ny = py + Math.sin(a) * st
        if (nx < -2 || ny < -2 || nx > W + 2 || ny > Hh + 2) break
        out.push([px, py, nx, ny, t0 + d * 0.0042, Math.max(0.3, (1 - d / len) * (depth === 2 ? 1.15 : depth === 1 ? 0.8 : 0.5))])
        px = nx; py = ny; d += st; a += (r() - 0.5) * 0.1
        if (depth > 0 && Math.round(d / st) % 2 === 0) {
          var bl = len * (0.14 + r() * 0.12) * (1 - d / len * 0.7)
          if (bl > 2.5) { grow(px, py, a + Math.PI / 3, bl, depth - 1, t0 + d * 0.0042); grow(px, py, a - Math.PI / 3, bl * (0.8 + r() * 0.4), depth - 1, t0 + d * 0.0042) }
        }
      }
    }
    var a0 = r() * Math.PI
    for (var k = 0; k < 6; k++) grow(ex, ey, a0 + k * Math.PI / 3, (30 + r() * 34) * ks, 2, 0)
    var PP = 2 * (W + Hh)
    for (var s0 = r() * 20; s0 < PP; s0 += (24 + r() * 14) / ks) {
      var x0, y0, a
      if (s0 < W) { x0 = s0; y0 = 0; a = Math.PI / 2 }
      else if (s0 < W + Hh) { x0 = W; y0 = s0 - W; a = Math.PI }
      else if (s0 < 2 * W + Hh) { x0 = W - (s0 - W - Hh); y0 = Hh; a = -Math.PI / 2 }
      else { x0 = 0; y0 = Hh - (s0 - 2 * W - Hh); a = 0 }
      grow(x0, y0, a + (r() - 0.5) * 1.3, (14 + r() * Math.min(Hh, 46) * 0.6) * ks, 2, 0.1 + Math.hypot(x0 - ex, y0 - ey) / m * 0.6)
    }
    segs = out; built = true
    crystal.requestPaint()
  }
  function crack(cx, cy) {
    var r = Ix.rng((clock * 1000) | 0), lines = []
    for (var k = 0; k < 7; k++) {
      var a = k / 7 * Math.PI * 2 + r() * 0.5, px = cx, py = cy, pl = [[px, py]], L = 18 + r() * 60
      for (var d = 0; d < L; d += 5) { a += (r() - 0.5) * 0.7; px += Math.cos(a) * 5; py += Math.sin(a) * 5; pl.push([px, py]) }
      lines.push(pl)
    }
    crackLines = lines; crackT = clock
    crackCanvas.requestPaint()
  }

  function frame(dt) {
    var hold = s.hold
    clock += dt
    if (g <= 0 && (s.reveal > 0.5 || hold > 0) && !built) build()
    var tgt = (s.reveal > 0.5 || hold > 0) ? Math.min(1.05, 0.8 + hold * 0.4) : 0
    g = tgt > g ? Math.min(tgt, g + dt * (0.62 + hold * 1.6)) : Math.max(tgt, g - dt * 2.4)
    if (g <= 0 && tgt === 0) built = false
    var cs = newClicks()
    if (cs.length) crack(cs[cs.length - 1].x, cs[cs.length - 1].y)
  }
  function reset() { g = 0; built = false; crackT = -9 }

  Canvas {
    id: crystal
    anchors.fill: parent
    visible: false
    renderStrategy: Canvas.Cooperative
    onPaint: {
      var c = getContext("2d")
      c.reset(); c.clearRect(0, 0, width, height); c.lineCap = "round"
      var list = fx.segs
      for (var i = 0; i < list.length; i++) {
        var q = list[i], cls = q[5]
        c.strokeStyle = Qt.rgba(Math.min(1, q[4] / 1.5), Math.min(1, cls / 1.2), 0, 1)
        c.lineWidth = cls < 0.55 ? 0.6 : cls < 0.9 ? 0.9 : 1.25
        c.beginPath(); c.moveTo(q[0], q[1]); c.lineTo(q[2], q[3]); c.stroke()
      }
    }
  }
  Canvas {
    id: crackCanvas
    anchors.fill: parent
    visible: false
    renderStrategy: Canvas.Cooperative
    onPaint: {
      var c = getContext("2d")
      c.reset(); c.clearRect(0, 0, width, height); c.lineWidth = 0.9; c.lineCap = "round"
      var lines = fx.crackLines
      for (var i = 0; i < lines.length; i++) {
        var pl = lines[i]
        for (var k = 1; k < pl.length; k++) {
          c.strokeStyle = Qt.rgba(k / pl.length, 0, 0, 1)
          c.beginPath(); c.moveTo(pl[k - 1][0], pl[k - 1][1]); c.lineTo(pl[k][0], pl[k][1]); c.stroke()
        }
      }
    }
  }

  ShaderEffectSource { id: crystalSrc; width: 0; height: 0; sourceItem: crystal; hideSource: true; smooth: false }
  ShaderEffectSource { id: crackSrc; width: 0; height: 0; sourceItem: crackCanvas; hideSource: true; smooth: false }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.g > 0 || fx.clock - fx.crackT < 0.9
    property size size: Qt.size(width, height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real m: fx.s ? Math.max(1, fx.s.m) : 1
    property real g: fx.g
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real crackAge: (fx.clock - fx.crackT) / 0.9
    property real intensity: Math.min(1.3, fx.intensity)
    property vector4d cyan: { var c = Qt.color(fx.pal ? fx.pal.cyn : "#7dcfff"); return Qt.vector4d(c.r, c.g, c.b, 1) }
    property variant crystal: crystalSrc
    property variant cracks: crackSrc
    fragmentShader: Qt.resolvedUrl("../shaders/frost.frag.qsb")
  }
}
