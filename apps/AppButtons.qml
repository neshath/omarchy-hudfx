import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../fx/Registry.js" as Registry
import "../fx"

// HUD FX on outlined buttons inside app windows (Superwhisper Settings, browsers, any app).
//
// Wayland doesn't let the shell draw inside another app's window, so hudfx-apps.py finds the outlined box
// under the pointer by looking at the pixels around it (captured in memory only) and reports the area
// inside the outline. This fills exactly that area with the active button effect from a click-through
// overlay, blended additively so the app's own label stays readable. Clicks come from a non-consuming
// Hyprland bind the helper adds at runtime and disables on exit. Terminals, fullscreen windows and the
// shell's own panels are left alone.
Item {
  id: root
  visible: false

  property var store: null                  // SettingsStore
  property var palette: null                // ThemePalette
  property bool active: false

  readonly property string scriptPath: Qt.resolvedUrl("hudfx-apps.py").toString().replace(/^file:\/\//, "")
  readonly property string effectId: store ? Registry.effectFor(store, "button") : "snow"

  // Current box (inside the outline) in global logical coordinates.
  property bool boxed: false
  property real rx: 0
  property real ry: 0
  property real rw: 60
  property real rh: 24
  property real rr: 0
  property bool light: false                // the box is light inside: draw the effect as ink, not light
  property real curX: -1
  property real curY: -1
  property int generation: 0
  readonly property bool showing: boxed || fadeTimer.running

  signal boxEntered(real x, real y)
  signal pointerMoved(real x, real y)
  signal pressed()
  signal released()
  signal boxLeft()

  function handle(line) {
    var p = String(line).trim().split(" ")
    switch (p[0]) {
    case "B":
      if (p.length < 6) return
      fadeTimer.stop()
      rx = Number(p[1]); ry = Number(p[2]); rw = Math.max(6, Number(p[3])); rh = Math.max(6, Number(p[4])); rr = Number(p[5]); light = p[6] === "1"
      boxed = true
      generation++
      boxEntered(curX >= 0 ? curX : rx + rw / 2, curY >= 0 ? curY : ry + rh / 2)
      break
    case "N":
      if (boxed) { boxed = false; boxLeft() }
      break
    case "M":
      curX = Number(p[1]); curY = Number(p[2])
      if (boxed) pointerMoved(curX, curY)
      break
    case "D":
      if (boxed) pressed()
      break
    case "U":
      released()
      break
    }
  }

  // Keeps the surface alive while its reveal fades out after the pointer leaves.
  Timer { id: fadeTimer; interval: 1400 }
  onBoxLeft: fadeTimer.restart()

  // ---- helper process -------------------------------------------------------------------------
  property int restarts: 0
  function syncProcess() {
    restartTimer.stop()
    restarts = 0
    if (!active && boxed) { boxed = false; boxLeft() }
    proc.running = active
  }
  onActiveChanged: syncProcess()
  Component.onCompleted: syncProcess()
  Component.onDestruction: { restartTimer.stop(); proc.running = false }

  Process {
    id: proc
    command: ["python3", "-u", root.scriptPath]
    stdout: SplitParser { onRead: function(line) { if (root.active) root.handle(line) } }
    onRunningChanged: if (!running && root.active && root.restarts < 5) restartTimer.start()
  }
  Timer {
    id: restartTimer
    interval: 2000 * (root.restarts + 1)
    onTriggered: { root.restarts++; proc.running = root.active }
  }

  // ---- one click-through overlay per monitor ---------------------------------------------------
  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: win
      required property var modelData
      readonly property real ox: modelData.x
      readonly property real oy: modelData.y
      readonly property bool owns: root.showing
        && root.rx + root.rw / 2 >= ox && root.rx + root.rw / 2 < ox + width
        && root.ry + root.rh / 2 >= oy && root.ry + root.rh / 2 < oy + height

      screen: modelData
      visible: root.active
      color: "transparent"
      anchors { top: true; bottom: true; left: true; right: true }
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      WlrLayershell.namespace: "hudfx-apps"
      mask: Region {}

      readonly property int pad: 8

      Item {
        id: holder
        x: root.rx - win.ox - win.pad
        y: root.ry - win.oy - win.pad
        width: root.rw + win.pad * 2
        height: root.rh + win.pad * 2
        visible: win.owns
        layer.enabled: visible
        layer.effect: ShaderEffect {
          property real keep: 0.18
          property real gain: 0.95
          property real ink: root.light ? 1 : 0
          fragmentShader: Qt.resolvedUrl("../fx/shaders/overlay_app.frag.qsb")
        }

        FxSurface {
          id: fxs
          x: win.pad; y: win.pad
          width: root.rw; height: root.rh
          effect: root.effectId
          kind: "button"
          holdToAct: false
          brackets: true
          bracketOut: -2
          radius: Math.min(root.rr, height / 2)
          label: "apps/" + root.generation
          palette: root.palette
          intensity: root.store ? root.store.intensity : 1
          reduceMotion: root.store ? root.store.reduceMotion : false
          fps: root.store ? root.store.fps : 60
          running: root.active && win.owns
          interactive: false
        }
      }

      Connections {
        target: root
        function onBoxEntered(x, y) {
          if (!win.owns) return
          fxs.resetState()
          fxs.pointerEnter(x - root.rx, y - root.ry)
        }
        function onPointerMoved(x, y) { if (win.owns) fxs.pointerMove(x - root.rx, y - root.ry) }
        function onPressed() { if (win.owns) fxs.pointerPress() }
        function onReleased() { if (win.owns && fxs.down) fxs.pointerRelease() }
        function onBoxLeft() { if (fxs.down) fxs.pointerRelease(); fxs.pointerLeave() }
      }
    }
  }
}
