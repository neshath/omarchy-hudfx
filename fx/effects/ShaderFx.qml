import QtQuick
import ".."
import "../Registry.js" as Registry

// Generic shader effect (the effects added in 1.1). Each one is a single fragment shader,
// shaders/sfx_<id>.frag, fed the same uniforms: reveal, hold, clock, entry, cursor, velocity, the three
// newest clicks and ten theme colours. How the label reads over it comes from the Registry entry:
//   label: "light" (pale ink + dark halo), "dark" (background-coloured ink over a fill),
//          "darkhold" (own colour, background-coloured while held), "keep" (own colour)
//   holdInk: "dark" switches a light label to the background colour while held
//   lm: label mix strength, halo: halo strength, bracket: palette key for the corner ticks.
FxEffect {
  id: fx
  readonly property var s: surface
  readonly property var def: Registry.byId(s ? s.effect : "") || ({})
  readonly property string mode: def.label || "light"
  property real clock: 0
  property real lastClick: -99
  readonly property real done: s && s.holdDone > -9 ? s.time - s.holdDone : 99
  readonly property real lv: s ? Math.max(s.reveal, s.hold) : 0

  // holdInk "dark": a light label turns background-coloured over a pale hold fill
  readonly property bool darkNow: mode !== "light" || (def.holdInk === "dark" && s && s.hold > 0.04)
  labelColor: darkNow ? (palette ? palette.bg : "#000000") : (def.ink || "#fff8ec")
  labelMix: {
    if (!s) return 0
    var k = def.lm === undefined ? 0.65 : def.lm
    if (mode === "light" || mode === "dark") return Math.min(1, lv * k)
    if (mode === "darkhold") return Math.min(1, s.hold * 1.4)
    return 0
  }
  halo: (darkNow && mode === "light" ? 0 : 1) * lv * (def.halo === undefined ? (mode === "light" ? 0.75 : 0) : def.halo)
  haloColor: palette ? palette.bg : "#000000"
  bracketColor: palette && palette[def.bracket || "acc"] !== undefined ? palette[def.bracket || "acc"] : "#7aa2f7"
  busy: clock - lastClick < (def.linger || 1.6) || done < 1.6

  function frame(dt) {
    clock += dt
    if (newClicks().length) lastClick = clock
  }
  function reset() { lastClick = -99 }
  function kv(i, tick) {
    var cs = s ? s.clicks : []
    var c = cs[cs.length - 1 - i]
    return c ? Qt.vector4d(c.x, c.y, s.time - c.t, 1) : Qt.vector4d(0, 0, 99, 0)
  }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.s && (fx.lv > 0.003 || fx.busy)
    property real uP: fx.s ? fx.s.reveal : 0
    property real uHold: fx.s ? fx.s.hold : 0
    property real uClock: fx.clock + (fx.s ? fx.s.seed % 97 : 0)
    property size uSize: Qt.size(width, height)
    property point uEntry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property point uCursor: Qt.point(fx.s ? fx.s.cursorX : 0, fx.s ? fx.s.cursorY : 0)
    property point uVel: Qt.point(fx.s ? fx.s.velX : 0, fx.s ? fx.s.velY : 0)
    property real uSince: fx.s ? fx.s.time - fx.s.enterTime : 9
    property real uDone: fx.done
    property real uInside: fx.s && fx.s.inside ? 1 : 0
    property real uSeed: fx.s ? fx.s.seed % 1000 : 0
    property real uM: fx.s ? Math.max(1, fx.s.m) : 1
    property real uInt: fx.intensity
    property real uSpeed: fx.s ? fx.s.speed : 0
    property real uHolding: fx.s && fx.s.holding ? 1 : 0
    property vector4d uK0: fx.kv(0, fx.clock)
    property vector4d uK1: fx.kv(1, fx.clock)
    property vector4d uK2: fx.kv(2, fx.clock)
    property vector4d cAcc: fx.pv("acc", "#7aa2f7")
    property vector4d cFg: fx.pv("fg", "#c0caf5")
    property vector4d cBg: fx.pv("bg", "#1a1b26")
    property vector4d cRed: fx.pv("red", "#f7768e")
    property vector4d cYel: fx.pv("yel", "#e0af68")
    property vector4d cGrn: fx.pv("grn", "#9ece6a")
    property vector4d cCyn: fx.pv("cyn", "#7dcfff")
    property vector4d cMag: fx.pv("mag", "#bb9af7")
    property vector4d cOra: fx.pv("ora", "#ff9e64")
    property vector4d cBlu: fx.pv("blu", "#7aa2f7")
    fragmentShader: Qt.resolvedUrl("../shaders/sfx_" + (fx.def.shader || fx.def.id || "plasma") + ".frag.qsb")
  }
}
