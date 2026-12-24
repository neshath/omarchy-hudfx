import QtQuick
import ".."

// Reduced motion, and the stand-in for effects not ported yet: the reveal becomes a static accent
// tint, clicks and holds become opacity pulses. No particles, no movement.
FxEffect {
  id: fx
  property real pulse: 0
  busy: pulse > 0.001

  function frame(dt) {
    if (newClicks().length) pulse = 1
    pulse = Math.max(0, pulse - dt * 3)
  }
  function reset() { pulse = 0 }

  Rectangle {
    anchors.fill: parent
    color: fx.palette ? fx.palette.acc : "#7aa2f7"
    opacity: (0.14 * (fx.surface ? fx.surface.reveal : 0) + 0.22 * fx.pulse) * fx.intensity
  }
  Rectangle {
    anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
    width: parent.width * (fx.surface ? fx.surface.hold : 0)
    color: fx.palette ? fx.palette.acc : "#7aa2f7"
    opacity: 0.35
  }
}
