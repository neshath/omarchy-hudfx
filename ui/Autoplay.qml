import QtQuick

// Drives FxSurfaces with a scripted pointer (the reference demo's timeline idea): move in, hover, click,
// hold, leave. Used by the studio (key D) so every effect can be shown without a real mouse.
// Steps: { s: surface, t: "move", from: [fx, fy], to: [fx, fy], d } (fractions of the surface size;
//        outside 0..1 means outside), { s, t: "down" }, { s, t: "up" }, { t: "wait", d }.
Item {
  id: ap
  visible: false
  property var steps: []
  property int index: -1
  property double t0: 0
  readonly property bool playing: index >= 0

  signal finished()

  function play(list) { steps = list; index = 0; t0 = Date.now(); timer.start() }
  function stop() {
    timer.stop()
    // (a target may be gone by now, e.g. the cards of a tab that was switched away from)
    for (var i = 0; i < steps.length; i++) {
      var s = steps[i].s
      if (s && typeof s.pointerRelease === "function") { s.pointerRelease(); s.pointerMove(-1e4, -1e4) }
    }
    steps = []
    index = -1
  }

  Timer {
    id: timer
    interval: 16
    repeat: true
    onTriggered: {
      for (var guard = 0; guard < 20 && ap.index >= 0; guard++) {
        var st = ap.steps[ap.index]
        if (!st) { ap.index = -1; stop(); ap.finished(); return }
        var u = (Date.now() - ap.t0) / 1000
        var next = false
        if (st.t === "wait") next = u >= st.d
        else if (st.t === "down") { st.s.pointerPress(); next = true }
        else if (st.t === "up") { st.s.pointerRelease(); next = true }
        else if (st.t === "call") { st.f(); next = true }
        else if (st.t === "move") {
          var k = Math.min(1, u / st.d), e = k < 0.5 ? 4 * k * k * k : 1 - Math.pow(-2 * k + 2, 3) / 2
          var fx = st.from[0] + (st.to[0] - st.from[0]) * e, fy = st.from[1] + (st.to[1] - st.from[1]) * e
          st.s.pointerMove(fx * st.s.width, fy * st.s.height)
          next = k >= 1
        }
        if (!next) return
        ap.index++; ap.t0 = Date.now()
      }
    }
  }
}
