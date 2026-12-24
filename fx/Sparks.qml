import QtQuick
import QtQuick.Particles

// Shared burst particles (the reference's xParts / xBurst in fx3.js): glowing stars, confetti and dots
// with gravity, on Qt Quick particles (GPU). burst() splits the count across up to four colours.
Item {
  id: sparks
  anchors.fill: parent
  property real gravity: 160
  property bool running: true
  readonly property bool alive: !system.empty

  readonly property var kinds: ["star", "conf", "dot"]
  property var colours: ({ star: ["#ffffff", "#ffffff", "#ffffff", "#ffffff"],
                           conf: ["#ffffff", "#ffffff", "#ffffff", "#ffffff"],
                           dot:  ["#ffffff", "#ffffff", "#ffffff", "#ffffff"] })
  property real speed: 90
  property real up: 40
  property real life: 0.9

  function burst(cx, cy, n, kind, cols, sp, upV, lifeS) {
    if (kinds.indexOf(kind) < 0) kind = "dot"
    speed = sp === undefined ? 90 : sp
    up = upV === undefined ? 40 : upV
    life = lifeS === undefined ? 0.9 : lifeS
    var c = colours, list = []
    for (var i = 0; i < 4; i++) list.push(cols[i % cols.length])
    c[kind] = list; colours = c
    var per = Math.max(1, Math.round(n / Math.min(4, cols.length)))
    for (var k = 0; k < Math.min(4, cols.length); k++) emitters.itemAt(kinds.indexOf(kind) * 4 + k).burst(per, cx, cy)
  }

  ParticleSystem { id: system; anchors.fill: parent; running: sparks.running }

  Repeater {
    model: 12
    ImageParticle {
      required property int index
      readonly property string kind: sparks.kinds[Math.floor(index / 4)]
      system: system
      groups: [kind + (index % 4)]
      source: Qt.resolvedUrl(kind === "star" ? "assets/star.png" : kind === "conf" ? "assets/confetti.png" : "assets/flake.png")
      color: sparks.colours[kind][index % 4]
      rotationVariation: kind === "conf" ? 180 : 0
      rotationVelocityVariation: kind === "conf" ? 400 : 0
      entryEffect: ImageParticle.None
    }
  }

  Repeater {
    id: emitters
    model: 12
    Emitter {
      required property int index
      readonly property string kind: sparks.kinds[Math.floor(index / 4)]
      system: system
      group: kind + (index % 4)
      enabled: false
      maximumEmitted: 200
      lifeSpan: 1000 * sparks.life * 0.9
      lifeSpanVariation: 1000 * sparks.life * 0.3
      size: kind === "star" ? 12 : kind === "conf" ? 5 : 4
      sizeVariation: kind === "star" ? 5 : 1.5
      endSize: kind === "star" ? 5 : -1
      velocity: CumulativeDirection {
        AngleDirection { angle: 0; angleVariation: 180; magnitude: sparks.speed * 0.85; magnitudeVariation: sparks.speed * 0.5 }
        PointDirection { y: -sparks.up }
      }
    }
  }

  Gravity { system: system; groups: ["star0", "star1", "star2", "star3"]; magnitude: sparks.gravity * 0.25; angle: 90 }
  Gravity { system: system; groups: ["conf0", "conf1", "conf2", "conf3", "dot0", "dot1", "dot2", "dot3"]; magnitude: sparks.gravity; angle: 90 }
  Friction { system: system; factor: 0.9 }
}
