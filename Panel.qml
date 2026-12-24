import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "fx/Registry.js" as Registry
import "ui"

// The HUD FX panel, loaded by BarWidget. Two pages:
//   HUD    · Now Playing (MPRIS) and Calendar, every part an FxSurface control
//   STUDIO · a gallery of every effect on a sample button, row and tile, and the settings (pack, mode,
//            effect per control kind, intensity, fps, reduce motion), persisted through the service.
// Keyboard: Tab / Shift+Tab reach every control, 1 / 2 switch page, T on/off, Esc closes;
// on the Studio page ← → step the gallery and D plays a scripted demo.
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
  readonly property color accent: Commons.Color.accent

  property string page: "hud"               // hud | studio
  readonly property var fxSettings: ({ pack: store.pack, mode: store.mode, effect: store.effect, mix: store.mix })
  function fx(kind) { return Registry.effectFor(root.fxSettings, kind) }
  readonly property string calEffect: store.mode === "single" ? store.effect
    : (store.activePack === "christmas" ? "holly" : root.fx("tile"))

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
      implicitHeight: (root.page === "hud" ? hudPage : studioPage).y + (root.page === "hud" ? hudPage : studioPage).height + Style.space(4)

      function demo() {
        if (!store.enabled || root.page !== "studio") return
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
      function setPage(p) { autoplay.stop(); root.page = p; body.forceActiveFocus() }

      focus: true
      Keys.onPressed: function(event) {
        var studio = root.page === "studio"
        switch (event.key) {
        case Qt.Key_Escape: root.close(); break
        case Qt.Key_T: store.toggle(); break
        case Qt.Key_1: body.setPage("hud"); break
        case Qt.Key_2: body.setPage("studio"); break
        case Qt.Key_Left: if (!studio) return; autoplay.stop(); root.stepStudio(-1); break
        case Qt.Key_Right: if (!studio) return; autoplay.stop(); root.stepStudio(1); break
        case Qt.Key_Home: if (!studio) return; autoplay.stop(); root.studioEffect = root.allIds[0]; break
        case Qt.Key_D: if (!studio) return; autoplay.playing ? autoplay.stop() : body.demo(); break
        default: return
        }
        event.accepted = true
      }

      // ---- header ------------------------------------------------------------------------------
      Item {
        id: header
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: Style.space(30)
        Text {
          id: title
          anchors.verticalCenter: parent.verticalCenter
          text: "HUD FX"
          color: root.fg
          font.family: Style.font.family
          font.pixelSize: Style.font.title
          font.bold: true
        }
        Text {
          anchors { left: title.right; leftMargin: Style.space(12); verticalCenter: parent.verticalCenter }
          text: (store.enabled ? store.activePack.toUpperCase() + (store.pack === "seasonal" ? " · SEASONAL" : "")
                 + " · " + (store.mode === "single" ? Registry.nameFor(store.effect).toUpperCase() : "MIX") : "EFFECTS OFF")
          color: root.mutedFg
          font.family: Style.font.family; font.pixelSize: Style.font.caption; font.letterSpacing: 2
        }
        ToggleSwitch {
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          checked: store.enabled
          onToggled: store.toggle()
        }
      }

      ButtonGroup {
        id: tabs
        anchors { top: header.bottom; topMargin: Style.space(10); left: parent.left }
        options: [{ value: "hud", label: "HUD" }, { value: "studio", label: "STUDIO" }]
        value: root.page
        foreground: root.fg
        accent: root.accent
        fontSize: Style.font.caption + 1
        onChanged: function(v) { autoplay.stop(); root.page = v }
      }

      // ---- HUD page ----------------------------------------------------------------------------
      Column {
        id: hudPage
        visible: root.page === "hud"
        anchors { top: tabs.bottom; topMargin: Style.space(14); left: parent.left; right: parent.right }
        spacing: Style.space(10)

        PanelSectionHeader { text: "NOW PLAYING"; foreground: root.fg; width: parent.width }
        NowPlaying {
          width: parent.width
          hud: hudfxCtx; live: hudPage.visible
          artEffect: root.fx("art"); rowEffect: root.fx("row"); buttonEffect: root.fx("button")
          fg: root.fg
        }
        Item { width: 1; height: Style.space(2) }
        PanelSectionHeader { text: "CALENDAR"; foreground: root.fg; width: parent.width }
        CalendarCard {
          width: parent.width
          hud: hudfxCtx; live: hudPage.visible
          cellEffect: root.calEffect; buttonEffect: root.fx("button")
          fg: root.fg
        }
        Text {
          width: parent.width
          text: (store.enabled ? "" : "Effects are off · ") + "Tab moves between controls · 2 Studio · T on/off · Esc close"
          color: root.mutedFg
          font.family: Style.font.family; font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }
      }

      // ---- Studio page -------------------------------------------------------------------------
      Item {
        id: studioPage
        visible: root.page === "studio"
        anchors { top: tabs.bottom; topMargin: Style.space(14); left: parent.left; right: parent.right }
        height: hint.y + hint.height

        Item {
          id: picker
          anchors { top: parent.top; left: parent.left; right: parent.right }
          height: Style.space(26)
          Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "GALLERY  " + (root.allIds.indexOf(root.studioEffect) + 1) + " / " + root.allIds.length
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
          anchors { top: picker.bottom; topMargin: Style.space(12); left: parent.left }
          hud: hudfxCtx; live: studioPage.visible
          effect: root.studioEffect
          holdToAct: true
          danger: true
          text: "DISCONNECT ALL"
        }
        HudButton {
          id: useBtn
          anchors { top: holdBtn.top; left: holdBtn.right; leftMargin: Style.space(12) }
          hud: hudfxCtx; live: studioPage.visible
          effect: root.studioEffect
          text: store.mode === "single" && store.effect === root.studioEffect ? "IN USE" : "USE EVERYWHERE"
          onActivated: store.setEffect(root.studioEffect)
        }
        HudButton {
          id: favBtn
          anchors { top: holdBtn.top; right: parent.right }
          hud: hudfxCtx; live: studioPage.visible
          effect: root.studioEffect
          text: store.favourites.indexOf(root.studioEffect) >= 0 ? "★" : "☆"
          onActivated: store.toggleFavourite(root.studioEffect)
        }

        HudRow {
          id: row
          anchors { top: holdBtn.bottom; topMargin: Style.space(12); left: parent.left; right: parent.right }
          hud: hudfxCtx; live: studioPage.visible
          effect: root.studioEffect
          index: "02"
          name: "HTTPS://OMARCHY.ORG"
          meta: "LINK · 5 M"
        }

        HudTile {
          id: tile
          anchors { top: row.bottom; topMargin: Style.space(12); left: parent.left }
          width: (parent.width - Style.space(12)) / 2
          hud: hudfxCtx; live: studioPage.visible
          effect: root.studioEffect
          icon: "󰖩"
          title: "WI-FI"
          subtitle: "CABIN-5G · 5 GHZ"
        }
        HudTile {
          id: tile2
          anchors { top: tile.top; right: parent.right }
          width: tile.width
          hud: hudfxCtx; live: studioPage.visible
          effect: root.studioEffect
          icon: "󰂯"
          title: "BLUETOOTH"
          subtitle: "2 CONNECTED"
        }

        PanelSeparator {
          id: sep
          anchors { top: tile.bottom; topMargin: Style.space(14); left: parent.left; right: parent.right }
          foreground: root.fg
        }

        Column {
          id: settingsCol
          anchors { top: sep.bottom; topMargin: Style.space(10); left: parent.left; right: parent.right }

          SettingRow {
            width: parent.width; label: "PACK"; fg: root.fg
            ButtonGroup {
              anchors.verticalCenter: parent.verticalCenter
              options: [{ value: "christmas", label: "CHRISTMAS" }, { value: "classic", label: "CLASSIC" }, { value: "seasonal", label: "SEASONAL" }]
              value: store.pack; foreground: root.fg; accent: root.accent; fontSize: Style.font.caption
              onChanged: function(v) { store.setPack(v) }
            }
          }
          SettingRow {
            width: parent.width; label: "MODE"; fg: root.fg
            ButtonGroup {
              anchors.verticalCenter: parent.verticalCenter
              options: [{ value: "mix", label: "MIX" }, { value: "single", label: "SINGLE" }]
              value: store.mode; foreground: root.fg; accent: root.accent; fontSize: Style.font.caption
              onChanged: function(v) { store.setMode(v) }
            }
          }
          SettingRow {
            visible: store.mode === "single"
            width: parent.width; label: "EFFECT"; fg: root.fg
            EffectStepper {
              pack: store.pack; value: store.effect; fg: root.fg; accent: root.accent
              onPicked: function(id) { store.setEffect(id) }
            }
          }
          Repeater {
            model: store.mode === "mix" ? [["button", "BUTTONS"], ["row", "ROWS"], ["tile", "TILES"], ["art", "ART"]] : []
            SettingRow {
              required property var modelData
              width: settingsCol.width; label: modelData[1]; fg: root.fg
              EffectStepper {
                pack: store.pack; value: root.fx(modelData[0]); fg: root.fg; accent: root.accent
                onPicked: function(id) { store.setMix(modelData[0], id) }
              }
            }
          }
          SettingRow {
            width: parent.width; label: "INTENSITY"; fg: root.fg
            KeySlider {
              bar: root.bar
              minimum: 0.3; maximum: 1.5; step: 0.05
              value: store.intensity; fg: root.fg; accent: root.accent
              onCommitted: function(v) { store.setIntensity(v) }
            }
          }
          SettingRow {
            width: parent.width; label: "FRAME RATE"; fg: root.fg
            ButtonGroup {
              anchors.verticalCenter: parent.verticalCenter
              options: [{ value: "30", label: "30 FPS" }, { value: "60", label: "60 FPS" }]
              value: String(store.fps); foreground: root.fg; accent: root.accent; fontSize: Style.font.caption
              onChanged: function(v) { store.setFps(parseInt(v)) }
            }
          }
          Toggle {
            width: parent.width
            label: "Reduce motion"
            description: "Calm fades only: no particles, no scramble"
            checked: store.reduceMotion
            foreground: root.fg; accent: root.accent
            titleSize: Style.font.body
            onClicked: store.setReduceMotion(!store.reduceMotion)
          }
        }

        Text {
          id: hint
          anchors { top: settingsCol.bottom; topMargin: Style.space(10); left: parent.left; right: parent.right }
          text: (store.enabled ? "" : "Effects are off · ") + "← → gallery · D demo · Tab controls · 1 HUD · Esc close"
          color: root.mutedFg
          font.family: Style.font.family; font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }
      }
    }
  }
}
