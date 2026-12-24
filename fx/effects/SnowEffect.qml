import QtQuick
import QtQuick.Particles
import ".."
import "../Interaction.js" as Ix

// Snowfall (fx3.js:17): snow falls inside the control from where the reveal has reached and settles in a
// pile along its floor (capped at 30% of the height). The cursor brushes flakes and the pile aside.
// Click: a puff of snow that clears the pile under it. Hold: a blizzard.
// Flakes are Qt Quick particles (GPU); the pile is a 64-sample height array drawn by snowpile.frag.
FxEffect {
  id: fx
  readonly property var s: surface
  readonly property int cols: 64

  property real lvl: 0
  property real clock: 0
  property var pile: []
  property real pileMax: 0
  property var puffs: []
  property real wind: 0
  property var rnd: Ix.rng(91 + (surface ? surface.seed : 0))

  labelColor: "#fffaf0"
  labelMix: Math.max(lvl, s ? s.hold : 0)
  halo: labelMix * 0.9
  haloColor: "#000000"
  bracketColor: palette ? palette.acc : "#7aa2f7"
  busy: lvl > 0.01 || !system.empty || pileMax > 0.01 || puffs.length > 0

  // Where the reveal has reached across the control (the reference spawns where coverOf > 0.3).
  readonly property real spanR: s ? (s.hold >= 0.2 ? 1e4 : Math.max(0, s.reveal * 1.5 - 0.3) * s.m) : 0
  readonly property real spanL: s ? Ix.clamp(s.entryX - spanR, 0, width) : 0
  readonly property real spanW: s ? Ix.clamp(s.entryX + spanR, 0, width) - spanL : 0

  function frame(dt) {
    var W = width, H = height, r = rnd
    if (W < 2 || H < 2) return
    clock += dt
    if (pile.length !== cols) { var np = []; for (var b = 0; b < cols; b++) np.push(0); pile = np }
    var P = pile.slice(), p = s.reveal, hold = s.hold, on = p > 0.05 || hold > 0
    lvl += ((on ? 1 : 0) - lvl) * (1 - Math.exp(-5 * dt))
    if (!on && lvl < 0.005) lvl = 0
    wind = Math.sin(clock * 0.7) * 10 + hold * 110 + Ix.clamp(s.velX, -400, 400) * 0.04

    // pile grows under the falling snow (rate follows the reference's spawn density per px)
    var rate = (0.1 + 0.22 * p + 1.1 * hold) * fx.intensity
    var colW = W / cols, pmax = 1.0
    if (on) for (var i = 0; i < cols; i++) {
      var cx = (i + 0.5) * colW
      if (cx < spanL || cx > spanL + spanW) continue
      P[i] = Math.min(pmax, P[i] + rate * 3.2 * dt / (H * 0.3) * (0.4 + 1.2 * r()))
    }

    // clicks: puff of flakes, and a notch cleared in the pile
    var cs = newClicks(), pf = puffs.slice()
    for (var c = 0; c < cs.length; c++) {
      pf.push({ x: cs[c].x, y: cs[c].y, t0: clock })
      puff.burst(34, cs[c].x, cs[c].y)
      var ci = Math.floor(cs[c].x / colW), span = Math.max(1, Math.round(28 / colW))
      for (var k = -span; k <= span; k++) { var j = ci + k; if (j >= 0 && j < cols) P[j] *= 0.15 + 0.85 * Math.abs(k) / span }
    }
    puffs = pf.filter(function(q) { return clock - q.t0 < 0.6 }).slice(-4)

    // smooth; melt when off; the cursor carves a notch
    var Q = P.slice(), top = 0
    for (var t = 1; t < cols - 1; t++) Q[t] = P[t] * 0.92 + (P[t - 1] + P[t + 1]) * 0.04
    for (var u = 0; u < cols; u++) {
      if (!on) Q[u] = Math.max(0, Q[u] - 16 * dt / (H * 0.3))
      if (s.inside) {
        var dd = Math.abs((u + 0.5) * colW - s.cursorX)
        if (dd < 18 && s.cursorY > H - Q[u] * H * 0.3 - 12) Q[u] = Math.max(0, Q[u] - (18 - dd) * 9 * dt / (H * 0.3))
      }
      if (Q[u] > top) top = Q[u]
    }
    pile = Q
    pileMax = top
  }

  function reset() { lvl = 0; puffs = []; pileMax = 0; var np = []; for (var b = 0; b < cols; b++) np.push(0); pile = np; system.reset() }

  function hv(q) {
    var a = pile
    return Qt.vector4d(a[q * 4] || 0, a[q * 4 + 1] || 0, a[q * 4 + 2] || 0, a[q * 4 + 3] || 0)
  }
  function pv(i) {
    var q = puffs[i]
    return q ? Qt.vector4d(q.x, q.y, (clock - q.t0) / 0.6, 1) : Qt.vector4d(0, 0, 0, 0)
  }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.lvl > 0.005 || fx.pileMax > 0.01 || fx.puffs.length > 0
    property size size: Qt.size(width, height)
    property real lvl: fx.lvl
    property real hold: fx.s ? fx.s.hold : 0
    property real clock: fx.clock
    property vector4d h0: fx.hv(0);   property vector4d h1: fx.hv(1);   property vector4d h2: fx.hv(2);   property vector4d h3: fx.hv(3)
    property vector4d h4: fx.hv(4);   property vector4d h5: fx.hv(5);   property vector4d h6: fx.hv(6);   property vector4d h7: fx.hv(7)
    property vector4d h8: fx.hv(8);   property vector4d h9: fx.hv(9);   property vector4d h10: fx.hv(10); property vector4d h11: fx.hv(11)
    property vector4d h12: fx.hv(12); property vector4d h13: fx.hv(13); property vector4d h14: fx.hv(14); property vector4d h15: fx.hv(15)
    property vector4d puff0: fx.pv(0); property vector4d puff1: fx.pv(1); property vector4d puff2: fx.pv(2); property vector4d puff3: fx.pv(3)
    fragmentShader: Qt.resolvedUrl("../shaders/snowpile.frag.qsb")
  }

  ParticleSystem {
    id: system
    anchors.fill: parent
    running: fx.s ? fx.s.active : false
  }

  ImageParticle {
    system: system
    groups: ["flake", "puff"]
    source: Qt.resolvedUrl("../assets/flake.png")
    color: "#ffffff"
    alpha: 0.85
    alphaVariation: 0.15
    entryEffect: ImageParticle.None
  }

  // falling snow, from the revealed part of the top edge
  Emitter {
    system: system
    group: "flake"
    x: fx.spanL; y: -4
    width: Math.max(1, fx.spanW); height: 1
    enabled: fx.lvl > 0.02 && fx.spanW > 1
    emitRate: Math.max(1, fx.spanW * (0.1 + 0.22 * (fx.s ? fx.s.reveal : 0) + 1.1 * (fx.s ? fx.s.hold : 0)) * fx.intensity)
    maximumEmitted: 600
    lifeSpan: 1000 * (fx.height + 8) / 22
    lifeSpanVariation: 300
    size: 4; sizeVariation: 3
    velocity: PointDirection { x: fx.wind; xVariation: 8; y: 26 + 30 * (fx.s ? fx.s.hold : 0); yVariation: 9 }
  }

  // click puffs
  Emitter {
    id: puff
    system: system
    group: "puff"
    enabled: false
    maximumEmitted: 150
    lifeSpan: 1100; lifeSpanVariation: 300
    size: 3.5; sizeVariation: 2
    velocity: AngleDirection { angle: 270; angleVariation: 75; magnitude: 80; magnitudeVariation: 50 }
  }
  Gravity { system: system; groups: ["puff"]; magnitude: 150; angle: 90 }

  // gentle sway, and the cursor brushes flakes aside
  Wander { system: system; groups: ["flake"]; xVariance: 14; pace: 30 }
  Attractor {
    system: system
    groups: ["flake", "puff"]
    enabled: fx.s ? fx.s.inside : false
    x: (fx.s ? fx.s.cursorX : 0) - 30; y: (fx.s ? fx.s.cursorY : 0) - 30; width: 60; height: 60
    pointX: 30; pointY: 30
    strength: -900
    affectedParameter: Attractor.Velocity
    proportionalToDistance: Attractor.InverseLinear
  }

  // flakes stop where they meet the pile
  Age {
    system: system
    x: 0; width: fx.width
    y: fx.height - Math.max(1, fx.pileMax * fx.height * 0.3 * 0.7); height: fx.height
    lifeLeft: 0
  }
}
