import QtQuick
import qs.Commons

// One Studio setting: a caption on the left, its control on the right.
Item {
  id: r
  property string label: ""
  property color fg: Commons.Color.popups.text
  default property alias control: slot.data
  implicitHeight: Style.space(34)

  Text {
    anchors.verticalCenter: parent.verticalCenter
    text: r.label
    color: Qt.alpha(r.fg, 0.6)
    font.family: Style.font.family; font.pixelSize: Style.font.caption; font.letterSpacing: 2
  }
  Item {
    id: slot
    anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
    width: childrenRect.width
  }
}
