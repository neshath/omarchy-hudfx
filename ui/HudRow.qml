import QtQuick
import qs.Commons

// A wide list row: index, name, meta, chevron.
HudControl {
  id: r
  property string index: "01"
  property string name: "ROW"
  property string meta: ""
  kind: "row"
  seedLabel: name
  implicitHeight: Style.space(40)

  readonly property color mut: Qt.alpha(r.fg, 0.55)
  readonly property real fs: Style.font.caption + 1

  Text {
    id: idx
    anchors.verticalCenter: parent.verticalCenter
    x: Style.space(14)
    text: r.index
    color: r.surface.ink(r.mut)
    font.family: Style.font.family; font.pixelSize: r.fs; font.letterSpacing: 1.5
  }
  Text {
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: idx.right; anchors.leftMargin: Style.space(16)
    anchors.right: metaText.left; anchors.rightMargin: Style.space(10)
    elide: Text.ElideRight
    text: r.surface.text(r.name, 0)
    color: r.surface.ink(r.fg)
    font.family: Style.font.family; font.pixelSize: r.fs; font.letterSpacing: 2.5; font.bold: true
  }
  Text {
    id: metaText
    anchors.verticalCenter: parent.verticalCenter
    anchors.right: chev.left; anchors.rightMargin: Style.space(14)
    text: r.surface.text(r.meta, 1)
    color: r.surface.ink(r.mut)
    font.family: Style.font.family; font.pixelSize: r.fs; font.letterSpacing: 2
  }
  Text {
    id: chev
    anchors.verticalCenter: parent.verticalCenter
    anchors.right: parent.right; anchors.rightMargin: Style.space(14)
    text: "›"
    color: r.surface.ink(r.mut)
    font.family: Style.font.family; font.pixelSize: r.fs + 4
  }
}
