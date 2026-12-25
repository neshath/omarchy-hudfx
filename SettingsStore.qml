import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import "fx/Registry.js" as Registry

// Settings in ~/.config/omarchy/hudfx.json, read defensively (clamped numbers, known ids only, a bad
// file never fails). Exactly one store writes: the one in Service.qml (writer: true). Every other store
// (the panel, the bar widget) only reads the file, and its setters go through the service's
// `hudfx` commands, so two stores can never race each other on the file.
Item {
  id: root
  visible: false

  property bool writer: false

  property bool enabled: true
  property string pack: "christmas"        // christmas | classic | seasonal
  property string mode: "mix"              // mix | single
  property string effect: "snow"           // single mode
  property var mix: ({ button: "candy", row: "lights", tile: "snow", art: "sleigh" })
  property real intensity: 1.0             // 0.3 .. 1.5
  property int fps: 60                     // 30 | 60
  property bool reduceMotion: false
  property var favourites: []
  property bool debugHud: false
  property bool systemButtons: true        // the button effect on the shell's own buttons (bar, panels)
  property bool appButtons: true           // the button effect on outlined buttons inside app windows

  property bool loaded: false
  property var recentWrites: []            // our own recent snapshots, so the watcher echo is ignored
  property double lastWriteMs: 0

  readonly property string activePack: Registry.resolvePack(pack)

  function clamp(v, lo, hi) { return Math.max(lo, Math.min(hi, Number(v))) }

  function applyJson(text) {
    if (Date.now() - lastWriteMs > 1500) recentWrites = []
    if (recentWrites.indexOf(text) >= 0 || saveTimer.running) return
    var j
    try { j = JSON.parse(text) } catch (e) { loaded = true; return }
    if (typeof j !== "object" || j === null || Array.isArray(j)) { loaded = true; return }
    if (typeof j.enabled === "boolean") enabled = j.enabled
    if (Registry.packs.indexOf(Registry.normalizePack(j.pack)) >= 0) pack = Registry.normalizePack(j.pack)
    if (j.mode === "mix" || j.mode === "single") mode = j.mode
    if (Registry.has(j.effect)) effect = j.effect
    if (typeof j.mix === "object" && j.mix !== null) {
      var m = {}
      for (var i = 0; i < Registry.kinds.length; i++) {
        var k = Registry.kinds[i]
        m[k] = Registry.has(j.mix[k]) ? j.mix[k] : mix[k]
      }
      mix = m
    }
    if (isFinite(j.intensity)) intensity = clamp(j.intensity, 0.3, 1.5)
    if (isFinite(j.fps)) fps = Number(j.fps) <= 30 ? 30 : 60
    if (typeof j.reduceMotion === "boolean") reduceMotion = j.reduceMotion
    if (Array.isArray(j.favourites)) favourites = j.favourites.filter(function(id) { return Registry.has(id) })
    if (typeof j.debugHud === "boolean") debugHud = j.debugHud
    if (typeof j.systemButtons === "boolean") systemButtons = j.systemButtons
    if (typeof j.appButtons === "boolean") appButtons = j.appButtons
    loaded = true
  }

  function values() {
    return { enabled: enabled, pack: pack, mode: mode, effect: effect,
      mix: { button: mix.button, row: mix.row, tile: mix.tile, art: mix.art },
      intensity: Math.round(intensity * 100) / 100, fps: fps, reduceMotion: reduceMotion,
      favourites: favourites.slice(), debugHud: debugHud, systemButtons: systemButtons, appButtons: appButtons }
  }

  function snapshot() { return JSON.stringify(values(), null, 2) + "\n" }

  function save() { if (writer) saveTimer.restart() }

  // A reader forwards the change to the service; the file watcher then brings the new value back.
  function forward(fn, args) {
    var r = IpcRegistry.call("hudfx", fn, args)
    return r.ran === true && r.output === "ok"
  }

  function setEnabled(v) {
    if (!writer) return forward("setEnabled", [v ? "true" : "false"])
    enabled = !!v; save(); return true
  }
  function toggle() { return setEnabled(!enabled) }
  function setPack(v) {
    v = Registry.normalizePack(v)
    if (Registry.packs.indexOf(v) < 0) return false
    if (!writer) return forward("setPack", [v])
    pack = v; save(); return true
  }
  function setMode(v) {
    if (v !== "mix" && v !== "single") return false
    if (!writer) return forward("setMode", [v])
    mode = v; save(); return true
  }
  function setEffect(id) {
    if (!Registry.has(id)) return false
    if (!writer) return forward("setEffect", [id])
    effect = id; mode = "single"; save(); return true
  }
  function stepEffect(dir) {
    if (!writer) return forward(dir < 0 ? "prev" : "next", [])
    effect = Registry.step(pack, effect, dir); mode = "single"; save(); return true
  }
  function setMix(kind, id) {
    if (Registry.kinds.indexOf(kind) < 0 || !Registry.has(id)) return false
    if (!writer) return forward("setMix", [kind, id])
    var m = values().mix; m[kind] = id; mix = m; save(); return true
  }
  function setIntensity(v) {
    if (!isFinite(v)) return false
    if (!writer) return forward("setIntensity", [String(v)])
    intensity = clamp(v, 0.3, 1.5); save(); return true
  }
  function setFps(v) {
    if (!isFinite(v)) return false
    if (!writer) return forward("setFps", [String(v)])
    fps = Number(v) <= 30 ? 30 : 60; save(); return true
  }
  function setReduceMotion(v) {
    if (!writer) return forward("setReduceMotion", [v ? "true" : "false"])
    reduceMotion = !!v; save(); return true
  }
  function toggleFavourite(id) {
    if (!Registry.has(id)) return false
    if (!writer) return forward("toggleFavourite", [id])
    var f = favourites.slice(), i = f.indexOf(id)
    if (i >= 0) f.splice(i, 1); else f.push(id)
    favourites = f; save(); return true
  }
  function setAppButtons(v) {
    if (!writer) return forward("setAppButtons", [v ? "true" : "false"])
    appButtons = !!v; save(); return true
  }
  function setSystemButtons(v) {
    if (!writer) return forward("setSystemButtons", [v ? "true" : "false"])
    systemButtons = !!v; save(); return true
  }
  function setDebugHud(v) {
    if (!writer) return forward("setDebugHud", [v ? "true" : "false"])
    debugHud = !!v; save(); return true
  }

  Timer {
    id: saveTimer
    interval: 150
    onTriggered: {
      var snap = root.snapshot()
      root.recentWrites = root.recentWrites.concat([snap]).slice(-8)
      root.lastWriteMs = Date.now()
      file.setText(snap)
    }
  }

  FileView {
    id: file
    path: Quickshell.env("HOME") + "/.config/omarchy/hudfx.json"
    watchChanges: true
    printErrors: false
    atomicWrites: true
    onFileChanged: reload()
    onLoaded: root.applyJson(text())
    onLoadFailed: function(error) {
      root.loaded = true
      // Only the writer creates the file, and only when it does not exist yet.
      if (error === FileViewError.FileNotFound) root.save()
    }
  }

  Component.onDestruction: {
    if (saveTimer.running) { saveTimer.stop(); file.setText(root.snapshot()) }
  }
}
