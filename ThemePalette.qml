import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons

// The active Omarchy theme's colors.toml as named tokens (the reference palette P, docs/02), with a
// fallback to Commons.Color per token. Follows theme switches live.
Item {
  id: root
  visible: false

  // Literal defaults (Tokyo Night) so nothing reads an unset colour while the file loads.
  property color bg: "#1a1b26"
  property color bg2: "#16161e"
  property color bg3: "#0f0f14"
  property color bgL: "#24283b"
  property color fg: "#c0caf5"
  property color fg2: "#a9b1d6"
  property color mut: "#565f89"
  property color muted: "#565f89"
  property color acc: "#7aa2f7"
  property color sel: "#283457"
  property color red: "#f7768e"
  property color yel: "#e0af68"
  property color ora: "#ff9e64"
  property color grn: "#9ece6a"
  property color cyn: "#7dcfff"
  property color blu: "#7aa2f7"
  property color mag: "#bb9af7"
  property color byel: "#e0af68"
  property color bmag: "#bb9af7"
  property color bcyn: "#7dcfff"
  property bool dark: true
  property string themeName: ""

  // Reference key -> [colors.toml token, fallback token...]; the last entry may be a Commons.Color key.
  readonly property var map: ({
    bg: ["background"], bg2: ["dark_background", "background"], bg3: ["darker_background", "background"],
    bgL: ["lighter_background", "selection"], fg: ["bright_foreground", "foreground"],
    fg2: ["foreground"], mut: ["dark_foreground", "muted"], muted: ["muted", "dark_foreground"],
    acc: ["accent"], sel: ["selection", "lighter_background"], red: ["red"], yel: ["yellow"],
    ora: ["orange", "bright_red", "red"], grn: ["green"], cyn: ["cyan"], blu: ["blue"], mag: ["magenta"],
    byel: ["bright_yellow", "yellow"], bmag: ["bright_magenta", "magenta"], bcyn: ["bright_cyan", "cyan"]
  })

  function fallback(key) {
    var c = Commons.Color
    switch (key) {
    case "bg": case "bg2": case "bg3": return c.background
    case "fg": case "fg2": return c.foreground
    case "mut": case "muted": case "bgL": case "sel": return Qt.alpha(c.foreground, 0.45)
    default: return c.accent
    }
  }

  function luminance(col) { return 0.2126 * col.r + 0.7152 * col.g + 0.0722 * col.b }

  function apply(text) {
    var tokens = {}
    var mode = ""
    var lines = String(text).split("\n")
    for (var i = 0; i < lines.length; i++) {
      var m = /^\s*([A-Za-z0-9_]+)\s*=\s*["']?(#[0-9a-fA-F]{6,8})["']?/.exec(lines[i])
      if (m) tokens[m[1]] = m[2]
      var md = /^\s*mode\s*=\s*["']?(dark|light)["']?/.exec(lines[i])
      if (md) mode = md[1]
    }
    for (var key in map) {
      var chain = map[key], value = null
      for (var j = 0; j < chain.length && !value; j++) value = tokens[chain[j]] || null
      root[key] = value ? value : fallback(key)
    }
    dark = mode ? mode === "dark" : luminance(bg) < 0.5
  }

  // Colours as an array for shader uniforms / Canvas, in a fixed order.
  readonly property var list: [acc, red, yel, grn, cyn, blu, mag, ora]

  FileView {
    id: colorsFile
    path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme/colors.toml"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.apply(text())
    onLoadFailed: root.apply("")
  }

  // A theme switch replaces the theme directory; re-read when the shell's colours or theme name change.
  Connections {
    target: Commons.Color
    function onAccentChanged() { colorsFile.reload() }
    function onBackgroundChanged() { colorsFile.reload() }
  }

  FileView {
    id: nameFile
    path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme.name"
    watchChanges: true
    printErrors: false
    onFileChanged: { reload(); colorsFile.reload() }
    onLoaded: { root.themeName = String(text()).trim(); colorsFile.reload() }
  }
}
