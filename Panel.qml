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
  }  // first effect of the next (dir > 0) or previous pack in gallery order
  function jumpPack(dir) {
    var n = allIds.length, i = allIds.indexOf(studioEffect)
    var packOf = function(k) { return Registry.byId(allIds[((k % n) + n) % n]).pack }
    var cur = packOf(i), k = i
    if (dir > 0) { while (packOf(k) === cur && k < i + n) k++ }
    else {
      while (packOf(k) === cur && k > i - n) k--          // into the previous pack
      var prev = packOf(k)
      while (packOf(k - 1) === prev && k > i - n) k--      // back to its first effect
    }
    studioEffect = allIds[((k % n) + n) % n]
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
      implicitHeight: flick.y + flick.contentHeight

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
      // debugHud only: three effects revealed at once plus a hold, for the frame-budget check.
      // Every control under `item` whose objectName is "showcase" (HUD page stress / preview shots).
      function showcase(item, out) {
        if (!item) return out
        if (String(item.objectName).split(" ").indexOf("showcase") >= 0 && item.surface) out.push(item.surface)
        var k = item.children
        for (var i = 0; k && i < k.length; i++) showcase(k[i], out)
        return out
      }
      function stress() {
        if (!store.debugHud) return
        if (root.page === "hud") {
          var sc = body.showcase(hudPage, [])
          for (var j = 0; j < sc.length; j++) sc[j].pointerMove(sc[j].width * 0.45, sc[j].height * 0.5)
          stressEnd.restart()
          return
        }
        autoplay.stop()
        var list = [row.surface, tile.surface, useBtn.surface]
        for (var i = 0; i < list.length; i++) { list[i].pointerMove(list[i].width * 0.4, list[i].height * 0.5) }
        holdBtn.surface.pointerMove(holdBtn.width * 0.5, holdBtn.height * 0.5)
        holdBtn.surface.pointerPress()
        stressEnd.restart()
      }
      Timer {
        id: stressEnd
        interval: 6000
        onTriggered: {
          var list = [holdBtn.surface, row.surface, tile.surface, useBtn.surface].concat(body.showcase(hudPage, []))
          holdBtn.surface.pointerRelease()
          for (var i = 0; i < list.length; i++) list[i].pointerMove(-1e4, -1e4)
        }
      }
      // The HUD control tagged `name` in its objectName (space-separated tags).
      function tagged(item, name) {
        if (!item) return null
        if (String(item.objectName).split(" ").indexOf(name) >= 0 && item.surface) return item.surface
        var k = item.children
        for (var i = 0; k && i < k.length; i++) { var r = tagged(k[i], name); if (r) return r }
        return null
      }
      // D on the HUD page: a scripted pass over Now Playing and the calendar (the panel can't be hovered
      // by scripts, so this shows every control's effect for previews and screenshots).
      function hudDemo() {
        if (!store.enabled || root.page !== "hud") return
        function t(n) { return body.tagged(hudPage, n) }
        var tr = t("np-track"), art = t("np-art"), sk = t("np-seek"), pv = t("np-prev"), pl = t("np-play"), nx = t("np-next")
        var st = [
          { s: tr, t: "move", from: [-0.05, 0.5], to: [0.4, 0.5], d: 0.6 }, { t: "wait", d: 1.2 },
          { s: tr, t: "move", from: [0.4, 0.5], to: [0.9, 0.45], d: 1.0 }, { t: "wait", d: 0.4 },
          { s: tr, t: "move", from: [0.9, 0.45], to: [0.95, 1.6], d: 0.3 },
          { s: art, t: "move", from: [1.2, 0.3], to: [0.5, 0.5], d: 0.5 }, { t: "wait", d: 3.5 },
          { s: art, t: "move", from: [0.5, 0.5], to: [1.3, 0.6], d: 0.3 },
          { s: sk, t: "move", from: [-0.05, 0.5], to: [0.6, 0.5], d: 1.0 }, { t: "wait", d: 0.6 },
          { s: sk, t: "move", from: [0.6, 0.5], to: [0.6, 1.8], d: 0.25 }
        ]
        var btns = [pv, pl, nx]
        for (var b = 0; b < btns.length; b++) {
          if (!btns[b] || !btns[b].parent.enabled) continue
          st.push({ s: btns[b], t: "move", from: [0.2, -0.4], to: [0.5, 0.5], d: 0.35 }, { t: "wait", d: 0.8 })
          if (btns[b] === pl) st.push({ s: pl, t: "down" }, { t: "wait", d: 0.1 }, { s: pl, t: "up" }, { t: "wait", d: 1.2 }, { s: pl, t: "down" }, { t: "wait", d: 0.1 }, { s: pl, t: "up" }, { t: "wait", d: 0.6 })
          st.push({ s: btns[b], t: "move", from: [0.5, 0.5], to: [0.8, 1.6], d: 0.2 })
        }
        var row = [0, 1, 2, 3, 4, 5, 6, 13, 12, 11]
        for (var r = 0; r < row.length; r++) {
          var cell = t("cal-" + row[r]); if (!cell) continue
          var fwd = r < 7
          st.push({ s: cell, t: "move", from: [fwd ? -0.1 : 1.1, 0.5], to: [fwd ? 1.1 : -0.1, 0.5], d: 0.5 })
        }
        var td = t("cal-today")
        if (td) st.push({ s: td, t: "move", from: [0.5, -0.4], to: [0.5, 0.5], d: 0.4 }, { t: "wait", d: 1.4 },
                        { s: td, t: "down" }, { t: "wait", d: 0.1 }, { s: td, t: "up" }, { t: "wait", d: 1.4 },
                        { s: td, t: "move", from: [0.5, 0.5], to: [1.5, 0.5], d: 0.3 })
        var xm = t("cal-xmas")
        if (xm) st.push({ s: xm, t: "move", from: [-0.4, 0.5], to: [0.5, 0.5], d: 0.35 }, { t: "wait", d: 1.6 },
                        { s: xm, t: "move", from: [0.5, 0.5], to: [0.5, 1.6], d: 0.3 })
        autoplay.play(st)
      }
      function setPage(p) { autoplay.stop(); root.page = p; flick.contentY = 0; body.forceActiveFocus() }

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
        case Qt.Key_PageDown: if (!studio) return; autoplay.stop(); root.jumpPack(1); break
        case Qt.Key_PageUp: if (!studio) return; autoplay.stop(); root.jumpPack(-1); break
        case Qt.Key_D: autoplay.playing ? autoplay.stop() : (studio ? body.demo() : body.hudDemo()); break
        case Qt.Key_S: if (!store.debugHud) return; body.stress(); break
        default: return
        }
        event.accepted = true
      }

      // ---- header ------------------------------------------------------------------------------
      Item {
        id: header
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: Style.space(32)
        Text {
          id: title
          anchors.verticalCenter: parent.verticalCenter
          text: "HUD FX"
          color: root.fg
          font.family: Style.font.family
          font.pixelSize: Style.font.title
          font.bold: true
        }
        ButtonGroup {
          id: tabs
          anchors { left: title.right; leftMargin: Style.space(16); verticalCenter: parent.verticalCenter }
          options: [{ value: "hud", label: "HUD" }, { value: "studio", label: "STUDIO" }]
          value: root.page
          foreground: root.fg
          accent: root.accent
          fontSize: Style.font.caption
          onChanged: function(v) { autoplay.stop(); root.page = v; flick.contentY = 0 }
        }
        ToggleSwitch {
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          checked: store.enabled
          onToggled: store.toggle()
        }
      }

      // Both pages scroll when the screen is too short for them (small or scaled displays); keyboard
      // focus scrolls the focused control into view.
      Flickable {
        id: flick
        anchors { top: header.bottom; topMargin: Style.space(14); left: parent.left; right: parent.right; bottom: parent.bottom }
        contentWidth: width
        contentHeight: (root.page === "hud" ? hudPage.height : studioPage.height) + Style.space(4)
        interactive: contentHeight > height + 1
        boundsBehavior: Flickable.StopAtBounds
        clip: interactive
        onContentHeightChanged: if (contentY > Math.max(0, contentHeight - height)) contentY = Math.max(0, contentHeight - height)

        function reveal(item) {
          if (!item || !interactive) return
          var p = item.mapToItem(flick.contentItem, 0, 0)
          if (p.y < contentY) contentY = Math.max(0, p.y - Style.space(8))
          else if (p.y + item.height > contentY + height) contentY = Math.min(contentHeight - height, p.y + item.height - height + Style.space(8))
        }
        Connections {
          target: body.Window.window
          function onActiveFocusItemChanged() { flick.reveal(body.Window.window ? body.Window.window.activeFocusItem : null) }
        }

        // ---- HUD page ----------------------------------------------------------------------------
        Column {
          id: hudPage
          visible: root.page === "hud"
          width: flick.width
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
            visible: !store.enabled
            width: parent.width
            text: "Effects are off"
            color: root.mutedFg
            font.family: Style.font.family; font.pixelSize: Style.font.caption
          }
        }

        // ---- Studio page -------------------------------------------------------------------------
        Item {
          id: studioPage
          visible: root.page === "studio"
          width: flick.width
          height: debugCol.y + debugCol.height
          property bool more: false

          // ‹ effect name ›
          Item {
            id: picker
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: Style.space(28)
            Text {
              anchors { left: parent.left; verticalCenter: parent.verticalCenter }
              text: "‹"; color: root.fg; font.family: Style.font.family; font.pixelSize: Style.font.title + 2
              MouseArea { anchors.fill: parent; anchors.margins: -8; cursorShape: Qt.PointingHandCursor; onClicked: root.stepStudio(-1) }
            }
            Column {
              anchors.centerIn: parent
              spacing: Style.space(2)
              Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Registry.nameFor(root.studioEffect).toUpperCase()
                color: root.fg
                font.family: Style.font.family; font.pixelSize: Style.font.caption + 2; font.letterSpacing: 2.5; font.bold: true
              }
              Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Registry.packName(Registry.byId(root.studioEffect).pack).toUpperCase() + "  ·  "
                      + (root.allIds.indexOf(root.studioEffect) + 1) + " / " + root.allIds.length + "  ›"
                color: root.mutedFg
                font.family: Style.font.family; font.pixelSize: Style.font.caption - 1; font.letterSpacing: 2
                // click: jump to the first effect of the next pack
                MouseArea {
                  anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor
                  onClicked: root.jumpPack(1)
                }
              }
            }
            Text {
              anchors { right: parent.right; verticalCenter: parent.verticalCenter }
              text: "›"; color: root.fg; font.family: Style.font.family; font.pixelSize: Style.font.title + 2
              MouseArea { anchors.fill: parent; anchors.margins: -8; cursorShape: Qt.PointingHandCursor; onClicked: root.stepStudio(1) }
            }
          }

          HudButton {
            id: holdBtn
            anchors { top: picker.bottom; topMargin: Style.space(14); left: parent.left }
            width: (parent.width - Style.space(12)) / 2
            hud: hudfxCtx; live: studioPage.visible
            effect: root.studioEffect
            holdToAct: true
            danger: true
            text: "HOLD TO CONFIRM"
          }
          HudButton {
            id: useBtn
            anchors { top: holdBtn.top; right: parent.right }
            width: holdBtn.width
            hud: hudfxCtx; live: studioPage.visible
            effect: root.studioEffect
            text: store.mode === "single" && store.effect === root.studioEffect ? "IN USE" : "USE THIS EFFECT"
            onActivated: store.setEffect(root.studioEffect)
          }

          HudRow {
            id: row
            anchors { top: holdBtn.bottom; topMargin: Style.space(12); left: parent.left; right: parent.right }
            hud: hudfxCtx; live: studioPage.visible
            effect: root.studioEffect
            index: "01"
            name: "HTTPS://OMARCHY.ORG"
            meta: "LINK"
          }

          HudTile {
            id: tile
            anchors { top: row.bottom; topMargin: Style.space(12); left: parent.left; right: parent.right }
            hud: hudfxCtx; live: studioPage.visible
            effect: root.studioEffect
            icon: "󰖩"
            title: "WI-FI"
            subtitle: "CABIN-5G · CONNECTED"
          }

          PanelSeparator {
            id: sep
            anchors { top: tile.bottom; topMargin: Style.space(16); left: parent.left; right: parent.right }
            foreground: root.fg
          }

          Column {
            id: settingsCol
            anchors { top: sep.bottom; topMargin: Style.space(8); left: parent.left; right: parent.right }

            SettingRow {
              width: parent.width; label: "PACK"; fg: root.fg
              EffectStepper {
                options: Registry.packs.map(function(p) {
                  return { value: p, label: Registry.packName(p) + (p === "seasonal" ? "" : "  ·  " + Registry.idsInPack(p).length) }
                })
                value: store.pack; fg: root.fg; accent: root.accent
                onPicked: function(id) { store.setPack(id) }
              }
            }
            SettingRow {
              width: parent.width; label: "MODE"; fg: root.fg
              ButtonGroup {
                anchors.verticalCenter: parent.verticalCenter
                options: [{ value: "mix", label: "MIX" }, { value: "single", label: "ONE EFFECT" }]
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
              width: parent.width; label: "SYSTEM BUTTONS"; fg: root.fg
              KeySwitch { checked: store.systemButtons; accent: root.accent; onToggled: store.setSystemButtons(!store.systemButtons) }
            }
            SettingRow {
              width: parent.width; label: "APP BUTTONS"; fg: root.fg
              KeySwitch { checked: store.appButtons; accent: root.accent; onToggled: store.setAppButtons(!store.appButtons) }
            }
            SettingRow {
              width: parent.width; label: "REDUCE MOTION"; fg: root.fg
              KeySwitch { checked: store.reduceMotion; accent: root.accent; onToggled: store.setReduceMotion(!store.reduceMotion) }
            }

            // More options: per-control effects (mix mode) and frame rate
            Item {
              id: moreRow
              width: parent.width; height: Style.space(32)
              activeFocusOnTab: true
              Keys.onReturnPressed: studioPage.more = !studioPage.more
              Keys.onSpacePressed: studioPage.more = !studioPage.more
              Rectangle {
                anchors.fill: parent; visible: moreRow.activeFocus
                color: "transparent"; border.width: 2; border.color: root.accent
                radius: Style.cornerRadius > 0 ? 4 : 0
              }
              Text {
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                text: (studioPage.more ? "▾  " : "▸  ") + "MORE OPTIONS"
                color: root.mutedFg
                font.family: Style.font.family; font.pixelSize: Style.font.caption; font.letterSpacing: 2
              }
              MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: studioPage.more = !studioPage.more }
            }
            Repeater {
              model: studioPage.more && store.mode === "mix" ? [["button", "BUTTONS"], ["row", "ROWS"], ["tile", "TILES"], ["art", "ART"]] : []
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
              visible: studioPage.more
              width: parent.width; label: "FRAME RATE"; fg: root.fg
              ButtonGroup {
                anchors.verticalCenter: parent.verticalCenter
                options: [{ value: "30", label: "30 FPS" }, { value: "60", label: "60 FPS" }]
                value: String(store.fps); foreground: root.fg; accent: root.accent; fontSize: Style.font.caption
                onChanged: function(v) { store.setFps(parseInt(v)) }
              }
            }
          }

          // debugHud: live state of the sample controls (idle must read 0 fps)
          Column {
            id: debugCol
            visible: store.debugHud
            anchors { top: settingsCol.bottom; topMargin: visible ? Style.space(10) : 0; left: parent.left; right: parent.right }
            height: visible ? implicitHeight : 0
            spacing: Style.space(2)
            Repeater {
              model: store.debugHud ? [
                { n: "hold btn", s: holdBtn.surface }, { n: "use btn", s: useBtn.surface },
                { n: "row", s: row.surface }, { n: "tile", s: tile.surface }
              ] : []
              Text {
                required property var modelData
                readonly property var sf: modelData.s
                text: modelData.n.padEnd(9, " ") + "reveal " + sf.reveal.toFixed(2) + "  hold " + sf.hold.toFixed(2)
                  + "  " + (sf.active ? sf.fpsNow : 0) + " fps" + (sf.active ? "  ACTIVE" : "  idle")
                color: sf.active ? root.fg : root.mutedFg
                font.family: Style.font.family; font.pixelSize: Style.font.caption - 1
              }
            }
          }

      }
      }
    }
  }
}
