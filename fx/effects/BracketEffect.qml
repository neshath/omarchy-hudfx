import QtQuick
import ".."

// Bracket (fx.js:447): a solid fill sweeps in from the entry edge and the label inverts exactly where
// the fill covers it; the corner brackets close in. Hold-type controls get a faint wash on hover and a
// red left-to-right fill while held, with the inverted label clipped to it. Click: a brief press flash.
// On an ambient surface with no pointer (panel previews) the fill sweeps in and out on a loop.
FxEffect {
  id: fx
  readonly property var s: surface
  readonly property real p: s ? s.reveal : 0
  readonly property real h: s ? s.hold : 0
  readonly property bool isHold: s ? s.holdToAct : false
  readonly property string edge: s ? s.entryEdge : "l"
  property real flash: 0
  property real clock: 0
  readonly property bool ghost: s ? s.ambient && !s.inside && h <= 0.002 : false
  // 0 → 1 → hold → 0 over 3.2 s
  readonly property real loop: {
    var t = (clock % 3.2) / 3.2
    var k = t < 0.35 ? t / 0.35 : (t < 0.6 ? 1 : (t < 0.9 ? 1 - (t - 0.6) / 0.3 : 0))
    return k < 0.5 ? 4 * k * k * k : 1 - Math.pow(-2 * k + 2, 3) / 2
  }

  readonly property color fg: palette ? palette.fg : "#c0caf5"
  readonly property color bg: palette ? palette.bg : "#1a1b26"
  readonly property color red: palette ? palette.red : "#f7768e"

  bracketColor: h > 0.05 ? red : fg
  busy: flash > 0.001

  // The fill rect for the hover (from the entry edge) or the hold (left to right).
  readonly property rect fillRect: {
    var w = width, hh = height
    if (h > 0.002) return Qt.rect(0, 0, w * h, hh)
    if (ghost) return Qt.rect(0, 0, w * loop, hh)
    if (isHold || p <= 0.002) return Qt.rect(0, 0, 0, 0)
    switch (edge) {
    case "r": return Qt.rect(w * (1 - p), 0, w * p, hh)
    case "t": return Qt.rect(0, 0, w, hh * p)
    case "b": return Qt.rect(0, hh * (1 - p), w, hh * p)
    default:  return Qt.rect(0, 0, w * p, hh)
    }
  }

  function frame(dt) {
    clock += dt
    if (newClicks().length && !isHold) flash = 1
    flash = Math.max(0, flash - dt * 4)
  }
  function reset() { flash = 0 }

  // Hold-type controls: a faint wash while hovered.
  Rectangle {
    anchors.fill: parent
    visible: fx.isHold && fx.p > 0.002
    color: fx.hex(fx.fg, 0.07 * fx.p)
  }

  Rectangle {
    x: fx.fillRect.x; y: fx.fillRect.y; width: fx.fillRect.width; height: fx.fillRect.height
    visible: width > 0 && height > 0
    color: fx.h > 0.002 ? fx.red : fx.fg
  }

  // Above the label (instantiated by the surface's over-layer Loader): the inverted label, i.e. the
  // control's content flat-coloured in the background tone and clipped to the fill; then the click flash.
  overComponent: Component {
    Item {
      Item {
        x: fx.fillRect.x; y: fx.fillRect.y; width: fx.fillRect.width; height: fx.fillRect.height
        visible: width > 0 && height > 0
        clip: true
        ShaderEffect {
          x: -parent.x; y: -parent.y
          width: fx.width; height: fx.height
          property variant source: invSource
          property color tint: fx.bg
          fragmentShader: Qt.resolvedUrl("../shaders/tint.frag.qsb")
        }
      }
      Rectangle {
        anchors.fill: parent
        visible: fx.flash > 0.001
        color: fx.fg
        opacity: 0.28 * fx.flash
      }
    }
  }

  // The label as a texture, owned by the effect (never by another layer).
  ShaderEffectSource {
    id: invSource
    width: 0; height: 0
    sourceItem: fx.s ? fx.s.contentItem : null
    hideSource: false
    live: fx.fillRect.width > 0
  }
}
