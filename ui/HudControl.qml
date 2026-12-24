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
    fps: ctl.hud ? ctl.hud.fps : 60
    running: ctl.hud ? ctl.hud.running : false
    onActivated: function(how) { ctl.activated(how) }
  }

  Rectangle {
    anchors.fill: parent
    radius: ctl.radius
    color: "transparent"
    border.width: 1
    border.color: fxs.hold > 0.02 ? (ctl.pal ? ctl.pal.red : "red")
      : Qt.tint(ctl.line, Qt.alpha(ctl.pal ? ctl.pal.acc : ctl.fg, 0.6 * fxs.reveal))
  }
}
