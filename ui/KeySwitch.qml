import QtQuick
import qs.Commons
import qs.Ui

// Omarchy's ToggleSwitch, reachable with Tab and switched with Return / Space.
Item {
  id: ks
  property bool checked: false
  property color accent: Commons.Color.accent
  signal toggled()
  implicitWidth: sw.implicitWidth
  implicitHeight: sw.implicitHeight
  activeFocusOnTab: true
  anchors.verticalCenter: parent ? parent.verticalCenter : undefined
  Keys.onReturnPressed: ks.toggled()
  Keys.onEnterPressed: ks.toggled()
  Keys.onSpacePressed: ks.toggled()
  ToggleSwitch { id: sw; anchors.fill: parent; checked: ks.checked; onToggled: ks.toggled() }
  Rectangle {
    anchors.fill: parent; anchors.margins: 2
    visible: ks.activeFocus
    color: "transparent"; radius: Style.cornerRadius > 0 ? height / 2 : 0
    border.width: 2; border.color: ks.accent
  }
}
