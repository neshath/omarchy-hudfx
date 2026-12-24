import QtQuick
import qs.Commons

// A text button. With holdToAct it fills while pressed and fires on completion.
HudControl {
  id: b
  property string text: "BUTTON"
  kind: "button"
  seedLabel: text
  implicitWidth: sizer.advanceWidth + Style.space(36)
  implicitHeight: Style.space(36)

  // Size from the real label, so the scramble never changes the button's width.
  TextMetrics { id: sizer; text: b.text; font: lbl.font }

  Text {
    id: lbl
    anchors.centerIn: parent
    text: b.surface.text(b.text, 0)
    color: b.surface.ink(b.danger ? (b.pal ? b.pal.red : "red") : b.fg)
    font.family: Style.font.family
    font.pixelSize: Style.font.caption + 1
    font.letterSpacing: 2.5
    font.bold: true
  }
}
