import QtQuick

// A GPU simulation loop for effects: a step shader reads the previous state (a half-float texture of
// gw x gh cells) and writes the next. `steps` chained passes run per tick(); the last feeds back.
// Step shaders get the uniforms below (declare only the ones they use) plus `prev`, `stepIndex`
// (0..steps-1) and `first` (1 on the first pass of a tick, for one-shot inputs like clicks).
Item {
  id: chain
  width: 0; height: 0
  property int gw: 8
  property int gh: 8
  property int steps: 1
  property url shader
  property bool resetNext: true
  property size size: Qt.size(gw, gh)
  property point entry: Qt.point(0, 0)
  property real m: 1
  property real p: 0
  property real hold: 0
  property real clock: 0
  property real inside: 0
  property point cursor: Qt.point(0, 0)
  property point vel: Qt.point(0, 0)
  property vector4d u0: Qt.vector4d(0, 0, 0, 0)
  property vector4d u1: Qt.vector4d(0, 0, 0, 0)
  property vector4d u2: Qt.vector4d(0, 0, 0, 0)
  property vector4d u3: Qt.vector4d(0, 0, 0, 0)
  readonly property size grid: Qt.size(gw, gh)
  readonly property alias state: state

  function tick() {
    var ts = [t0, t1, t2, t3, t4]
    for (var i = 0; i < Math.min(steps - 1, ts.length); i++) ts[i].scheduleUpdate()
    state.scheduleUpdate()
    if (resetNext) Qt.callLater(function() { chain.resetNext = false })
  }

  ShaderEffect {
    id: st0
    width: chain.gw; height: chain.gh
    visible: chain.steps > 0
    property variant prev: state
    property real stepIndex: 0
    property size grid: chain.grid
    property size size: chain.size
    property point entry: chain.entry
    property real m: chain.m
    property real p: chain.p
    property real hold: chain.hold
    property real clock: chain.clock
    property real inside: chain.inside
    property point cursor: chain.cursor
    property point vel: chain.vel
    property vector4d u0: chain.u0
    property vector4d u1: chain.u1
    property vector4d u2: chain.u2
    property vector4d u3: chain.u3
    property real reset: chain.resetNext ? 1 : 0
    property real first: 1
    fragmentShader: chain.shader
  }
  ShaderEffectSource { id: t0; width: 0; height: 0; sourceItem: st0; live: false; hideSource: true; smooth: true
                       format: ShaderEffectSource.RGBA16F; textureSize: chain.grid }
  ShaderEffect {
    id: st1
    width: chain.gw; height: chain.gh
    visible: chain.steps > 1
    property variant prev: t0
    property real stepIndex: 1
    property size grid: chain.grid
    property size size: chain.size
    property point entry: chain.entry
    property real m: chain.m
    property real p: chain.p
    property real hold: chain.hold
    property real clock: chain.clock
    property real inside: chain.inside
    property point cursor: chain.cursor
    property point vel: chain.vel
    property vector4d u0: chain.u0
    property vector4d u1: chain.u1
    property vector4d u2: chain.u2
    property vector4d u3: chain.u3
    property real reset: chain.resetNext ? 1 : 0
    property real first: 0
    fragmentShader: chain.shader
  }
  ShaderEffectSource { id: t1; width: 0; height: 0; sourceItem: st1; live: false; hideSource: true; smooth: true
                       format: ShaderEffectSource.RGBA16F; textureSize: chain.grid }
  ShaderEffect {
    id: st2
    width: chain.gw; height: chain.gh
    visible: chain.steps > 2
    property variant prev: t1
    property real stepIndex: 2
    property size grid: chain.grid
    property size size: chain.size
    property point entry: chain.entry
    property real m: chain.m
    property real p: chain.p
    property real hold: chain.hold
    property real clock: chain.clock
    property real inside: chain.inside
    property point cursor: chain.cursor
    property point vel: chain.vel
    property vector4d u0: chain.u0
    property vector4d u1: chain.u1
    property vector4d u2: chain.u2
    property vector4d u3: chain.u3
    property real reset: chain.resetNext ? 1 : 0
    property real first: 0
    fragmentShader: chain.shader
  }
  ShaderEffectSource { id: t2; width: 0; height: 0; sourceItem: st2; live: false; hideSource: true; smooth: true
                       format: ShaderEffectSource.RGBA16F; textureSize: chain.grid }
  ShaderEffect {
    id: st3
    width: chain.gw; height: chain.gh
    visible: chain.steps > 3
    property variant prev: t2
    property real stepIndex: 3
    property size grid: chain.grid
    property size size: chain.size
    property point entry: chain.entry
    property real m: chain.m
    property real p: chain.p
    property real hold: chain.hold
    property real clock: chain.clock
    property real inside: chain.inside
    property point cursor: chain.cursor
    property point vel: chain.vel
    property vector4d u0: chain.u0
    property vector4d u1: chain.u1
    property vector4d u2: chain.u2
    property vector4d u3: chain.u3
    property real reset: chain.resetNext ? 1 : 0
    property real first: 0
    fragmentShader: chain.shader
  }
  ShaderEffectSource { id: t3; width: 0; height: 0; sourceItem: st3; live: false; hideSource: true; smooth: true
                       format: ShaderEffectSource.RGBA16F; textureSize: chain.grid }
  ShaderEffect {
    id: st4
    width: chain.gw; height: chain.gh
    visible: chain.steps > 4
    property variant prev: t3
    property real stepIndex: 4
    property size grid: chain.grid
    property size size: chain.size
    property point entry: chain.entry
    property real m: chain.m
    property real p: chain.p
    property real hold: chain.hold
    property real clock: chain.clock
    property real inside: chain.inside
    property point cursor: chain.cursor
    property point vel: chain.vel
    property vector4d u0: chain.u0
    property vector4d u1: chain.u1
    property vector4d u2: chain.u2
    property vector4d u3: chain.u3
    property real reset: chain.resetNext ? 1 : 0
    property real first: 0
    fragmentShader: chain.shader
  }
  ShaderEffectSource { id: t4; width: 0; height: 0; sourceItem: st4; live: false; hideSource: true; smooth: true
                       format: ShaderEffectSource.RGBA16F; textureSize: chain.grid }
  ShaderEffect {
    id: st5
    width: chain.gw; height: chain.gh
    visible: chain.steps > 5
    property variant prev: t4
    property real stepIndex: 5
    property size grid: chain.grid
    property size size: chain.size
    property point entry: chain.entry
    property real m: chain.m
    property real p: chain.p
    property real hold: chain.hold
    property real clock: chain.clock
    property real inside: chain.inside
    property point cursor: chain.cursor
    property point vel: chain.vel
    property vector4d u0: chain.u0
    property vector4d u1: chain.u1
    property vector4d u2: chain.u2
    property vector4d u3: chain.u3
    property real reset: chain.resetNext ? 1 : 0
    property real first: 0
    fragmentShader: chain.shader
  }

  ShaderEffectSource {
    id: state
    width: 0; height: 0
    sourceItem: chain.steps >= 6 ? st5 : chain.steps === 5 ? st4 : chain.steps === 4 ? st3 : chain.steps === 3 ? st2 : chain.steps === 2 ? st1 : st0
    recursive: true; live: false; hideSource: true; smooth: true
    format: ShaderEffectSource.RGBA16F
    textureSize: chain.grid
  }
}
