import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "fx/Registry.js" as Registry
import "ui"

// The HUD FX panel, loaded by BarWidget. M2: header with on/off, and the Effect Studio debug page:
// a hold button, a wide row and a tile for any effect, a live readout, and a scripted autoplay.
Panel {
  id: root
  moduleName: "io.github.neshath.hudfx"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root

  function open() { root.controller.show() }
  function openFromHotkey() { root.controller.show() }
  function close() { autoplay.stop(); root.controller.hide() }
  function toggle() { root.opened ? root.close() : root.open() }

  SettingsStore { id: store }
  ThemePalette { id: themePal }

  // What every HUD control reads: palette and the settings that shape effects.
  QtObject {
    id: hudfxCtx
    readonly property var palette: themePal
    readonly property real intensity: store.intensity
    readonly property bool reduceMotion: store.reduceMotion
    readonly property int fps: store.fps
    readonly property bool running: root.opened && store.enabled
  }

  readonly property color fg: Commons.Color.popups.text
  readonly property color mutedFg: Qt.alpha(fg, 0.5)

  property string studioEffect: "bracket"
  readonly property var allIds: Registry.effects.map(function(e) { return e.id })
  function stepStudio(dir) {
    var i = allIds.indexOf(studioEffect)
    studioEffect = allIds[(i + (dir < 0 ? allIds.length - 1 : 1)) % allIds.length]
  }

  Autoplay { id: autoplay }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: false
    focusTarget: panel.loadedContent
    contentWidth: panel.fittedContentWidth(Style.space(480))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight)

    content: Item {
      id: body
      implicitHeight: hint.y + hint.height + Style.space(10)

      function demo() {
        if (!store.enabled) return
        var b = holdBtn.surface, r = row.surface, t = tile.surface
        autoplay.play([
          { s: b, t: "move", from: [-0.2, 0.5], to: [0.35, 0.55], d: 0.45 }, { t: "wait", d: 0.6 },
          { s: b, t: "down" }, { t: "wait", d: b.holdDuration + 0.35 }, { s: b, t: "up" }, { t: "wait", d: 0.5 },
          { s: b, t: "move", from: [0.35, 0.55], to: [1.3, 0.5], d: 0.35 },
          { s: r, t: "move", from: [-0.05, 0.5], to: [0.35, 0.5], d: 0.45 }, { t: "wait", d: 0.9 },
          { s: r, t: "down" }, { t: "wait", d: 0.1 }, { s: r, t: "up" }, { t: "wait", d: 1.0 },
          { s: r, t: "move", from: [0.35, 0.5], to: [0.6, 0.45], d: 0.5 }, { t: "wait", d: 0.5 },
          { s: r, t: "move", from: [0.6, 0.45], to: [0.62, 1.6], d: 0.3 },
          { s: t, t: "move", from: [0.4, -0.2], to: [0.45, 0.5], d: 0.45 }, { t: "wait", d: 1.4 },
          { s: t, t: "down" }, { t: "wait", d: 0.1 }, { s: t, t: "up" }, { t: "wait", d: 1.2 },
          { s: t, t: "move", from: [0.45, 0.5], to: [1.3, 0.5], d: 0.35 }
        ])
      }

      focus: true
      Keys.onPressed: function(event) {
        switch (event.key) {
        case Qt.Key_Escape: root.close(); break
        case Qt.Key_T:
        case Qt.Key_Space: store.toggle(); break
        case Qt.Key_Left: autoplay.stop(); root.stepStudio(-1); break
        case Qt.Key_Right: autoplay.stop(); root.stepStudio(1); break
        case Qt.Key_Home: autoplay.stop(); root.studioEffect = root.allIds[0]; break
        case Qt.Key_D: autoplay.playing ? autoplay.stop() : body.demo(); break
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

      // ---- Effect Studio ------------------------------------------------------------------
      Item {
        id: picker
        anchors { top: header.bottom; topMargin: Style.space(14); left: parent.left; right: parent.right }
        height: Style.space(26)
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: "EFFECT STUDIO"
          color: root.mutedFg
          font.family: Style.font.family; font.pixelSize: Style.font.caption; font.letterSpacing: 2
        }
        Row {
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(10)
          Text {
            text: "‹"; color: root.fg; font.family: Style.font.family; font.pixelSize: Style.font.title
            MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: root.stepStudio(-1) }
          }
          Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Registry.nameFor(root.studioEffect).toUpperCase() + "  ·  " + Registry.byId(root.studioEffect).pack.toUpperCase()
              + (Registry.byId(root.studioEffect).file ? "" : "  ·  NOT PORTED")
            color: root.fg
            font.family: Style.font.family; font.pixelSize: Style.font.caption + 1; font.letterSpacing: 2; font.bold: true
          }
          Text {
            text: "›"; color: root.fg; font.family: Style.font.family; font.pixelSize: Style.font.title
            MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: root.stepStudio(1) }
          }
        }
      }

      HudButton {
        id: holdBtn
        anchors { top: picker.bottom; topMargin: Style.space(14); left: parent.left }
        hud: hudfxCtx
        effect: root.studioEffect
        holdToAct: true
        danger: true
        text: "DISCONNECT ALL"
      }
      HudButton {
        id: clickBtn
        anchors { top: holdBtn.top; left: holdBtn.right; leftMargin: Style.space(12) }
        hud: hudfxCtx
        effect: root.studioEffect
        text: "APPLY"
      }

      HudRow {
        id: row
        anchors { top: holdBtn.bottom; topMargin: Style.space(14); left: parent.left; right: parent.right }
        hud: hudfxCtx
        effect: root.studioEffect
        index: "02"
        name: "HTTPS://OMARCHY.ORG"
        meta: "LINK · 5 M"
      }

      HudTile {
        id: tile
        anchors { top: row.bottom; topMargin: Style.space(14); left: parent.left }
        width: (parent.width - Style.space(12)) / 2
        hud: hudfxCtx
        effect: root.studioEffect
        icon: "󰖩"
        title: "WI-FI"
        subtitle: "CABIN-5G · 5 GHZ"
      }
      HudTile {
        id: tile2
        anchors { top: tile.top; right: parent.right }
        width: tile.width
        hud: hudfxCtx
        effect: root.studioEffect
        icon: "󰂯"
        title: "BLUETOOTH"
        subtitle: "2 CONNECTED"
      }

      // ---- readout ---------------------------------------------------------------------------
      Column {
        id: readout
        anchors { top: tile.bottom; topMargin: Style.space(14); left: parent.left; right: parent.right }
        spacing: Style.space(3)
        Repeater {
          model: [
            { n: "hold btn", s: holdBtn.surface }, { n: "button", s: clickBtn.surface },
            { n: "row", s: row.surface }, { n: "tile", s: tile.surface }, { n: "tile 2", s: tile2.surface }
          ]
          Text {
            required property var modelData
            readonly property var sf: modelData.s
            text: modelData.n.padEnd(9, " ") + "reveal " + sf.reveal.toFixed(2) + "  hold " + sf.hold.toFixed(2)
              + "  clicks " + sf.clicks.length + "  " + sf.fpsNow + " fps"
            color: sf.active ? root.fg : root.mutedFg
            font.family: Style.font.family; font.pixelSize: Style.font.caption - 1
          }
        }
      }

      Text {
        id: hint
        anchors { top: readout.bottom; topMargin: Style.space(12); left: parent.left; right: parent.right }
        text: (store.enabled ? "" : "Effects are off · ") + "← → effect · D autoplay · T on/off · Esc close"
        color: root.mutedFg
        font.family: Style.font.family; font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
      }
    }
  }
}
