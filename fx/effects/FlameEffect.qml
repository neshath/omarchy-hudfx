import QtQuick
import QtQuick.Particles
import ".."

// Flame (fx2.js:21). A fire burns up from the bottom edge where the reveal reaches, in flickering
// tongues; the cursor is a torch and its speed leans the flames; a click throws a burst of embers;
// hold sets the whole control ablaze. Cellular fire on the GPU, embers as particles.
FxEffect {
  id: fx
  readonly property var s: surface
  readonly property int gh: Math.max(4, Math.ceil(height / 2) + 1)
  property real clock: 0
  property real lastHot: -99

  labelColor: "#fff3d0"
  labelMix: s ? Math.max(s.reveal, s.hold) * 0.7 : 0
  halo: s ? Math.max(s.reveal, s.hold) : 0
  haloColor: "#3a0703"
  bracketColor: palette ? palette.ora : "#ff9e64"
  busy: clock - lastHot < 2 || !embers.empty

  function frame(dt) {
    clock += dt
    if (s.reveal > 0.01 || s.hold > 0) lastHot = clock
    var cs = newClicks()
    for (var i = 0; i < cs.length; i++) burst.burst(30, cs[i].x, cs[i].y)
    sim.tick()
  }
  function reset() { lastHot = -99; sim.resetNext = true }
  function mixc(a, b, t) { var x = Qt.color(a), y = Qt.color(b); return Qt.vector4d(x.r + (y.r - x.r) * t, x.g + (y.g - x.g) * t, x.b + (y.b - x.b) * t, 1) }

  SimChain {
    id: sim
    gw: Math.max(4, Math.ceil(fx.width / 2)); gh: fx.gh
    steps: 2
    shader: Qt.resolvedUrl("../shaders/flame_step.frag.qsb")
    size: Qt.size(fx.width, fx.height)
    entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    m: fx.s ? Math.max(1, fx.s.m) : 1
    p: fx.s ? fx.s.reveal : 0
    hold: fx.s ? fx.s.hold : 0
    clock: fx.clock
    inside: fx.s && fx.s.inside ? 1 : 0
    cursor: Qt.point(fx.s ? fx.s.cursorX : 0, fx.s ? fx.s.cursorY : 0)
    u0: { var p = fx.s ? fx.s.reveal : 0, h = fx.s ? fx.s.hold : 0
          var reach = (0.95 + (1.8 - 0.95) * h) * (0.55 + 0.45 * p)
          return Qt.vector4d(2 / (fx.gh * reach), Math.max(-1, Math.min(1, -(fx.s ? fx.s.velX : 0) / 900)), 0, 0) }
  }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.clock - fx.lastHot < 2
    property size grid: sim.grid
    property variant field: sim.state
    property real amb: fx.s ? Math.max(fx.s.reveal * 0.16, fx.s.hold * 0.34) : 0
    readonly property vector4d r1: fx.mixc(fx.palette ? fx.palette.red : "#f7768e", "#d92b1a", 0.45)
    property vector4d cR: r1
    property vector4d cO: fx.mixc(fx.palette ? fx.palette.ora : "#ff9e64", "#ff7a1a", 0.5)
    property vector4d cY: fx.mixc(fx.palette ? fx.palette.yel : "#e0af68", "#ffd23f", 0.35)
    property vector4d cD: Qt.vector4d(r1.x * 0.45 + 0.227 * 0.55, r1.y * 0.45 + 0.027 * 0.55, r1.z * 0.45 + 0.012 * 0.55, 1)
    property vector4d cRed: fx.pv("red", "#f7768e")
    fragmentShader: Qt.resolvedUrl("../shaders/flame.frag.qsb")
  }

  // embers
  ParticleSystem { id: embers; anchors.fill: parent; running: fx.s ? fx.s.active : false }
  ImageParticle { system: embers; source: Qt.resolvedUrl("../assets/glow.png"); color: fx.palette ? fx.palette.yel : "#e0af68"; colorVariation: 0.1; entryEffect: ImageParticle.Fade }
  Emitter {
    system: embers
    x: 0; y: fx.height * 0.4; width: fx.width; height: fx.height * 0.5
    enabled: !fx.reduceMotion && fx.s && (fx.s.reveal > 0.2 || fx.s.hold > 0)
    emitRate: fx.s ? 9 * fx.s.reveal + 30 * fx.s.hold : 0
    maximumEmitted: 140
    lifeSpan: 800; lifeSpanVariation: 400
    size: 6; sizeVariation: 3; endSize: 2
    velocity: PointDirection { y: -50; yVariation: 25; xVariation: 12 }
  }
  Emitter {
    id: burst
    system: embers
    enabled: false
    maximumEmitted: 140
    lifeSpan: 900; lifeSpanVariation: 350
    size: 6; sizeVariation: 3; endSize: 2
    velocity: AngleDirection { angle: 270; angleVariation: 75; magnitude: 90; magnitudeVariation: 60 }
  }
  Gravity { system: embers; magnitude: 30; angle: 270 }
  Turbulence { system: embers; anchors.fill: parent; strength: 40 }
}
