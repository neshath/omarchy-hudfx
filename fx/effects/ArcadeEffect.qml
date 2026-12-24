import QtQuick
import ".."
import "../Interaction.js" as Ix

// Arcade (fx2.js:243). An 80s brick-breaker lives inside the control: hovering builds the wall from the
// entry point, the cursor is the paddle, the ball breaks bricks (+10), a click explodes nearby bricks
// (+100), a finished hold levels up; a cleared wall rebuilds.
FxEffect {
  id: fx
  readonly property var s: surface
  property real clock: 0
  property real flashT: -9
  property var bricks: []        // alive flags
  property int cols: 1
  property int rows: 1
  property real ox: 0
  property real oy: 3
  property var ball: ({ x: 0, y: 0, vx: 100, vy: -92 })
  property real pad: 0
  property var trail: []
  property bool fired: false
  property bool playing: false
  property var pops: []          // { x, y, txt, c, big, t0 }
  property real builtW: -1
  readonly property var cyc7: [pc("red"), pc("ora"), pc("yel"), pc("grn"), pc("cyn"), pc("blu"), pc("mag")]
  function pc(k) { return palette ? palette[k] : "#ffffff" }

  labelColor: palette ? palette.fg : "#ffffff"
  labelMix: 0
  halo: s ? Math.max(s.reveal, s.hold) : 0
  haloColor: "#000000"
  bracketColor: palette ? palette.yel : "#e0af68"
  busy: sparks.alive || pops.length > 0 || clock - flashT < 0.3

  function build() {
    rows = Math.max(1, Math.min(2, Math.floor(height * 0.36 / 6)))
    cols = Math.min(40, Math.max(1, Math.floor((width - 6) / 12)))
    ox = Math.round((width - cols * 12 + 2) / 2); oy = 3
    var b = []; for (var k = 0; k < rows * cols; k++) b.push(true)
    bricks = b; builtW = width
    ball = { x: s.entryX, y: height - 9, vx: (Math.random() < 0.5 ? -1 : 1) * 100, vy: -92 }
    pad = s.entryX
  }
  function cover(k) { var i = k % cols, j = Math.floor(k / cols); return Ix.coverOf(s.reveal, s.entryX, s.entryY, s.m, ox + i * 12 + 6, oy + j * 6 + 3, 0.5, 0.4, 0) }
  function pop(x, y, txt, c, big) { var p = pops.slice(); p.push({ x: x, y: y, txt: txt, c: c, big: big, t0: clock }); pops = p.slice(-3) }

  function frame(dt) {
    if (builtW !== width || !bricks.length) build()
    var p = s.reveal, hold = s.hold, b = bricks.slice(), changed = false
    clock += dt
    var cs = newClicks()
    for (var c = 0; c < cs.length; c++) {
      sparks.burst(cs[c].x, cs[c].y, 26, "conf", [pc("yel"), "#ffffff", pc("ora"), pc("red")], 120, 40, 0.8)
      pop(cs[c].x, cs[c].y - 6, "+100", pc("yel"), true); flashT = clock
      for (var k = 0; k < b.length; k++) {
        var bx = ox + (k % cols) * 12 + 5, by = oy + Math.floor(k / cols) * 6 + 2
        if (b[k] && Math.hypot(bx - cs[c].x, by - cs[c].y) < 24) { b[k] = false; changed = true }
      }
    }
    if (hold > 0.995 && !fired) {
      fired = true; flashT = clock; pop(width / 2, height / 2 + 4, "LEVEL UP!", pc("yel"), true)
      for (var f = 0; f < 3; f++) sparks.burst(width * (0.15 + 0.7 * Math.random()), height * (0.3 + 0.4 * Math.random()), 14, "conf", cyc7, 140, 40, 0.8)
    }
    if (hold < 0.5) fired = false
    var B = ball, inR = s.inside
    pad += ((inR ? s.cursorX : B.x) - pad) * (1 - Math.exp(-14 * dt))
    var pw = 22, padX = Ix.clamp(pad - pw / 2, 2, width - pw - 2), padY = height - 5
    playing = p > 0.6 || hold > 0
    if (playing) {
      var spd = 1 + hold * 1.4
      for (var st = 0; st < 3; st++) {
        B.x += B.vx * dt / 3 * spd; B.y += B.vy * dt / 3 * spd
        if (B.x < 2) { B.x = 2; B.vx = Math.abs(B.vx) }
        if (B.x > width - 5) { B.x = width - 5; B.vx = -Math.abs(B.vx) }
        if (B.y < 2) { B.y = 2; B.vy = Math.abs(B.vy) }
        if (B.y > padY - 3 && B.vy > 0) {
          B.y = padY - 3; B.vy = -Math.abs(B.vy)
          B.vx = Ix.clamp(B.vx + ((B.x + 1.5) - (padX + pw / 2)) * 3, -150, 150)
          if (Math.abs(B.vx) < 40) B.vx = (B.vx < 0 ? -1 : 1) * 40
        }
        for (var q = 0; q < b.length; q++) {
          var qx = ox + (q % cols) * 12, qy = oy + Math.floor(q / cols) * 6
          if (b[q] && B.x + 3 > qx && B.x < qx + 10 && B.y + 3 > qy && B.y < qy + 4 && cover(q) > 0.5) {
            b[q] = false; changed = true; B.vy = -B.vy
            var col = cyc7[(Math.floor(q / cols) * 2 + Math.floor((q % cols) / 3)) % 7]
            sparks.burst(qx + 5, qy + 2, 7, "conf", [col, "#ffffff"], 90, 40, 0.7)
            pop(qx + 5, qy + 8, "+10", col, false)
            break
          }
        }
      }
      if (!b.some(function(v) { return v })) { pop(width / 2, height / 2, "CLEAR!", pc("grn"), true); for (var r = 0; r < b.length; r++) b[r] = true; changed = true }
      var t = trail.slice(); t.push([B.x, B.y]); if (t.length > 5) t.shift(); trail = t
    }
    ball = B
    if (changed) bricks = b
    padXv = padX
    pops = pops.filter(function(q) { return clock - q.t0 < (q.big ? 1.1 : 0.7) })
  }
  property real padXv: 0
  function maskv() {
    var m = [0, 0, 0, 0]
    for (var k = 0; k < bricks.length && k < 80; k++) if (bricks[k]) m[Math.floor(k / 20)] += Math.pow(2, k % 20)
    return Qt.vector4d(m[0], m[1], m[2], m[3])
  }
  function tr(i) { var a = trail[i] || [ball.x, ball.y], b = trail[i + 1] || [ball.x, ball.y]; return Qt.vector4d(a[0], a[1], b[0], b[1]) }
  function reset() { fired = false; trail = []; pops = []; builtW = -1 }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.s && (fx.s.reveal > 0.003 || fx.s.hold > 0 || fx.busy)
    property size size: Qt.size(width, height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real m: fx.s ? Math.max(1, fx.s.m) : 1
    property real p: fx.s ? fx.s.reveal : 0
    property real hold: fx.s ? fx.s.hold : 0
    property real cyc: fx.s && fx.s.hold > 0 ? Math.floor(fx.clock * 14) : 0
    property vector4d grid: Qt.vector4d(fx.ox, fx.oy, fx.cols, fx.rows)
    property vector4d mask: fx.maskv()
    property vector4d ball: Qt.vector4d(fx.ball.x, fx.ball.y, fx.playing ? 1 : 0, fx.padXv)
    property vector4d tr0: fx.tr(0)
    property vector4d tr1: fx.tr(2)
    property vector4d tr2: fx.tr(4)
    property real flash: Math.max(0, 1 - (fx.clock - fx.flashT) / 0.3)
    property vector4d c0: fx.pv("red", "#f7768e")
    property vector4d c1: fx.pv("ora", "#ff9e64")
    property vector4d c2: fx.pv("yel", "#e0af68")
    property vector4d c3: fx.pv("grn", "#9ece6a")
    property vector4d c4: fx.pv("cyn", "#7dcfff")
    property vector4d c5: fx.pv("blu", "#7aa2f7")
    property vector4d c6: fx.pv("mag", "#bb9af7")
    property vector4d cFg: fx.pv("fg", "#c0caf5")
    property vector4d cAcc: fx.pv("acc", "#7aa2f7")
    property vector4d cBg3: fx.pv("bg3", "#16161e")
    fragmentShader: Qt.resolvedUrl("../shaders/arcade.frag.qsb")
  }

  Sparks { id: sparks; gravity: 260; running: fx.s ? fx.s.active : false }

  // score pops
  Repeater {
    model: 3
    Text {
      required property int index
      readonly property var q: fx.pops[index]
      readonly property real u: q ? (fx.clock - q.t0) / (q.big ? 1.1 : 0.7) : 1
      visible: !!q && !(q.big && Math.floor(fx.clock * 16) % 2 && u > 0.6)
      x: q ? q.x - width / 2 : 0
      y: q ? q.y - u * 16 - height / 2 : 0
      text: q ? q.txt : ""
      color: q ? q.c : "white"
      font.pixelSize: q && q.big ? 12 : 7
      font.bold: true
      font.family: "monospace"
      style: Text.Outline; styleColor: "#000000"
    }
  }
}
