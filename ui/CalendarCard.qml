import QtQuick
import qs.Commons

// Calendar: the month with ISO week numbers, today highlighted, ‹ › to change month. Every day cell is
// an FxSurface control (Holly in the Christmas pack).
Item {
  id: cal
  property var hud: null
  property bool live: true
  property string cellEffect: "holly"
  property string buttonEffect: "candy"
  property color fg: Commons.Color.popups.text

  property date today: new Date()
  property int year: today.getFullYear()
  property int month: today.getMonth()
  readonly property var names: ["JANUARY", "FEBRUARY", "MARCH", "APRIL", "MAY", "JUNE", "JULY", "AUGUST", "SEPTEMBER", "OCTOBER", "NOVEMBER", "DECEMBER"]
  readonly property real cellH: Style.space(28)
  readonly property real wkW: Style.space(30)
  readonly property real gap: Style.space(4)
  readonly property real cellW: (width - wkW - gap * 7) / 7

  // Monday-first grid: 6 weeks starting on the Monday on or before the 1st.
  readonly property date start: {
    var d = new Date(year, month, 1)
    d.setDate(1 - ((d.getDay() + 6) % 7))
    return d
  }
  function dayAt(i) { var d = new Date(start); d.setDate(start.getDate() + i); return d }
  function isoWeek(d) {
    var t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()))
    var dn = (t.getUTCDay() + 6) % 7
    t.setUTCDate(t.getUTCDate() - dn + 3)
    var f = new Date(Date.UTC(t.getUTCFullYear(), 0, 4))
    return 1 + Math.round(((t - f) / 86400000 - 3 + ((f.getUTCDay() + 6) % 7)) / 7)
  }
  function shift(n) { var d = new Date(year, month + n, 1); year = d.getFullYear(); month = d.getMonth() }
  function goToday() { today = new Date(); year = today.getFullYear(); month = today.getMonth() }

  implicitHeight: grid.y + grid.height

  // midnight refresh of "today"
  Timer { interval: 60000; repeat: true; running: cal.live; onTriggered: { var n = new Date(); if (n.getDate() !== cal.today.getDate()) cal.today = n } }

  Item {
    id: head
    width: parent.width; height: Style.space(30)
    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: cal.names[cal.month] + " " + cal.year + "  ·  WEEK " + cal.isoWeek(cal.year === cal.today.getFullYear() && cal.month === cal.today.getMonth() ? cal.today : new Date(cal.year, cal.month, 1))
      color: cal.fg
      font.family: Style.font.family; font.pixelSize: Style.font.caption + 1; font.letterSpacing: 2; font.bold: true
    }
    Row {
      anchors { right: parent.right; verticalCenter: parent.verticalCenter }
      spacing: Style.space(6)
      HudButton { hud: cal.hud; live: cal.live; effect: cal.buttonEffect; text: "‹"; implicitHeight: Style.space(26); onActivated: cal.shift(-1) }
      HudButton { hud: cal.hud; live: cal.live; effect: cal.buttonEffect; text: "TODAY"; implicitHeight: Style.space(26); onActivated: cal.goToday() }
      HudButton { hud: cal.hud; live: cal.live; effect: cal.buttonEffect; text: "›"; implicitHeight: Style.space(26); onActivated: cal.shift(1) }
    }
  }

  Row {
    id: dow
    anchors { top: head.bottom; topMargin: Style.space(8) }
    spacing: cal.gap
    Text { width: cal.wkW; text: "WK"; color: Qt.alpha(cal.fg, 0.4); font.family: Style.font.family; font.pixelSize: Style.font.caption - 1; font.letterSpacing: 1.5 }
    Repeater {
      model: ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]
      Text {
        required property string modelData
        required property int index
        width: cal.cellW; horizontalAlignment: Text.AlignHCenter
        text: modelData
        color: Qt.alpha(cal.fg, index >= 5 ? 0.5 : 0.6)
        font.family: Style.font.family; font.pixelSize: Style.font.caption - 1; font.letterSpacing: 1.5
      }
    }
  }

  Column {
    id: grid
    anchors { top: dow.bottom; topMargin: Style.space(6) }
    spacing: cal.gap
    Repeater {
      model: 6
      Row {
        id: week
        required property int index
        readonly property int w: index
        spacing: cal.gap
        Text {
          width: cal.wkW; height: cal.cellH; verticalAlignment: Text.AlignVCenter
          text: String(cal.isoWeek(cal.dayAt(week.w * 7)))
          color: Qt.alpha(cal.fg, 0.4)
          font.family: Style.font.family; font.pixelSize: Style.font.caption - 1
        }
        Repeater {
          model: 7
          HudControl {
            id: cell
            required property int index
            readonly property date d: cal.dayAt(week.w * 7 + index)
            readonly property bool inMonth: d.getMonth() === cal.month
            readonly property bool isToday: d.toDateString() === cal.today.toDateString()
            objectName: "cal-" + (week.w * 7 + index) + (isToday ? " showcase cal-today" : "")
              + (inMonth && d.getMonth() === 11 && d.getDate() === 25 ? " cal-xmas" : "")
            width: cal.cellW; height: cal.cellH
            hud: cal.hud; live: cal.live
            kind: "tile"; effect: cal.cellEffect
            seedLabel: d.toDateString()
            activeFocusOnTab: inMonth
            Rectangle {
              anchors.fill: parent
              visible: cell.isToday
              radius: cell.radius
              color: Qt.alpha(cell.pal ? cell.pal.acc : cal.fg, 0.22)
              border.width: 1; border.color: cell.pal ? cell.pal.acc : cal.fg
            }
            Text {
              // Christmas Day
              visible: cell.d.getMonth() === 11 && cell.d.getDate() === 25 && cell.inMonth
              anchors { right: parent.right; top: parent.top; rightMargin: Style.space(4); topMargin: Style.space(2) }
              text: "✦"
              color: cell.pal ? cell.pal.yel : cal.fg
              font.pixelSize: Style.font.caption - 2
            }
            Text {
              anchors.centerIn: parent
              text: cell.surface.text(String(cell.d.getDate()), 0)
              color: cell.surface.ink(cell.isToday ? (cell.pal ? cell.pal.acc : cal.fg) : Qt.alpha(cal.fg, cell.inMonth ? 0.9 : 0.3))
              font.family: Style.font.family; font.pixelSize: Style.font.caption + 1; font.bold: cell.isToday
            }
          }
        }
      }
    }
  }
}
