import QtQuick
import ".."

// Matrix Rain (fx2.js:70). Digital rain inside the control: columns switch on as the reveal reaches
// them, a click flashes and sends a burst of drops from the click, hold speeds the rain up.
FxEffect {
  id: fx
  readonly property var s: surface
  property real clock: 0
  property real mclock: 0
  property real flashT: -9
  property real clickY: -1
  property real clickC: -1
  property bool fired: false
  readonly property real lv: s ? Math.max(s.reveal, s.hold) : 0

  labelColor: palette ? palette.fg : "#ffffff"
  labelMix: 0
  halo: lv * 0.9
  haloColor: palette ? palette.bg : "#000000"
  bracketColor: palette ? palette.grn : "#9ece6a"
  busy: clock - flashT < 0.5 || (clickC >= 0 && (mclock - clickC) * 110 < height + 100)

  function frame(dt) {
    clock += dt
    mclock += dt * (1 + s.hold * 2.4)
    var cs = newClicks()
    if (cs.length) { flashT = clock; clickY = cs[cs.length - 1].y; clickC = mclock }
    if (s.hold > 0.995 && !fired) { fired = true; flashT = clock }
    if (s.hold < 0.5) fired = false
  }
  function reset() { flashT = -9; clickC = -1; fired = false }

  GlyphAtlas { id: atlas; glyphs: "0123456789ABCDEFGHJKLMNPQRSTUVWXYZ<>=+*:;|$#%&@?/"; cellW: 8; cellH: 10; fontPx: 9; weight: 600 }
  ShaderEffectSource { id: atlasSrc; width: 0; height: 0; sourceItem: atlas; hideSource: true; smooth: false }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.lv > 0.003 || fx.busy
    property size size: Qt.size(width, height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real m: fx.s ? Math.max(1, fx.s.m) : 1
    property real p: fx.s ? fx.s.reveal : 0
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real mclock: fx.mclock
    property real inside: fx.s && fx.s.inside ? 1 : 0
    property point cursor: Qt.point(fx.s ? fx.s.cursorX : 0, fx.s ? fx.s.cursorY : 0)
    property real flashAge: fx.clock - fx.flashT
    property vector4d clickA: Qt.vector4d(fx.clickY, fx.clickC, 0, 0)
    property vector4d cGrn: fx.pv("grn", "#9ece6a")
    property vector4d cBg: fx.pv("bg3", "#16161e")
    property vector4d cFg: fx.pv("fg", "#c0caf5")
    property variant atlas: atlasSrc
    fragmentShader: Qt.resolvedUrl("../shaders/matrix.frag.qsb")
  }
}
