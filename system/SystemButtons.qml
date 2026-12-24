import QtQuick
import Quickshell
import "../fx/Registry.js" as Registry

// HUD FX on the Omarchy shell's own outlined buttons, in every panel and popup the bar opens (for example
// Network's DNS buttons). Rows, sliders, switches, bar icons and other apps are left alone.
// HUD FX runs inside the shell process, so it finds the shell's clickable areas (pointer-hand MouseAreas) in
// each panel window, keeps those drawn with an outline, and attaches a ButtonTracker inside each one. The
// effect is created inside the button while it is hovered or pressed, so it lines up exactly and moves with it.
// Nothing under $OMARCHY_PATH is changed: trackers are added at runtime and removed when switched off.
Item {
  id: root
  visible: false

  property Item from: null                  // an item inside the bar window (the HUD FX bar widget)
  property var exclude: null                // HUD FX's own panel: it already has its own effects
  property var store: null
  property var palette: null
  property bool active: false

  readonly property string effectId: store ? Registry.effectFor(store, "button") : "snow"

  property var tracked: []                  // [{ area, tracker }]
  readonly property int maxNodes: 20000
  readonly property int minSize: 40

  Component { id: trackerComp; ButtonTracker { } }

  function isButtonArea(o) {
    // Small icon buttons (bar icons, workspace numbers) are left alone: only rows, switches and
    // other controls at least 40 px across get the effect.
    return o.cursorShape === Qt.PointingHandCursor && o.visible && o.enabled
      && Math.max(o.width, o.height) >= root.minSize && o.height >= 16
      && o.width <= 900 && o.height <= 240
  }

  property var rejected: []                 // shell areas checked and found without an outline

  function hasOutline(a) {
    var cands = [a, a.parent]
    var kids = a.parent ? a.parent.children : []
    for (var i = 0; i < kids.length; i++) cands.push(kids[i])
    for (var j = 0; j < a.children.length; j++) cands.push(a.children[j])
    for (var k = 0; k < cands.length; k++) {
      var c = cands[k]
      if (!c || c.border === undefined || !c.visible) continue
      if (c.border.width >= 1 && c.border.color.a >= 0.3 && c.opacity > 0.3
          && c.width >= a.width * 0.9 && c.height >= a.height * 0.9) return true
    }
    return false
  }

  function isTracked(a) {
    for (var i = 0; i < tracked.length; i++) if (tracked[i].area === a) return true
    return false
  }

  function topOf(item) {
    var p = item
    while (p && p.parent) p = p.parent
    return p
  }

  function scan() {
    if (!active || !from) return
    var top = topOf(from)
    if (!top) return
    var found = [], depths = [], n = 0
    function walk(it, depth, inPopup) {
      if (!it || depth > 80 || n > root.maxNodes || it === root.exclude) return
      n++
      if (inPopup && it.cursorShape !== undefined && it.pressed !== undefined && root.isButtonArea(it)) { found.push(it); depths.push(depth) }
      var ch = it.children
      for (var i = 0; ch && i < ch.length; i++) walk(ch[i], depth + 1, inPopup)
      // Panel and popup windows live in an item's non-visual data, not in its children.
      var dl = it.data
      for (var j = 0; dl && j < dl.length; j++) {
        var o = dl[j]
        if (!o || o === it || o === root.exclude || typeof o.mapToItem === "function") continue
        var c = o.contentItem
        if (c === undefined || c === null) continue
        // Only panel and popup windows count: the bar strip itself is all small icons.
        if (c.children !== undefined) walk(c, depth + 1, true)
        else if (typeof c.length === "number") for (var k = 0; k < c.length; k++) walk(c[k], depth + 1, true)
      }
    }
    walk(top, 0, false)

    // A clickable area that holds other buttons (a bar module slot around the workspace numbers) is a
    // container, not a button: lighting it would light the whole group.
    var rects = found.map(function(o) { var g = o.mapToItem(null, 0, 0); return { x: g.x, y: g.y, w: o.width, h: o.height, w0: o.Window.window } })
    var buttons = []
    for (var u = 0; u < found.length; u++) {
      var A = rects[u], holder = false
      for (var v = 0; v < found.length && !holder; v++) {
        var B = rects[v]
        if (u === v || A.w0 !== B.w0) continue
        var inside = B.x >= A.x - 0.5 && B.y >= A.y - 0.5 && B.x + B.w <= A.x + A.w + 0.5 && B.y + B.h <= A.y + A.h + 0.5
        if (!inside) continue
        // Same rectangle (a slot wrapped tightly round its button): keep only the innermost one.
        var same = Math.abs(B.w * B.h - A.w * A.h) < 1
        holder = same ? (depths[v] > depths[u] || (depths[v] === depths[u] && v > u)) : B.w * B.h < A.w * A.h
      }
      if (!holder) buttons.push(found[u])
    }
    // Only controls drawn with an outline (a visible border round the whole control) get the effect;
    // plain rows, sliders and faint switches don't. Decide while the pointer is off the control (some
    // rows show a box only on hover) and remember the ones that don't qualify.
    var outlined = []
    for (var w = 0; w < buttons.length; w++) {
      var ba = buttons[w]
      if (root.rejected.indexOf(ba) >= 0) continue
      if (ba.containsMouse) { if (root.isTracked(ba)) outlined.push(ba); continue }
      if (root.hasOutline(ba)) outlined.push(ba)
      else root.rejected.push(ba)
    }
    buttons = outlined
    found = buttons

    rejected = rejected.filter(function(r) { return r !== null && r !== undefined })
    var keep = []
    for (var t = 0; t < tracked.length; t++) {
      var e = tracked[t]
      if (e.tracker && e.area && e.tracker.parent === e.area) keep.push(e)
    }
    for (var f = 0; f < found.length; f++) {
      var a = found[f]
      var known = false
      for (var q = 0; q < keep.length; q++) if (keep[q].area === a) { known = true; break }
      if (known) continue
      var tr = trackerComp.createObject(a, { host: root, area: a })
      if (tr) keep.push({ area: a, tracker: tr })
    }
    tracked = keep
  }

  function clear() {
    for (var i = 0; i < tracked.length; i++) {
      var e = tracked[i]
      if (e.tracker && e.area && e.tracker.parent === e.area) e.tracker.destroy()
    }
    tracked = []
    rejected = []
  }

  onActiveChanged: active ? scan() : clear()
  Component.onDestruction: { scanTimer.stop(); clear() }

  // New panels and rows appear as they open, so look again now and then (a walk is ~1 ms).
  Timer {
    id: scanTimer
    interval: 800
    repeat: true
    running: root.active && root.from !== null
    triggeredOnStart: true
    onTriggered: root.scan()
  }
}
