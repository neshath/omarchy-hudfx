# Embedding HUD FX effects in your own plugin

`fx/` is a self-contained, MIT-licensed kit: copy the folder into your plugin and wrap any control's
content in an `FxSurface`. The effect draws behind your label (and above it where the effect needs to),
always clipped to the control, and costs nothing while idle: the surface runs a frame clock only while it
is hovered, revealing, holding, or finishing an animation.

## 1 · Vendor the folder

Copy `fx/` as is (keep its layout: `effects/`, `shaders/` with the precompiled `.frag.qsb` files, and
`assets/`). There is no build step and nothing to install. Keep `LICENSE` (MIT) alongside it, or credit
HUD FX in your README.

## 2 · Wrap a control

```qml
import QtQuick
import "fx"

Item {
  width: 180; height: 36

  FxSurface {
    id: fxs
    anchors.fill: parent
    effect: "candy"            // any id from fx/Registry.js
    kind: "button"             // button | row | tile | art (art + ambient: true = always on)
    holdToAct: false           // true: press and hold fills, then fires activated("hold")
    palette: myPalette         // see below
    running: myPanel.visible   // the gate: effects unload when false
    fps: 60                    // 30 | 60 cap
    intensity: 1.0             // 0.3 .. 1.5
    reduceMotion: false        // calm tint only, no particles
    label: "APPLY"             // seeds the randomness and the hover scramble

    onActivated: function(how) { console.log("activated by", how) }   // "click" | "hold"

    Text {
      anchors.centerIn: parent
      text: fxs.text("APPLY", 0)        // label with the hover scramble applied
      color: fxs.ink("#c0caf5")         // label colour, pulled toward the effect's ink while revealed
    }
  }
}
```

The surface handles the pointer itself. For keyboard or scripted input, call
`pointerEnter(x, y)`, `pointerMove(x, y)`, `pointerPress()`, `pointerRelease()` and `pointerLeave()`
(this is how HUD FX gives keyboard focus a reveal and makes Space a hold).

## 3 · The palette

`palette` is any object with these colour properties (a `QtObject` is enough):

`bg bg2 bg3 bgL fg fg2 mut muted acc sel red yel ora grn cyn blu mag byel bmag bcyn` and a bool `dark`.

HUD FX's `ThemePalette.qml` fills them from the active Omarchy theme's `colors.toml` and follows theme
switches live; copy it too if you want the same behaviour.

## 4 · Rules that keep the shell stable

- Effects own every item they create. Anything that must draw above the label goes in the effect's
  `overComponent`; never re-parent items into the surface (doing so crashes Qt Quick at teardown).
- Keep `running` false while your panel is hidden: effects, their GPU feedback loops and particle systems
  are unloaded, so a hidden panel costs nothing.
- Shaders are Qt 6 RHI `.frag.qsb`. To change one, edit the `.frag` and run `scripts/compile-shaders.sh`
  (needs `qsb` from qt6-shadertools; end users never need it).

## Optional local recipe: Omarchy's own panels

To try effects on Omarchy's built-in buttons, clone the panel into your own config
(`omarchy plugin clone omarchy.audio`), copy `fx/` and `ThemePalette.qml` into the clone, and wrap the
rows you want in an `FxSurface` with `interactive: false`, forwarding the row's existing `MouseArea`
(`onEntered` → `pointerEnter`, `onPositionChanged` → `pointerMove`, `onExited` → `pointerLeave`,
`onPressed`/`onReleased` → `pointerPress`/`pointerRelease`). Omarchy puts the clone in the built-in's bar
slot; `omarchy plugin remove <you>.audio` puts the built-in back. This stays on your machine: don't publish
a modified copy of Omarchy's panels.

## Effect ids

Christmas: `snow lights holly candy sleigh frost-xmas orn gift aurora stardust hearth icicles gingerbread snowglobe cocoa tinsel northstar knit`
Classic: `dither ink rd wave thermal melt phosphor led flow ascii vine ripple caustics galaxy ridgelines dotsphere fireworks stainedglass clockwork bubbles vinyl hypno ocean mandala cymatics tileflip oilslick attractor sparkler jellyfish isowave julia`
Cosmos: `blackhole nebula comets constellation quasar ringworld supernova eclipse solarflare asteroids`
Neon: `laser disco dancefloor plasmaball hologram visualizer neonsign snake glowsticks neonrain`
Kinetic: `pendulum bounce fountain strings equalizer vortex swarm orbits helix spiro`
Flux: `synthwave pulsar magnet kaleido moire truchet fireflies lissajous prism inkswirl`
Motion: `shockwave ribbons ferrofluid lavalamp dotfield murmuration tunnel liquid splitflap shatter`

The 72 shader effects added in 1.1 (the newer Christmas and Classic ones and all five new packs) all run through `effects/ShaderFx.qml`: one fragment shader each
(`shaders/sfx_<id>.frag`), fed a fixed set of uniforms (reveal, hold, clock, entry, cursor, the three newest
clicks, ten theme colours). To add your own, write `shaders/sfx_<id>.frag` with an `effect(q)` function, compile
it, and add a Registry entry with `file: "ShaderFx.qml"`.
