import QtQuick
import Quickshell
import qs.Commons
import "fx/Registry.js" as Registry
import "apps"

// Always loaded (keepLoaded). Owns the one writing SettingsStore and the `omarchy-shell hudfx …`
// commands. The panel and bar widget read the settings file and send their changes here.
Item {
  id: root
  visible: false

  readonly property string pluginId: "io.github.neshath.hudfx"

  SettingsStore { id: store; writer: true }
  ThemePalette { id: themePal }

  // The button effect on outlined buttons inside app windows (found from the pixels round the pointer).
  AppButtons {
    store: store
    palette: themePal
    active: store.loaded && store.enabled && store.appButtons
  }

  function parseBool(v) {
    var s = String(v).toLowerCase().trim()
    if (s === "true" || s === "1" || s === "on" || s === "yes") return true
    if (s === "false" || s === "0" || s === "off" || s === "no") return false
    return null
  }
  function result(ok) { return ok ? "ok" : "invalid" }

  function summon(open) {
    var r = IpcRegistry.call("shell", open ? "summon" : "hide", open ? [root.pluginId, "{}"] : [root.pluginId])
    return open ? (r.ran === true && r.output === "ok" ? "ok" : "unavailable") : "ok"
  }

  function status() {
    var s = store.values()
    s.version = "1.4.0"
    s.activePack = store.activePack
    s.theme = themePal.themeName
    s.effects = Registry.idsInPack(store.pack).length
    return JSON.stringify(s)
  }

  ShellIpc {
    target: "hudfx"

    function toggle(): string { return root.result(store.toggle()) }
    function setEnabled(value: string): string {
      var b = root.parseBool(value); return root.result(b !== null && store.setEnabled(b))
    }
    function open(): string { return root.summon(true) }
    function close(): string { return root.summon(false) }
    function setPack(pack: string): string { return root.result(store.setPack(pack)) }
    function setMode(mode: string): string { return root.result(store.setMode(mode)) }
    function setEffect(id: string): string { return root.result(store.setEffect(id)) }
    function setMix(kind: string, id: string): string { return root.result(store.setMix(kind, id)) }
    function next(): string { return root.result(store.stepEffect(1)) }
    function prev(): string { return root.result(store.stepEffect(-1)) }
    function setIntensity(value: string): string { return root.result(store.setIntensity(parseFloat(value))) }
    function setFps(value: string): string { return root.result(store.setFps(parseInt(value))) }
    function setReduceMotion(value: string): string {
      var b = root.parseBool(value); return root.result(b !== null && store.setReduceMotion(b))
    }
    function toggleFavourite(id: string): string { return root.result(store.toggleFavourite(id)) }
    function setSystemButtons(value: string): string {
      var b = root.parseBool(value); return root.result(b !== null && store.setSystemButtons(b))
    }
    function systemButtons(): string { return root.result(store.setSystemButtons(!store.systemButtons)) }
    function setAppButtons(value: string): string {
      var b = root.parseBool(value); return root.result(b !== null && store.setAppButtons(b))
    }
    function appButtons(): string { return root.result(store.setAppButtons(!store.appButtons)) }
    function setDebugHud(value: string): string {
      var b = root.parseBool(value); return root.result(b !== null && store.setDebugHud(b))
    }
    function status(): string { return root.status() }
  }
}
