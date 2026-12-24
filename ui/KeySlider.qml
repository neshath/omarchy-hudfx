import QtQuick
import qs.Commons
import qs.Ui

// Omarchy's PanelSlider with keyboard steps (← →) and a value readout.
Item {
  id: ks
  property real value: 1
  property real minimum: 0
  property real maximum: 1
  property real step: 0.05
  property var bar: null
  property color fg: Commons.Color.popups.text
  property color accent: Commons.Color.accent
  property string suffix: ""
  signal committed(real value)

  implicitWidth: Style.space(250)
  implicitHeight: Style.space(26)
  activeFocusOnTab: true
  anchors.verticalCenter: parent ? parent.verticalCenter : undefined

  function nudge(d) {
    var v = Math.max(minimum, Math.min(maximum, Math.round((value + d) / step) * step))
    committed(Math.round(v * 100) / 100)
  }
  Keys.onLeftPressed: nudge(-step)
  Keys.onRightPressed: nudge(step)

  PanelSlider {
    id: sl
    anchors { left: parent.left; right: readout.left; rightMargin: Style.space(10); verticalCenter: parent.verticalCenter }
    bar: ks.bar
    minimum: ks.minimum; maximum: ks.maximum; step: ks.step
    value: ks.value
    onReleased: function(v) { ks.committed(Math.round(v * 100) / 100) }
  }
  Rectangle {
    anchors.fill: sl; anchors.margins: -4
    visible: ks.activeFocus
    color: "transparent"; radius: Style.cornerRadius > 0 ? 4 : 0
    border.width: 2; border.color: ks.accent
  }
  Text {
    id: readout
    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
    width: Style.space(40); horizontalAlignment: Text.AlignRight
    text: (sl.dragging ? sl.liveValue : ks.value).toFixed(2) + ks.suffix
    color: ks.fg
    font.family: Style.font.family; font.pixelSize: Style.font.caption + 1
  }
}
