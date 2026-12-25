import QtQuick
import QtQuick.Effects
import "Interaction.js" as Ix
import "Registry.js" as Registry

// FxSurface: the reusable interaction-effect container. Put a control's label/icons inside it as
// children; the effect draws behind them (and, when it needs to, above them), clipped to `radius`.
//
// Layers, bottom to top: effect (under) → label content (with optional halo) → effect (over) →
// corner brackets (outside the rect). One FrameAnimation drives it, and only while something moves:
// hovered, revealing, holding, clicks alive, an effect still busy, or `ambient`. Idle means 0 fps.
Item {
  id: surface

  // ---- configuration -------------------------------------------------------------------------
  property string effect: "snow"            // Registry id
  property string kind: "button"            // button | row | tile | art
  property bool holdToAct: false
  property real holdDuration: Registry.holdFor(effect)
  property bool ambient: false              // stay revealed (album art)
  property real radius: 0
  property real intensity: 1.0
  property var palette: null                // ThemePalette
  property bool reduceMotion: false
  property bool running: true               // the host's gate: panel visible, effects on
  property int fps: 60                      // 30 | 60 cap
  property string label: ""                 // seeds the randomness and the scramble
  property bool brackets: true
  property real bracketOut: 5            // how far the corner brackets sit outside the rect (negative = inside)
  property bool interactive: true

  default property alias content: contentLayer.data
  readonly property alias contentItem: contentLayer
  readonly property Item effectItem: fxLoader.item

  // ---- state (read by effects; written only here) ---------------------------------------------
  property real reveal: 0
  property real entryX: width / 2
  property real entryY: height / 2
  property string entryEdge: "l"
  property string exitEdge: "l"
  // reveal-radius normaliser: from the entry point to the farthest corner (set again on every pointer
  // entry; this default covers ambient surfaces that are revealed without one)
  property real m: Math.max(1, Ix.maxCornerDistance(entryX, entryY, width, height))
  property real hold: 0
  property bool holding: false
  property real holdDone: -9
  property var clicks: []                   // [{ id, x, y, t }], newest last, at most 3 s old
  property int clickSeq: 0
  property real cursorX: -1
  property real cursorY: -1
  property bool inside: false
  property bool down: false
  property real velX: 0
  property real velY: 0
  property real speed: 0
  property real time: 0
  property real enterTime: -9
  property real scrambleTime: -9
  property real fpsNow: 0
  readonly property int seed: Ix.seedOf(label + "/" + kind) % 100000

  readonly property bool scrambling: !reduceMotion && time - scrambleTime < 0.4
  readonly property bool active: running && visible && (inside || holding || reveal > 0.001 || hold > 0
    || scrambling || ambient || (fxLoader.item !== null && fxLoader.item.busy === true))

  signal activated(string how)              // "click" | "hold"
  signal holdCancelled()

  // ---- helpers for hosts ----------------------------------------------------------------------
  // Label text with the hover / activation scramble applied.
  function text(str, index) {
    if (!scrambling) return str
    return Ix.scramble(str, (time - scrambleTime) / 0.38, Registry.glyphsFor(effect), seed + (index || 0) * 13, time)
  }
  // The label colour: the effect may pull it toward its own ink while revealed.
  function ink(base) {
    var fx = fxLoader.item
    if (!fx || fx.labelMix <= 0.001) return base
    var a = Math.min(1, fx.labelMix)
    return Qt.rgba(base.r + (fx.labelColor.r - base.r) * a, base.g + (fx.labelColor.g - base.g) * a,
                   base.b + (fx.labelColor.b - base.b) * a, base.a + (fx.labelColor.a - base.a) * a)
  }

  // ---- input (real pointer, or simulated by the studio autoplay) --------------------------------
  function pointerMove(x, y) {
    var nowInside = x >= 0 && y >= 0 && x <= width && y <= height
    cursorX = x; cursorY = y
    if (nowInside && !inside) pointerEnter(x, y)
    else if (!nowInside && inside) pointerLeave()
  }
  function pointerEnter(x, y) {
    cursorX = x; cursorY = y
    entryX = Ix.clamp(x, 0, width); entryY = Ix.clamp(y, 0, height)
    entryEdge = Ix.nearestEdge(entryX, entryY, width, height)
    m = Ix.maxCornerDistance(entryX, entryY, width, height)
    enterTime = time; scrambleTime = time
    inside = true
  }
  function pointerLeave() {
    if (reveal > 0.85) exitEdge = Ix.nearestEdge(Ix.clamp(cursorX, 0, width), Ix.clamp(cursorY, 0, height), width, height)
    inside = false
    if (holding) { holding = false; holdCancelled() }
  }
  function pointerPress() {
    if (!inside) return
    down = true
    clickSeq++
    var fresh = clicks.filter(function(c) { return time - c.t <= Ix.CLICK_LIFE })
    clicks = fresh.concat([{ id: clickSeq, x: cursorX, y: cursorY, t: time }])
    if (holdToAct) holding = true
  }
  function pointerRelease() {
    if (!down) return
    down = false
    if (holdToAct) { if (holding) { holding = false; holdCancelled() } return }
    if (inside) { scrambleTime = time; activated("click") }
  }
  function resetState() {
    reveal = 0; hold = 0; holding = false; down = false; inside = false; clicks = []; scrambleTime = -9
    velX = 0; velY = 0; speed = 0; fpsNow = 0
    if (fxLoader.item && fxLoader.item.reset) fxLoader.item.reset()
  }
  onRunningChanged: { if (!running) resetState(); loadEffect() }

  // ---- clock --------------------------------------------------------------------------------
  property real _acc: 0
  property real _since: 0
  property real _fpsAcc: 0
  property int _fpsFrames: 0
  property real _px: -1
  property real _py: -1
  property var _holdState: ({ hold: 0, holding: false, done: -9 })

  // The fps cap keeps the remainder (a budget, not a reset), so a 75 Hz display still gets 60 / 30
  // updates a second instead of every 2nd / 3rd frame. `dt` is the real time since the last update.
  function tick(frameDt) {
    var step = 1 / fps
    _acc += frameDt; _since += frameDt
    if (_acc < step * 0.92) return
    _acc = Math.min(_acc - step, step)
    if (_acc < 0) _acc = 0
    var dt = Math.min(_since, 0.05)          // clamp long stalls, as the reference does
    _since = 0
    time += dt

    // Velocity only from moves inside the control: an enter / leave jump is not motion.
    if (inside && _px >= 0) { velX = (cursorX - _px) / dt; velY = (cursorY - _py) / dt; speed = Math.min(4000, Math.hypot(velX, velY)) }
    else if (!inside) { velX *= 0.8; velY *= 0.8; speed *= 0.8 }
    if (inside) { _px = cursorX; _py = cursorY } else _px = -1

    reveal = Ix.easeReveal(reveal, (inside || ambient) ? 1 : 0, dt)

    var hs = _holdState
    hs.hold = hold; hs.holding = holding; hs.done = holdDone
    if (Ix.stepHold(hs, dt, time, holdDuration) === "fired") { scrambleTime = time; activated("hold") }
    hold = hs.hold; holding = hs.holding; holdDone = hs.done

    if (clicks.length && time - clicks[0].t > Ix.CLICK_LIFE)
      clicks = clicks.filter(function(c) { return time - c.t <= Ix.CLICK_LIFE })

    if (fxLoader.item && fxLoader.item.frame) fxLoader.item.frame(dt)

    _fpsAcc += dt; _fpsFrames++
    if (_fpsAcc >= 0.5) { fpsNow = Math.round(_fpsFrames / _fpsAcc); _fpsAcc = 0; _fpsFrames = 0 }
  }

  onActiveChanged: if (!active) { fpsNow = 0; _fpsAcc = 0; _fpsFrames = 0; _acc = 0; _since = 0; _px = -1 }

  FrameAnimation {
    running: surface.active
    onTriggered: surface.tick(frameTime)
  }

  // ---- layers -------------------------------------------------------------------------------
  Item {
    id: fxRoot
    anchors.fill: parent
    clip: true
    // Rounded corners: mask the whole stack while an effect is visible (rect clip is enough at radius 0).
    layer.enabled: surface.radius > 0 && (surface.reveal > 0.001 || surface.hold > 0 || surface.active)
    layer.effect: MultiEffect {
      maskEnabled: true
      maskSource: roundMask
      maskThresholdMin: 0.5
      maskSpreadAtMin: 1.0
    }

    Item {
      id: underLayer
      anchors.fill: parent
      Loader {
        id: fxLoader
        anchors.fill: parent
      }
    }

    Item {
      id: contentLayer
      anchors.fill: parent
      readonly property real halo: fxLoader.item ? fxLoader.item.halo : 0
      layer.enabled: halo > 0.01
      layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: fxLoader.item ? fxLoader.item.haloColor : "black"
        shadowOpacity: Math.min(1, contentLayer.halo)
        shadowBlur: 0.55
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 1
        autoPaddingEnabled: true
      }
    }

    Item {
      id: overLayer
      anchors.fill: parent
      Loader {
        id: overLoader
        anchors.fill: parent
        // set by loadEffect / unloadEffect (an imperative null would break a binding here)
      }
    }
  }

  Rectangle {
    id: roundMask
    anchors.fill: parent
    radius: surface.radius
    visible: false
    layer.enabled: surface.radius > 0
    color: "black"
  }

  // Effects exist only while the host runs them (the panel is open). Before an effect is replaced or
  // unloaded its texture links are cut (FxEffect.teardown): feedback loops and ShaderEffectSources
  // that reference each other otherwise corrupt Qt Quick's window refcounts when items are destroyed.
  function unloadEffect() {
    overLoader.sourceComponent = null
    if (fxLoader.item && fxLoader.item.teardown) fxLoader.item.teardown()
    fxLoader.source = ""
  }
  function loadEffect() {
    unloadEffect()
    if (!surface.running) return
    var file = surface.reduceMotion ? "effects/PlaceholderEffect.qml" : Registry.fileFor(surface.effect)
    fxLoader.setSource(Qt.resolvedUrl(file), { surface: surface })
    if (fxLoader.item && fxLoader.item.overComponent) overLoader.sourceComponent = fxLoader.item.overComponent
  }
  onEffectChanged: loadEffect()
  Component.onDestruction: unloadEffect()
  onReduceMotionChanged: loadEffect()
  Component.onCompleted: loadEffect()

  // ---- corner brackets: 7 px ticks, 5 px outside, sliding in with the reveal -------------------
  Repeater {
    model: surface.brackets ? 4 : 0
    Item {
      required property int index
      readonly property int sx: (index % 2) ? 1 : -1
      readonly property int sy: index < 2 ? -1 : 1
      readonly property real b: Math.max(surface.reveal, surface.hold > 0 ? 1 : 0)
      readonly property color tone: fxLoader.item ? fxLoader.item.bracketColor : "white"
      width: 7; height: 7
      opacity: b
      visible: b > 0.002
      x: (sx < 0 ? -surface.bracketOut : surface.width - 7 + surface.bracketOut) + sx * (1 - b) * 5
      y: (sy < 0 ? -surface.bracketOut : surface.height - 7 + surface.bracketOut) + sy * (1 - b) * 5
      Rectangle { width: 7; height: 1; color: parent.tone; y: parent.sy < 0 ? 0 : 6 }
      Rectangle { width: 1; height: 7; color: parent.tone; x: parent.sx < 0 ? 0 : 6 }
    }
  }

  MouseArea {
    anchors.fill: parent
    enabled: surface.interactive
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton
    cursorShape: Qt.PointingHandCursor
    onEntered: surface.pointerEnter(mouseX, mouseY)
    onExited: surface.pointerLeave()
    onPositionChanged: function(mouse) { surface.cursorX = mouse.x; surface.cursorY = mouse.y }
    onPressed: surface.pointerPress()
    onReleased: function(mouse) {
      surface.cursorX = mouse.x; surface.cursorY = mouse.y
      surface.inside = mouse.x >= 0 && mouse.y >= 0 && mouse.x <= width && mouse.y <= height
      surface.pointerRelease()
    }
    onCanceled: { surface.down = false; if (surface.holding) { surface.holding = false; surface.holdCancelled() } }
  }
}
