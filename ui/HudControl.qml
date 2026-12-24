import QtQuick
import qs.Commons
import "../fx"

// Shared frame for HUD controls: background, an FxSurface carrying the label content, and a 1 px border
// above the effect. `hud` supplies palette and settings (see Panel.qml).
Item {
  id: ctl
  property var hud: null
  property string effect: "snow"
  property string kind: "button"
  property bool holdToAct: false
  property string seedLabel: ""
  property bool danger: false
  property bool ambient: false
  property bool live: true                 // false while the control's page is hidden
  property bool enabled: true
  default property alias content: fxs.content
  readonly property alias surface: fxs

  signal activated(string how)

  readonly property var pal: hud ? hud.palette : null
  readonly property color fg: pal ? pal.fg : "#c0caf5"
  readonly property color line: Qt.alpha(fg, 0.22)
  readonly property real radius: Style.cornerRadius > 0 ? Math.min(Style.cornerRadius, height / 2) : 0

  Rectangle {
    anchors.fill: parent
    radius: ctl.radius
    color: Qt.alpha(ctl.fg, 0.03)
  }

  FxSurface {
    id: fxs
    anchors.fill: parent
    effect: ctl.effect
    kind: ctl.kind
    holdToAct: ctl.holdToAct
    radius: ctl.radius
    label: ctl.seedLabel
    palette: ctl.pal
    intensity: ctl.hud ? ctl.hud.intensity : 1
    reduceMotion: ctl.hud ? ctl.hud.reduceMotion : false
    fps: ctl.ambient ? Math.min(30, ctl.hud ? ctl.hud.fps : 30) : (ctl.hud ? ctl.hud.fps : 60)
    running: (ctl.hud ? ctl.hud.running : false) && ctl.live
    ambient: ctl.ambient
    interactive: ctl.enabled
    onActivated: function(how) { ctl.activated(how) }
  }

  // Keyboard: Tab reaches every control; focus reveals the effect as a hover would, Return / Space
  // presses (a hold control fills while the key is held).
  activeFocusOnTab: enabled
  opacity: enabled ? 1 : 0.45
  onActiveFocusChanged: {
    if (activeFocus) { fxs.pointerEnter(width * 0.25, height / 2); fxs.pointerMove(width * 0.35, height / 2) }
    else { if (fxs.down) fxs.pointerRelease(); fxs.pointerLeave() }
  }
  Keys.onPressed: function(event) {
    if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter && event.key !== Qt.Key_Space) return
    event.accepted = true
    if (!event.isAutoRepeat && ctl.enabled) fxs.pointerPress()
  }
  Keys.onReleased: function(event) {
    if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter && event.key !== Qt.Key_Space) return
    event.accepted = true
    if (!event.isAutoRepeat && fxs.down) fxs.pointerRelease()
  }

  Rectangle {
    anchors.fill: parent
    radius: ctl.radius
    color: "transparent"
    border.width: ctl.activeFocus ? 2 : 1
    border.color: ctl.activeFocus ? (ctl.pal ? ctl.pal.acc : ctl.fg) : fxs.hold > 0.02 ? (ctl.pal ? ctl.pal.red : "red")
      : Qt.tint(ctl.line, Qt.alpha(ctl.pal ? ctl.pal.acc : ctl.fg, 0.6 * fxs.reveal))
  }
}
