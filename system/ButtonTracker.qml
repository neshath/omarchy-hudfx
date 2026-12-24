import QtQuick
import qs.Commons
import "../fx"

// Rides inside one of the shell's clickable areas (a MouseArea). It only listens to hover (a passive
// HoverHandler) and to the area's own `pressed`, so clicks still go to the shell exactly as before.
// The effect is created while the button is hovered or pressed and dropped once it has faded out.
Item {
  id: t
  property var host: null                   // SystemButtons
  property Item area: null                  // the shell MouseArea this sits in

  anchors.fill: parent
  z: 1000

  readonly property bool hovered: hover.hovered
  readonly property bool pressed: area ? area.pressed === true : false
  readonly property bool wanted: host !== null && host.active && (hovered || pressed || fade.running)

  // Corner radius of the button's own background, when it has one.
  readonly property real radius: {
    var p = area ? area.parent : null
    var r = p && p.radius !== undefined ? Number(p.radius) : (Style.cornerRadius > 0 ? 4 : 0)
    return Math.max(0, Math.min(isFinite(r) ? r : 0, height / 2))
  }

  HoverHandler { id: hover }

  Timer { id: fade; interval: 1400 }

  function fx() { return loader.item ? loader.item.surface : null }
  function pos() { return hover.point.position }

  onHoveredChanged: {
    var s = fx()
    if (hovered) {
      fade.stop()
      if (s) { var p = pos(); s.pointerEnter(p.x, p.y) }
    } else {
      if (s) { if (s.down) s.pointerRelease(); s.pointerLeave() }
      fade.restart()
    }
  }
  onPressedChanged: {
    var s = fx()
    if (!s) return
    if (pressed) { if (!s.inside) { var p = pos(); s.pointerEnter(p.x, p.y) } s.pointerPress() }
    else s.pointerRelease()
  }
  Connections {
    target: hover
    function onPointChanged() { var s = t.fx(); if (s && t.hovered) { var p = t.pos(); s.pointerMove(p.x, p.y) } }
  }

  // The layer reaches 8 px past the control so the corner brackets have room while they slide in.
  readonly property int pad: 8

  Loader {
    id: loader
    anchors.fill: parent
    anchors.margins: -t.pad
    active: t.wanted
    sourceComponent: Item {
      readonly property alias surface: fxs
      // Additive: the effect's light goes on top of the button, so its own icon and label stay readable.
      layer.enabled: true
      layer.effect: ShaderEffect {
        property real keep: 0.18
        property real gain: 0.95
        fragmentShader: Qt.resolvedUrl("../fx/shaders/overlay_add.frag.qsb")
      }
      FxSurface {
        id: fxs
        anchors.fill: parent
        anchors.margins: t.pad
        effect: t.host ? t.host.effectId : "snow"
        kind: "button"
        holdToAct: false
        brackets: true
        bracketOut: -2                  // just inside the corners: panels clip anything outside their rows
        radius: t.radius
        label: "system"
        palette: t.host ? t.host.palette : null
        intensity: t.host && t.host.store ? t.host.store.intensity : 1
        reduceMotion: t.host && t.host.store ? t.host.store.reduceMotion : false
        fps: t.host && t.host.store ? t.host.store.fps : 60
        running: true
        interactive: false
      }
    }
    onLoaded: {
      var s = t.fx()
      if (!s) return
      var p = t.pos()
      if (t.hovered || t.pressed) s.pointerEnter(p.x, p.y)
      if (t.pressed) s.pointerPress()
    }
  }
}
