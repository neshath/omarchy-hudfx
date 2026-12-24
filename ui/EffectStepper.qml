import QtQuick
import qs.Commons
import "../fx/Registry.js" as Registry

// ‹ Effect name ›: steps through a pack's effects. Click the arrows, or focus it and use ← →.
Item {
  id: st
  property string value: ""
  property string pack: "christmas"
  // optional fixed choices [{ value, label }] instead of a pack's effects (e.g. the pack picker)
  property var options: []
  property color fg: Commons.Color.popups.text
  property color accent: Commons.Color.accent
  signal picked(string id)

  implicitWidth: Style.space(210)
  implicitHeight: Style.space(26)
  activeFocusOnTab: true
  anchors.verticalCenter: parent ? parent.verticalCenter : undefined

  function step(dir) {
    if (st.options.length) {
      var i = 0
      for (var k = 0; k < st.options.length; k++) if (st.options[k].value === st.value) i = k
      st.picked(st.options[(i + (dir < 0 ? st.options.length - 1 : 1)) % st.options.length].value)
    } else st.picked(Registry.step(st.pack, st.value, dir))
  }
  function labelFor(v) {
    for (var k = 0; k < st.options.length; k++) if (st.options[k].value === v) return st.options[k].label
    return Registry.nameFor(v)
  }
  Keys.onLeftPressed: step(-1)
  Keys.onRightPressed: step(1)

  Rectangle {
    anchors.fill: parent
    radius: Style.cornerRadius > 0 ? Math.min(Style.cornerRadius, height / 2) : 0
    color: Qt.alpha(st.fg, 0.04)
    border.width: st.activeFocus ? 2 : 1
    border.color: st.activeFocus ? st.accent : Qt.alpha(st.fg, 0.16)
  }
  Text {
    id: l
    anchors { left: parent.left; leftMargin: Style.space(8); verticalCenter: parent.verticalCenter }
    text: "‹"; color: st.fg; font.family: Style.font.family; font.pixelSize: Style.font.title
    MouseArea { anchors.fill: parent; anchors.margins: -8; cursorShape: Qt.PointingHandCursor; onClicked: st.step(-1) }
  }
  Text {
    anchors.centerIn: parent
    width: parent.width - Style.space(56)
    horizontalAlignment: Text.AlignHCenter
    elide: Text.ElideRight
    text: st.labelFor(st.value).toUpperCase()
    color: st.fg
    font.family: Style.font.family; font.pixelSize: Style.font.caption + 1; font.letterSpacing: 2; font.bold: true
  }
  Text {
    anchors { right: parent.right; rightMargin: Style.space(8); verticalCenter: parent.verticalCenter }
    text: "›"; color: st.fg; font.family: Style.font.family; font.pixelSize: Style.font.title
    MouseArea { anchors.fill: parent; anchors.margins: -8; cursorShape: Qt.PointingHandCursor; onClicked: st.step(1) }
  }
}
