import QtQuick

// Base type for every effect. FxSurface loads one per control and calls frame(dt) on each clock tick.
Item {
  id: fx
  property Item surface: null

  readonly property var palette: surface ? surface.palette : null
  readonly property real intensity: surface ? surface.intensity : 1
  readonly property bool reduceMotion: surface ? surface.reduceMotion : false

  // Keep the surface clock running after the hover ends (particles alive, decays in flight).
  property bool busy: false

  // Look hooks read by the surface.
  property color bracketColor: palette ? palette.acc : "#ffffff"
  property color labelColor: "#ffffff"      // label ink while revealed
  property real labelMix: 0                 // 0 = the control's own label colour
  property real halo: 0                     // 0..1 text halo strength
  property color haloColor: "#000000"

  // Optional part drawn above the label. FxSurface instantiates it in its own over-layer Loader, so
  // every item is owned by its visual parent (cross-parented items can crash Qt Quick at teardown).
  property Component overComponent: null

  property int seenClick: 0

  function frame(dt) {}
  function reset() {}

  // Click events this effect has not consumed yet.
  function newClicks() {
    var out = []
    if (!surface) return out
    var cs = surface.clicks
    for (var i = 0; i < cs.length; i++) if (cs[i].id > seenClick) out.push(cs[i])
    if (out.length) seenClick = out[out.length - 1].id
    return out
  }

  function hex(c, a) { return Qt.rgba(c.r, c.g, c.b, a === undefined ? c.a : a) }
}
