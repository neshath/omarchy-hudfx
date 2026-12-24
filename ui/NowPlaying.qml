import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.Commons

// Now Playing (MPRIS). Every part is an FxSurface control: the art area is an ambient sky (Santa
// Sleigh in the Christmas pack), the track line, the seek bar, and previous / play-pause / next.
// With no player it shows a calm empty state and the transport is disabled.
Item {
  id: np
  property var hud: null
  property bool live: true
  property string artEffect: "sleigh"
  property string rowEffect: "lights"
  property string buttonEffect: "candy"
  property color fg: Commons.Color.popups.text

  implicitHeight: Style.space(112)

  readonly property var players: Mpris.players ? Mpris.players.values : []
  readonly property var player: {
    var list = players, best = null
    for (var i = 0; i < list.length; i++) {
      var p = list[i]
      if (!p) continue
      if (p.isPlaying) return p
      if (!best && (p.trackTitle || p.canPlay)) best = p
    }
    return best
  }
  readonly property bool has: player !== null && !!(player.trackTitle || player.trackArtist)
  readonly property real len: has && player.lengthSupported ? player.length : 0
  property real pos: 0

  function fmt(s) {
    s = Math.max(0, Math.floor(s))
    var h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60, x = s % 60
    return (h > 0 ? h + ":" + (m < 10 ? "0" : "") : "") + m + ":" + (x < 10 ? "0" : "") + x
  }
  function up(str) { return String(str || "").toUpperCase() }

  // MPRIS doesn't push position; poll it while the panel shows a playing track.
  Timer {
    interval: 500; repeat: true; triggeredOnStart: true
    running: np.live && np.has && np.hud && np.hud.running
    onTriggered: { if (np.player && np.player.positionSupported) np.pos = np.player.position }
  }

  HudControl {
    id: art
    objectName: "np-art"
    width: Style.space(112); height: width
    hud: np.hud; live: np.live
    kind: "art"; effect: np.artEffect; ambient: true
    seedLabel: "art"
    activeFocusOnTab: false
    Text {
      anchors { left: parent.left; bottom: parent.bottom; margins: Style.space(8) }
      visible: !np.has
      text: "♪"
      color: Qt.alpha(np.fg, 0.35)
      font.family: Style.font.family; font.pixelSize: Style.font.title
    }
  }

  HudControl {
    id: track
    objectName: "np-track showcase"
    anchors { left: art.right; leftMargin: Style.space(12); right: parent.right; top: parent.top }
    height: Style.space(44)
    hud: np.hud; live: np.live
    kind: "row"; effect: np.rowEffect
    seedLabel: np.has ? np.player.trackTitle : "idle"
    onActivated: function(how) { if (np.has && np.player.canRaise) np.player.raise() }
    Column {
      anchors { left: parent.left; leftMargin: Style.space(12); right: parent.right; rightMargin: Style.space(12); verticalCenter: parent.verticalCenter }
      spacing: Style.space(4)
      Text {
        width: parent.width; elide: Text.ElideRight
        text: track.surface.text((np.has && np.player.isPlaying ? "▶  " : "") + (np.has ? np.up(np.player.trackTitle) : "NOTHING PLAYING"), 0)
        color: track.surface.ink(np.fg)
        font.family: Style.font.family; font.pixelSize: Style.font.caption + 1; font.letterSpacing: 2; font.bold: true
      }
      Text {
        width: parent.width; elide: Text.ElideRight
        text: track.surface.text(np.has ? np.up(np.player.trackArtist || np.player.identity) : "NO PLAYER RUNNING", 1)
        color: track.surface.ink(Qt.alpha(np.fg, 0.55))
        font.family: Style.font.family; font.pixelSize: Style.font.caption; font.letterSpacing: 2
      }
    }
  }

  HudControl {
    id: seek
    objectName: "np-seek"
    anchors { left: track.left; right: parent.right; top: track.bottom; topMargin: Style.space(8) }
    height: Style.space(22)
    hud: np.hud; live: np.live
    kind: "row"; effect: np.rowEffect
    seedLabel: "seek"
    enabled: np.has && np.len > 0
    onActivated: function(how) {
      if (np.player && np.player.canSeek && np.len > 0) {
        var f = Math.max(0, Math.min(1, seek.surface.cursorX / seek.width))
        np.player.position = f * np.len; np.pos = f * np.len
      }
    }
    Rectangle {
      id: fill
      anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 1 }
      width: np.len > 0 ? (seek.width - 2) * Math.min(1, np.pos / np.len) : 0
      radius: seek.radius
      color: Qt.alpha(seek.pal ? seek.pal.acc : np.fg, 0.16)
    }
    Rectangle {
      anchors { left: fill.left; bottom: fill.bottom }
      width: fill.width; height: 2
      color: seek.pal ? seek.pal.acc : np.fg
    }
    Text {
      anchors { left: parent.left; leftMargin: Style.space(8); verticalCenter: parent.verticalCenter }
      text: np.has ? np.fmt(np.pos) : "–:––"
      color: seek.surface.ink(Qt.alpha(np.fg, 0.7))
      font.family: Style.font.family; font.pixelSize: Style.font.caption - 1; font.letterSpacing: 1.5
    }
    Text {
      anchors { right: parent.right; rightMargin: Style.space(8); verticalCenter: parent.verticalCenter }
      text: np.len > 0 ? np.fmt(np.len) : "–:––"
      color: seek.surface.ink(Qt.alpha(np.fg, 0.7))
      font.family: Style.font.family; font.pixelSize: Style.font.caption - 1; font.letterSpacing: 1.5
    }
  }

  Row {
    anchors { left: track.left; top: seek.bottom; topMargin: Style.space(8) }
    spacing: Style.space(8)
    HudButton {
      hud: np.hud; live: np.live; effect: np.buttonEffect
      objectName: "np-prev"
      text: "⏮  PREV"
      enabled: np.has && np.player.canGoPrevious
      onActivated: np.player.previous()
    }
    HudButton {
      hud: np.hud; live: np.live; effect: np.buttonEffect
      objectName: "np-play showcase"
      text: np.has && np.player.isPlaying ? "⏸  PAUSE" : "▶  PLAY"
      enabled: np.has && np.player.canTogglePlaying
      onActivated: np.player.togglePlaying()
    }
    HudButton {
      hud: np.hud; live: np.live; effect: np.buttonEffect
      objectName: "np-next"
      text: "NEXT  ⏭"
      enabled: np.has && np.player.canGoNext
      onActivated: np.player.next()
    }
  }
}
