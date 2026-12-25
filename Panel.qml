import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "fx/Registry.js" as Registry
import "ui"

// The HUD FX panel, loaded by BarWidget. Laid out like EdgeFx's: a header with the power switch, a tab bar,
// and one page per tab.
//   Christmas / Classic · every effect of the pack as a card. Each card plays its effect; press or
//                         hold it to see it react, click to use it.
//   Tune                · one effect or the pack mix, intensity, where effects play, motion, frame rate
// Keyboard: Tab / Shift+Tab reach every card and control, 1–3 switch tab, T on/off, Esc closes, D plays a
// scripted pass over the cards (for previews: the panel can't be hovered by scripts).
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

  // What every effect card reads: palette and the settings that shape effects.
  QtObject {
    id: hudfxCtx
    readonly property var palette: themePal
    readonly property real intensity: store.intensity
    readonly property bool reduceMotion: store.reduceMotion
    readonly property int fps: store.fps
    readonly property bool running: root.opened && store.enabled
  }

  readonly property color fg: Commons.Color.popups.text
  readonly property color accent: Commons.Color.accent
  readonly property color popBg: Commons.Color.popups.background
  readonly property color primary: themePal.acc
  readonly property color mutedFg: Qt.alpha(fg, 0.45)
  readonly property bool rounded: Style.cornerRadius > 0
  function pill(h) { return rounded ? h / 2 : 0 }

  readonly property var packTabs: ["christmas", "classic"]
  readonly property var tabLabels: ["Christmas", "Classic", "Tune"]
  // Opens on the pack of the effect in use.
  property int tab: Math.max(0, packTabs.indexOf(store.mode === "single" && Registry.has(store.effect)
    ? Registry.byId(store.effect).pack : store.activePack))
  readonly property string tabPack: tab < packTabs.length ? packTabs[tab] : ""

  function use(id) {
    var p = Registry.byId(id).pack
    if (store.pack !== p && store.pack !== "seasonal") store.setPack(p)
    store.setEffect(id)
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
    contentWidth: panel.fittedContentWidth(Style.space(380))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight)

    content: Item {
      id: body
      implicitHeight: Style.space(500)

      Connections { target: root; function onOpenedChanged() { if (!root.opened) return; gridView.contentY = 0; tuneView.contentY = 0 } }

      function setTab(i) { autoplay.stop(); root.tab = i; body.forceActiveFocus() }

      // D on an effect tab: the pointer passes over each card in turn (a press on every third), so the
      // whole pack can be seen without hovering. Scripted presses never pick an effect.
      function gridDemo() {
        var st = []
        for (var i = 0; i < cards.count; i++) {
          var c = cards.itemAt(i); if (!c) continue
          var s = c.surface
          st.push({ t: "call", f: gridView.revealer(c) })
          st.push({ s: s, t: "move", from: [-0.1, 0.55], to: [0.45, 0.5], d: 0.35 }, { t: "wait", d: 0.9 })
          if (i % 3 === 1) st.push({ s: s, t: "down" }, { t: "wait", d: 0.12 }, { s: s, t: "up" }, { t: "wait", d: 0.8 })
          st.push({ s: s, t: "move", from: [0.45, 0.5], to: [1.15, 0.55], d: 0.25 })
        }
        autoplay.play(st)
      }
      focus: true
      Keys.onPressed: function(event) {
        switch (event.key) {
        case Qt.Key_Escape: root.close(); break
        case Qt.Key_T: store.toggle(); break
        case Qt.Key_1: body.setTab(0); break
        case Qt.Key_2: body.setTab(1); break
        case Qt.Key_3: body.setTab(2); break
        case Qt.Key_D:
          if (autoplay.playing) autoplay.stop()
          else if (store.enabled && root.tab < 2) body.gridDemo()
          break
        default: return
        }
        event.accepted = true
      }

      // ---- header ------------------------------------------------------------------------------
      Item {
        id: header
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: Style.space(30)

        Item {
          id: statusDot
          anchors.verticalCenter: parent.verticalCenter
          width: Style.space(14); height: width
          Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: store.enabled ? Qt.alpha(root.primary, 0.28) : "transparent"
            Behavior on color { ColorAnimation { duration: 160 } }
          }
          Rectangle {
            anchors.centerIn: parent
            width: Style.space(8); height: width; radius: width / 2
            color: store.enabled ? root.primary : root.mutedFg
            Behavior on color { ColorAnimation { duration: 160 } }
          }
        }
        Text {
          anchors { left: statusDot.right; leftMargin: Style.space(8); verticalCenter: parent.verticalCenter }
          text: "HUD FX"
          color: root.fg
          font.family: Style.font.family
          font.pixelSize: Style.font.title
          font.bold: true
        }
        PillSwitch {
          anchors { right: parent.right; verticalCenter: parent.verticalCenter }
          checked: store.enabled
          onToggled: store.toggle()
        }
      }

      // ---- tab bar -----------------------------------------------------------------------------
      Segmented {
        id: tabBar
        anchors { top: header.bottom; topMargin: Style.space(12); left: parent.left; right: parent.right }
        labels: root.tabLabels
        current: root.tab
        onPicked: function(i) { body.setTab(i) }
      }

      // ---- effect tabs: every effect of the pack as a card ------------------------------------
      Flickable {
        id: gridView
        visible: root.tab < 2
        anchors { top: tabBar.bottom; topMargin: Style.space(12); left: parent.left; right: parent.right; bottom: parent.bottom }
        contentWidth: width
        contentHeight: gridCol.implicitHeight + Style.space(4)
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        // Scrolls so `item` is in view (keyboard focus and the scripted demo).
        function reveal(item) {
          if (!item || contentHeight <= height) return
          var p = item.mapToItem(gridView.contentItem, 0, 0)
          if (p.y < contentY) contentY = Math.max(0, p.y - Style.space(8))
          else if (p.y + item.height > contentY + height) contentY = Math.min(contentHeight - height, p.y + item.height - height + Style.space(8))
        }
        function revealer(item) { return function() { gridView.reveal(item) } }
        Connections {
          target: body.Window.window
          function onActiveFocusItemChanged() { if (gridView.visible) gridView.reveal(body.Window.window ? body.Window.window.activeFocusItem : null) }
        }

        Column {
          id: gridCol
          width: gridView.width
          spacing: Style.space(10)

          Text {
            width: parent.width
            wrapMode: Text.WordWrap
            text: !store.enabled ? "Effects are off. Switch them on above to try them."
              : "Every card plays its effect. Press or hold one to see it react, click to use it."
            color: root.mutedFg
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }

          Grid {
            id: grid
            width: parent.width
            columns: 2
            spacing: Style.space(8)
            Repeater {
              id: cards
              model: root.tabPack ? Registry.idsInPack(root.tabPack) : []
              EffectCard {
                required property var modelData
                width: (grid.width - grid.spacing) / 2
                hud: hudfxCtx
                // only the cards in view animate
                readonly property real cardTop: grid.y + y
                live: gridView.visible && cardTop + height > gridView.contentY && cardTop < gridView.contentY + gridView.height
                effect: modelData
                name: Registry.nameFor(modelData)
                selected: store.mode === "single" && store.effect === modelData
                fg: root.fg; popBg: root.popBg; accent: root.accent; rounded: root.rounded
                onPicked: if (!autoplay.playing) root.use(modelData)
              }
            }
          }
        }
      }

      // ---- Tune tab --------------------------------------------------------------------------
      Flickable {
        id: tuneView
        visible: root.tab === 2
        anchors { top: tabBar.bottom; topMargin: Style.space(12); left: parent.left; right: parent.right; bottom: parent.bottom }
        contentWidth: width
        contentHeight: tuneCol.implicitHeight + Style.space(4)
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
          id: tuneCol
          width: tuneView.width
          spacing: Style.space(14)

          Column {
            width: parent.width
            spacing: Style.space(6)
            Text { text: "Effects"; color: root.mutedFg; font.family: Style.font.family; font.pixelSize: Style.font.caption }
            Segmented {
              width: parent.width
              labels: ["One effect", "Pack mix"]
              current: store.mode === "mix" ? 1 : 0
              onPicked: function(i) { store.setMode(i === 1 ? "mix" : "single") }
            }
            Text {
              width: parent.width
              wrapMode: Text.WordWrap
              text: store.mode === "mix"
                ? "Each kind of control gets its own effect from the " + Registry.packName(store.activePack) + " pack."
                : Registry.nameFor(store.effect) + " on every control. Pick another on the Christmas or Classic tab."
              color: root.mutedFg
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
            }
          }

          Slim {
            width: parent.width
            label: "Intensity"
            from: 0.3; to: 1.5
            value: store.intensity
            display: Math.round(cur * 100) + "%"
            onCommitted: function(v) { store.setIntensity(v) }
          }

          Rectangle { width: parent.width; height: 1; color: Qt.alpha(root.fg, 0.1) }

          SwitchRow {
            width: parent.width
            label: "Shell panels"
            hint: "Outlined buttons in Omarchy's own panels and popups"
            checked: store.systemButtons
            onToggled: store.setSystemButtons(!store.systemButtons)
          }
          SwitchRow {
            width: parent.width
            label: "App windows"
            hint: "Outlined buttons inside apps, like settings windows and web pages"
            checked: store.appButtons
            onToggled: store.setAppButtons(!store.appButtons)
          }
          SwitchRow {
            width: parent.width
            label: "Reduce motion"
            hint: "A calm glow instead of moving effects"
            checked: store.reduceMotion
            onToggled: store.setReduceMotion(!store.reduceMotion)
          }

          Rectangle { width: parent.width; height: 1; color: Qt.alpha(root.fg, 0.1) }

          Column {
            width: parent.width
            spacing: Style.space(6)
            Text { text: "FPS"; color: root.mutedFg; font.family: Style.font.family; font.pixelSize: Style.font.caption }
            Segmented {
              width: parent.width
              labels: ["30", "60"]
              current: store.fps <= 30 ? 0 : 1
              onPicked: function(i) { store.setFps(i === 0 ? 30 : 60) }
            }
          }
        }
      }
    }
  }

  // ---- components (the EdgeFx panel's) ------------------------------------------------------

  // Pill switch.
  component PillSwitch: Rectangle {
    id: sw
    property bool checked: false
    signal toggled()
    width: Style.space(40); height: Style.space(22)
    radius: root.pill(height)
    color: checked ? Qt.alpha(root.primary, 0.9) : Qt.alpha(root.fg, 0.16)
    Behavior on color { ColorAnimation { duration: 160 } }
    Rectangle {
      width: parent.height - Style.space(6); height: width
      radius: root.pill(height)
      anchors.verticalCenter: parent.verticalCenter
      x: sw.checked ? parent.width - width - Style.space(3) : Style.space(3)
      color: sw.checked ? root.popBg : root.fg
      Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sw.toggled() }
    activeFocusOnTab: true
    Keys.onSpacePressed: sw.toggled()
    Keys.onReturnPressed: sw.toggled()
    Rectangle {
      anchors.fill: parent; anchors.margins: -3
      radius: root.pill(height)
      color: "transparent"; border.width: 2; border.color: root.accent
      visible: sw.activeFocus
    }
  }

  // A label with a one-line hint, and a pill switch on the right.
  component SwitchRow: Item {
    id: row
    property string label: ""
    property string hint: ""
    property bool checked: false
    signal toggled()
    height: Math.max(Style.space(24), texts.implicitHeight)
    Column {
      id: texts
      anchors { left: parent.left; right: rowSwitch.left; rightMargin: Style.space(12); verticalCenter: parent.verticalCenter }
      spacing: Style.space(2)
      Text { text: row.label; color: root.fg; font.family: Style.font.family; font.pixelSize: Style.font.body }
      Text {
        width: parent.width
        visible: row.hint !== ""
        text: row.hint
        wrapMode: Text.WordWrap
        color: root.mutedFg
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
    }
    PillSwitch {
      id: rowSwitch
      anchors { right: parent.right; verticalCenter: parent.verticalCenter }
      checked: row.checked
      onToggled: row.toggled()
    }
  }

  // Segmented pill control with a sliding active pill.
  component Segmented: Item {
    id: seg
    property var labels: []
    property int current: 0
    signal picked(int i)
    height: Style.space(28)
    readonly property real cell: (width - Style.space(4)) / Math.max(1, labels.length)

    Rectangle {
      anchors.fill: parent
      radius: root.pill(height)
      color: Qt.alpha(root.fg, 0.07)
      border.width: 1
      border.color: seg.activeFocus ? root.accent : Qt.alpha(root.fg, 0.12)
    }
    Rectangle {
      x: Style.space(2) + seg.current * seg.cell
      y: Style.space(2)
      width: seg.cell
      height: parent.height - Style.space(4)
      radius: root.pill(height)
      color: Qt.alpha(root.accent, 0.28)
      border.width: 1
      border.color: Qt.alpha(root.accent, 0.9)
      Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    }
    Row {
      x: Style.space(2); y: Style.space(2)
      Repeater {
        model: seg.labels
        Item {
          required property int index
          required property var modelData
          width: seg.cell
          height: seg.height - Style.space(4)
          Text {
            anchors.centerIn: parent
            text: parent.modelData
            color: seg.current === parent.index ? root.fg : root.mutedFg
            font.family: Style.font.family
            font.pixelSize: Style.font.bodySmall
            font.bold: seg.current === parent.index
          }
          MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: seg.picked(parent.index) }
        }
      }
    }
    activeFocusOnTab: true
    Keys.onLeftPressed: if (seg.current > 0) seg.picked(seg.current - 1)
    Keys.onRightPressed: if (seg.current < seg.labels.length - 1) seg.picked(seg.current + 1)
  }

  // Slim slider: filled track, round handle, right-aligned live value pill. Commits on release.
  component Slim: Item {
    id: sl
    property string label: ""
    property string display: ""
    property real from: 0
    property real to: 1
    property real value: 0
    property real dragV: -1                 // while dragging; the bound value takes over again on release
    readonly property real cur: dragV >= 0 ? dragV : value
    signal committed(real v)
    height: Style.space(42)
    readonly property real frac: Math.max(0, Math.min(1, (cur - from) / (to - from)))

    Text {
      text: sl.label
      color: root.mutedFg
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
    }
    Rectangle {
      anchors.right: parent.right
      height: Style.space(18)
      width: valueText.implicitWidth + Style.space(14)
      radius: root.pill(height)
      color: Qt.alpha(root.fg, 0.08)
      Text {
        id: valueText
        anchors.centerIn: parent
        text: sl.display
        color: root.fg
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
    }
    Rectangle {
      id: track
      anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: Style.space(6) }
      height: Style.space(4)
      radius: root.pill(height)
      color: Qt.alpha(root.fg, 0.16)
      Rectangle {
        width: track.width * sl.frac
        height: parent.height
        radius: parent.radius
        color: root.accent
      }
      Rectangle {
        x: track.width * sl.frac - width / 2
        anchors.verticalCenter: parent.verticalCenter
        width: handleMa.pressed || sl.activeFocus ? Style.space(15) : Style.space(13)
        height: width
        radius: width / 2
        color: root.fg
        border.width: 2
        border.color: root.accent
        Behavior on width { NumberAnimation { duration: 90 } }
      }
      MouseArea {
        id: handleMa
        anchors.fill: parent
        anchors.topMargin: -Style.space(10); anchors.bottomMargin: -Style.space(10)
        preventStealing: true
        function valueAt(mx) { return sl.from + (sl.to - sl.from) * Math.max(0, Math.min(1, mx / track.width)) }
        onPressed: function(m) { sl.dragV = valueAt(m.x) }
        onPositionChanged: function(m) { if (pressed) sl.dragV = valueAt(m.x) }
        onReleased: { sl.committed(sl.dragV); sl.dragV = -1 }
        onCanceled: sl.dragV = -1
      }
    }
    activeFocusOnTab: true
    Keys.onLeftPressed: sl.committed(Math.max(sl.from, sl.value - (sl.to - sl.from) / 24))
    Keys.onRightPressed: sl.committed(Math.min(sl.to, sl.value + (sl.to - sl.from) / 24))
  }
}
