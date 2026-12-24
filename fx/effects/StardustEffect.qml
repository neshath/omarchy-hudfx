import QtQuick
import QtQuick.Particles
import ".."

// Stardust (fx3.js:264). Gold tinsel shimmer opens in a circle from the entry point, sparkles twinkle,
// and the cursor trails star dust. Click bursts a star; hold raises a tree-top star that flares.
FxEffect {
  id: fx
  readonly property var s: surface
  property real lvl: 0
  property real rr: 0
  property real clock: 0
  property var bursts: []
  property bool fired: false

  labelColor: "#fff3cf"
  labelMix: lvl * 0.7
  halo: lvl * 0.85
  haloColor: "#1c1404"
  bracketColor: "#ffe28a"
  busy: lvl > 0.01 || bursts.length > 0 || sparks.alive || !trail.empty

  function frame(dt) {
    var p = s.reveal, hold = s.hold, on = p > 0.05 || hold > 0
    clock += dt
    lvl += ((on ? 1 : 0) - lvl) * (1 - Math.exp(-7 * dt))
    if (lvl < 0.002 && !on) lvl = 0
    var target = hold > 0 ? 1e4 : s.m * p * 1.25
    rr += (target - rr) * (1 - Math.exp(-10 * dt))
    var cs = newClicks(), b = bursts.slice()
    for (var i = 0; i < cs.length; i++) {
      b.push({ x: cs[i].x, y: cs[i].y, t0: clock, big: 0 })
      sparks.burst(cs[i].x, cs[i].y, 18, "star", ["#ffe28a", "#ffffff", "#ffd36b"], 110, 10)
    }
    var sx = width - Math.min(34, width * 0.22), sy = height / 2
    if (hold > 0.995 && !fired) {
      fired = true; b.push({ x: sx, y: sy, t0: clock, big: 1 })
      sparks.burst(sx, sy, 40, "star", ["#ffe28a", "#ffffff", "#ff4a4a", "#4fd06f"], 170, 20, 1.2)
    }
    if (hold < 0.5) fired = false
    bursts = b.filter(function(q) { return clock - q.t0 < 0.9 }).slice(-4)
  }
  function burstAt(i) { var q = bursts[i]; return q ? Qt.vector4d(q.x, q.y, (clock - q.t0) / 0.9, q.big) : Qt.vector4d(0, 0, -1, 0) }
  function reset() { lvl = 0; rr = 0; bursts = []; fired = false }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.lvl > 0.004 || fx.bursts.length > 0
    property size size: Qt.size(width, height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real rr: Math.min(fx.rr, 1e4)
    property real lvl: fx.lvl
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property real intensity: Math.min(1.3, fx.intensity)
    property vector4d bu0: fx.burstAt(0)
    property vector4d bu1: fx.burstAt(1)
    property vector4d bu2: fx.burstAt(2)
    property vector4d bu3: fx.burstAt(3)
    fragmentShader: Qt.resolvedUrl("../shaders/stardust.frag.qsb")
  }

  // star dust trailing the cursor
  ParticleSystem { id: trail; anchors.fill: parent; running: fx.s ? fx.s.active : false }
  ImageParticle { system: trail; source: Qt.resolvedUrl("../assets/star.png"); color: "#ffe28a"; colorVariation: 0.15; entryEffect: ImageParticle.Fade }
  Emitter {
    system: trail
    x: (fx.s ? fx.s.cursorX : 0) - 4; y: (fx.s ? fx.s.cursorY : 0) - 4; width: 8; height: 8
    enabled: fx.s ? (fx.s.inside && fx.s.reveal > 0.4 && !fx.reduceMotion) : false
    emitRate: Math.min(40, 6 + (fx.s ? fx.s.speed * 0.05 : 0))
    maximumEmitted: 80
    lifeSpan: 900; lifeSpanVariation: 350
    size: 7; sizeVariation: 4; endSize: 2
    velocity: PointDirection { x: fx.s ? -fx.s.velX * 0.08 : 0; xVariation: 15; y: 18; yVariation: 10 }
  }
  Gravity { system: trail; magnitude: 30; angle: 90 }

  Sparks { id: sparks; gravity: 120; running: fx.s ? fx.s.active : false }
}
