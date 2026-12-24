import QtQuick
import qs.Commons

// A quick-settings tile: icon, title, subtitle and a status square.
HudControl {
  id: t
  property string icon: ""
  property string title: "TILE"
  property string subtitle: ""
  property bool on: true
  kind: "tile"
  seedLabel: title
  implicitHeight: Style.space(76)

  readonly property color acc: t.pal ? t.pal.acc : "#7aa2f7"

  Text {
    id: ic
    anchors.verticalCenter: parent.verticalCenter
    x: Style.space(16)
    text: t.icon
    color: t.surface.ink(t.acc)
    font.family: Style.font.family; font.pixelSize: Style.font.title + 4
  }
  Column {
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: ic.right; anchors.leftMargin: Style.space(14)
    anchors.right: sq.left; anchors.rightMargin: Style.space(8)
    spacing: Style.space(6)
    Text {
      width: parent.width; elide: Text.ElideRight
      text: t.surface.text(t.title, 0)
      color: t.surface.ink(t.fg)
      font.family: Style.font.family; font.pixelSize: Style.font.caption + 2; font.letterSpacing: 2.5; font.bold: true
    }
    Text {
      width: parent.width; elide: Text.ElideRight
      text: t.surface.text(t.subtitle, 1)
      color: t.surface.ink(Qt.alpha(t.fg, 0.6))
      font.family: Style.font.family; font.pixelSize: Style.font.caption; font.letterSpacing: 2
    }
  }
  Rectangle {
    id: sq
    anchors.verticalCenter: parent.verticalCenter
    anchors.right: parent.right; anchors.rightMargin: Style.space(14)
    width: Style.space(8); height: width
    color: t.on ? t.acc : Qt.alpha(t.fg, 0.25)
  }
}
