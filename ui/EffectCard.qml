import QtQuick
import qs.Commons
import "../fx"

// A card in the effect grid, laid out like EdgeFx's mode cards: a live HUD FX surface with the effect's
// name in a chip. The effect plays all the time as a preview (30 fps; the hovered card at the panel's
// rate). Hover adds the pointer's part of the effect, press sends a click, hold fills; clicking (or
// holding) picks it. A card that isn't `live` (scrolled away, panel closed) runs at 0 fps.
Item {
  id: card
  property var hud: null                    // { palette, intensity, reduceMotion, fps, running }
  property string effect: "snow"
  property string name: ""
  property bool selected: false
  property bool live: true                  // false while the card's tab is hidden
  property color fg: "white"
  property color popBg: "black"
  property color accent: "white"
  property bool rounded: true
  signal picked()

  readonly property alias surface: fxs
  readonly property bool hovered: fxs.inside
  readonly property real radius: rounded ? Style.space(10) : 0

  height: Style.space(60)
  scale: hovered && !selected ? 1.02 : 1.0
  Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

  Rectangle {
    anchors.fill: parent
    radius: card.radius
    color: card.hovered ? Qt.alpha(card.fg, 0.1) : Qt.alpha(card.fg, 0.05)
    Behavior on color { ColorAnimation { duration: 120 } }
  }

  FxSurface {
    id: fxs
    anchors.fill: parent
    effect: card.effect
    kind: "button"
    holdToAct: true
    ambient: true
    radius: card.radius
    label: card.name
    palette: card.hud ? card.hud.palette : null
    intensity: card.hud ? card.hud.intensity : 1
    reduceMotion: card.hud ? card.hud.reduceMotion : false
    fps: fxs.inside || fxs.holding ? (card.hud ? card.hud.fps : 60) : 30
    running: (card.hud ? card.hud.running : false) && card.live
    bracketOut: -4
    onActivated: card.picked()
    // a click shorter than the hold picks it too (leaving mid-hold does not: inside is false by then)
    onHoldCancelled: if (fxs.inside) card.picked()
  }

  Rectangle {   // border: selected, keyboard focus, hover
    anchors.fill: parent
    radius: card.radius
    color: "transparent"
    border.width: card.selected || card.activeFocus ? 2 : (card.hovered ? 1 : 0)
    border.color: card.activeFocus ? card.accent : card.selected ? card.fg : Qt.alpha(card.fg, 0.5)
  }

  Rectangle {   // name chip
    anchors { left: parent.left; bottom: parent.bottom; margins: Style.space(9) }
    height: lbl.implicitHeight + Style.space(4)
    width: lbl.implicitWidth + Style.space(10)
    radius: card.rounded ? height / 2 : 0
    color: Qt.alpha(card.popBg, 0.78)
    Text {
      id: lbl
      anchors.centerIn: parent
      text: fxs.text(card.name, 0)
      color: card.fg
      font.family: Style.font.family
      font.pixelSize: Style.font.bodySmall
    }
  }

  Rectangle {   // selected badge
    visible: card.selected
    anchors { right: parent.right; top: parent.top; margins: Style.space(9) }
    width: Style.space(14); height: width; radius: width / 2
    color: card.fg
    Text { anchors.centerIn: parent; text: "✓"; color: card.popBg; font.pixelSize: Style.font.caption; font.bold: true }
  }

  // Keyboard: Tab reaches each card; focus shows the effect as a hover would, Return / Space press
  // (held, it fills like a held click).
  activeFocusOnTab: true
  onActiveFocusChanged: {
    if (activeFocus) { fxs.pointerEnter(width * 0.25, height / 2); fxs.pointerMove(width * 0.35, height / 2) }
    else { if (fxs.down) fxs.pointerRelease(); fxs.pointerLeave() }
  }
  Keys.onPressed: function(event) {
    if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter && event.key !== Qt.Key_Space) return
    event.accepted = true
    if (!event.isAutoRepeat) fxs.pointerPress()
  }
  Keys.onReleased: function(event) {
    if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter && event.key !== Qt.Key_Space) return
    event.accepted = true
    if (!event.isAutoRepeat && fxs.down) fxs.pointerRelease()
  }
}
