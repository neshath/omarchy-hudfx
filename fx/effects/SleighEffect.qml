import QtQuick
import QtQuick.Particles
import ".."

// Santa Sleigh (fx3.js:323). A night sky opens from the entry point and a generic sleigh with three
// reindeer crosses it, trailing gold sparkle. Click drops presents and speeds it up; hold raises the moon
// (the sleigh crosses it in silhouette) and a finished hold sends it dashing off. On ambient art the sky
// and moon stay up and the sleigh is small (about the moon's size).
FxEffect {
  id: fx
  readonly property var s: surface
  readonly property bool big: height > 110
  readonly property bool amb: s ? s.ambient : false
  property real lvl: 0
  property real rr: 0
  property real clock: 0
  property real u: -1
  property real fast: 0
  property real firedT: -9
  property var drops: []
  property real sxp: 0
  property real syp: 0
  readonly property real sc: big ? Math.min(1.15, height / 180) : Math.max(0.55, Math.min(1.35, height / 30))
  readonly property real moonR: big ? height * 0.3 : height * 0.62
  readonly property real moonA: (big ? 1 : eout(Math.min(1, (s ? s.hold : 0) * 1.4))) * lvl
  function eout(t) { return 1 - Math.pow(1 - Math.max(0, Math.min(1, t)), 3) }

  labelColor: "#fff3cf"
  labelMix: lvl * 0.6
  halo: lvl * 0.9
  haloColor: "#060b1f"
  bracketColor: "#ffe28a"
  busy: lvl > 0.01 || drops.length > 0 || sparks.alive || !trail.empty

  function frame(dt) {
    var p = s.reveal, hold = s.hold, on = p > 0.05 || hold > 0 || amb
    clock += dt
    lvl += ((on ? 1 : 0) - lvl) * (1 - Math.exp(-7 * dt))
    if (lvl < 0.002 && !on) lvl = 0
    var target = (hold > 0 || amb) ? 1e4 : s.m * p * 1.25
    rr += (target - rr) * (1 - Math.exp(-9 * dt))
    var L = 100 * sc, tc = Math.max(1.1, Math.min(3.2, (width + L) / (big ? 210 : 300)))
    fast = Math.max(0, fast - dt)
    if (u < 0) u = big ? 0.445 : 0.08
    u += dt * (1 + 2.5 * fast + 0.8 * hold) / tc
    if (u > 1) u -= 1
    sxp = -L + u * (width + L * 1.15)
    var arc = big ? -height * 0.22 * Math.sin(u * Math.PI) : -height * 0.1 * Math.sin(u * Math.PI * 2) - hold * height * 0.08
    syp = (big ? height * 0.58 : height * 0.5 + 3 * sc) + arc
    var cs = newClicks(), d = drops.slice()
    for (var i = 0; i < cs.length; i++) {
      fast = 0.35
      for (var k = 0; k < 7; k++) d.push({ x: sxp + 10 * sc + (Math.random() - 0.5) * 14 * sc, y: syp, vx: (Math.random() - 0.3) * 50,
                                         vy: -30 - Math.random() * 50, rot: Math.random() * 6, vr: (Math.random() - 0.5) * 9, t0: clock })
      sparks.burst(cs[i].x, cs[i].y, 14, "star", ["#ffe28a", "#ffffff"], 90, 10, 0.7)
    }
    if (hold > 0.995 && clock - firedT > 1) {
      firedT = clock; fast = 1.2
      sparks.burst(sxp + L * 0.5, syp, 36, "star", ["#ffe28a", "#ffffff", "#ffd36b", "#ff4a4a"], 170, 20, 1.1)
    }
    for (var j = 0; j < d.length; j++) { var q = d[j]; q.vy += 260 * dt; q.x += q.vx * dt; q.y += q.vy * dt; q.rot += q.vr * dt }
    drops = d.filter(function(q) { return clock - q.t0 < 1.6 && q.y < height + 20 }).slice(-8)
  }
  function dropAt(i) { var q = drops[i]; return q ? Qt.vector4d(q.x, q.y, q.rot, clock - q.t0) : Qt.vector4d(0, 0, 0, -1) }
  function reset() { lvl = 0; rr = 0; drops = []; fast = 0 }

  ShaderEffect {
    anchors.fill: parent
    visible: fx.lvl > 0.004 || fx.drops.length > 0
    property size size: Qt.size(width, height)
    property point entry: Qt.point(fx.s ? fx.s.entryX : 0, fx.s ? fx.s.entryY : 0)
    property real rr: Math.min(fx.rr, 1e4)
    property real lvl: fx.lvl
    property real clock: fx.clock
    property point pos: Qt.point(fx.sxp, fx.syp)
    property real sc: fx.sc
    property vector4d moon: Qt.vector4d(width * (fx.big ? 0.62 : 0.66), height * (fx.big ? 0.4 : 0.5), fx.moonR, fx.moonA)
    property real dropZ: Math.max(0.8, fx.sc)
    property vector4d d0: fx.dropAt(0)
    property vector4d d1: fx.dropAt(1)
    property vector4d d2: fx.dropAt(2)
    property vector4d d3: fx.dropAt(3)
    property vector4d d4: fx.dropAt(4)
    property vector4d d5: fx.dropAt(5)
    property vector4d d6: fx.dropAt(6)
    property vector4d d7: fx.dropAt(7)
    fragmentShader: Qt.resolvedUrl("../shaders/sleigh.frag.qsb")
  }

  // gold sparkle trailing the sleigh
  ParticleSystem { id: trail; anchors.fill: parent; running: fx.s ? fx.s.active : false }
  ImageParticle { system: trail; source: Qt.resolvedUrl("../assets/star.png"); color: "#ffd36b"; colorVariation: 0.2; entryEffect: ImageParticle.Fade }
  Emitter {
    system: trail
    x: fx.sxp - 3 * fx.sc; y: fx.syp + 3 * fx.sc; width: 6 * fx.sc; height: 6 * fx.sc
    enabled: fx.lvl > 0.02 && !fx.reduceMotion
    emitRate: 40 + 60 * (fx.s ? fx.s.hold : 0)
    maximumEmitted: 120
    lifeSpan: 650; lifeSpanVariation: 150
    size: 6 * Math.max(0.8, fx.sc * 0.8); sizeVariation: 3; endSize: 1
    velocity: PointDirection { y: 10; yVariation: 4; xVariation: 4 }
  }

  Sparks { id: sparks; gravity: 120; running: fx.s ? fx.s.active : false }
}
