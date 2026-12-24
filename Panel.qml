import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// The HUD FX panel, loaded by BarWidget. M1: header with an on/off switch and an empty body.
Panel {
  id: root
  moduleName: "io.github.neshath.hudfx"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root

  function open() { root.controller.show() }
  function openFromHotkey() { root.controller.show() }
  function close() { root.controller.hide() }
  function toggle() { root.opened ? root.close() : root.open() }

  SettingsStore { id: store }
  ThemePalette { id: themePal }

  readonly property color fg: Commons.Color.popups.text
  readonly property color mutedFg: Qt.alpha(fg, 0.5)

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: false
    focusTarget: panel.loadedContent
    contentWidth: panel.fittedContentWidth(Style.space(420))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight)

    content: Item {
      id: body
      implicitHeight: placeholder.y + placeholder.height + Style.space(12)

      focus: true
      Keys.onPressed: function(event) {
        switch (event.key) {
        case Qt.Key_Escape: root.close(); break
        case Qt.Key_T:
        case Qt.Key_Space: store.toggle(); break
        default: return
        }
        event.accepted = true
      }

      Item {
        id: header
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: Style.space(30)
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: "HUD FX"
          color: root.fg
          font.family: Style.font.family
          font.pixelSize: Style.font.title
          font.bold: true
        }
        ToggleSwitch {
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          checked: store.enabled
          onToggled: store.toggle()
        }
      }

      Text {
        id: placeholder
        anchors { top: header.bottom; topMargin: Style.space(14); left: parent.left; right: parent.right }
        text: (store.enabled ? "Effects on" : "Effects off") + " · " + store.activePack + " pack · "
          + (store.mode === "mix" ? "mixed" : store.effect)
        color: root.mutedFg
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
      }
    }
  }
}
