import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "system"

// Bar icon with a status dot. Loads Panel.qml through a Loader and forwards the panel contract
// (opened, open, close, popoutSwitchClosing, closeForPopoutSwitch) for shell summon/hide routing.
BarWidget {
  id: root
  moduleName: "io.github.neshath.hudfx"

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
  }

  function togglePanel() { if (panelLoader.item) panelLoader.item.toggle() }

  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false
  function open() { if (panelLoader.item) panelLoader.item.open() }
  function close() { if (panelLoader.item) panelLoader.item.close() }
  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false
  function closeForPopoutSwitch() { if (panelLoader.item) panelLoader.item.closeForPopoutSwitch() }

  SettingsStore { id: store }
  ThemePalette { id: themePal }

  // HUD FX on the shell's own buttons: this bar and the panels it opens (not HUD FX's own panel).
  SystemButtons {
    from: root
    exclude: panelLoader.item
    store: store
    palette: themePal
    active: store.loaded && store.enabled && store.systemButtons
  }

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰙴"
    slotSize: Style.bar.statusSlot
    tooltipText: "HUD FX"
    onPressed: function(b) { if (root.bar) root.togglePanel() }
  }

  // Status dot: accent while effects are on, muted while off.
  Rectangle {
    anchors.right: parent.right
    anchors.top: parent.top
    anchors.rightMargin: Style.space(2)
    anchors.topMargin: Style.space(3)
    width: Style.space(5); height: width; radius: width / 2
    color: store.enabled ? Commons.Color.accent : Qt.alpha(Commons.Color.foreground, 0.35)
    Behavior on color { ColorAnimation { duration: 160 } }
  }
}
