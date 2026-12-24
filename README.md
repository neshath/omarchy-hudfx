# HUD FX

Interaction effects that live inside your buttons. Hover a control and the effect reveals itself from where
your cursor came in; click and it reacts; hold and it fills until the action fires. Tinted from your Omarchy
theme. With **System buttons** on (the default), the button effect also plays on the outlined buttons in
Omarchy's own bar panels and popups.

![HUD FX on Tokyo Night](preview.png)

## Effects

100 effects in seven packs:

- **Christmas (18):** Snowfall, String Lights, Holly, Candy Cane, Santa Sleigh, Frost, Ornaments, Gift Wrap, Aurora,
  Stardust, Hearth Glow, Icicles, Gingerbread, Snow Globe, Cocoa Steam, Tinsel, North Star, Winter Knit
- **Classic (32):** Flow Dither, Ink Bleed, Reaction–Diffusion, Liquid, Thermal, Pixel-Sort Melt, Phosphor, LED Matrix,
  Flow Field, ASCII Stream, Vine Bloom, Ripple Tank, Caustics, Spiral Galaxy, Ridgelines, Dot Sphere, Fireworks,
  Stained Glass, Clockwork, Bubbles, Vinyl, Hypno Spiral, Ocean Waves, Mandala, Cymatics, Tile Flip, Oil Slick,
  Strange Attractor, Sparkler, Jellyfish, Isometric Wave, Julia Set
- **Cosmos (10):** Black Hole, Nebula, Comets, Constellation, Quasar, Ringed Planet, Supernova, Eclipse, Solar Flare, Asteroid Belt
- **Neon (10):** Laser Show, Mirror Ball, Dance Floor, Plasma Globe, Hologram, Radial Visualizer, Neon Tube, Neon Snake, Glowsticks, Neon Rain
- **Kinetic (10):** Pendulum Wave, Bounce, Fountain, Strings, Equalizer, Vortex, Swarm, Orbits, Helix, Spirograph
- **Flux (10):** Synthwave, Pulsar, Field Lines, Kaleidoscope, Moiré, Truchet, Fireflies, Lissajous, Prism, Ink Swirl
- **Motion (10):** Shockwave, Ribbons, Ferrofluid, Lava Lamp, Dot Field, Murmuration, Tunnel, Liquid, Split-Flap, Shatter

## Install / remove

    omarchy plugin add https://github.com/neshath/omarchy-hudfx.git --enable
    omarchy plugin remove io.github.neshath.hudfx

Then add the HUD FX widget to your bar from the shell's widget settings.

## Use

Click the HUD FX icon in the bar to open the panel. It has two pages:

- **HUD:** a Now Playing card (works with any MPRIS player: Spotify, mpv, browsers…) with seek, previous,
  play / pause and next, and a calendar with ISO week numbers and ‹ › month navigation. Every part is
  an effect surface: hover it, click it, or hold the hold-to-act ones.
- **Studio:** a gallery of all 100 effects on a sample button, row and tile (← → to browse, PgUp / PgDn to jump
  between packs, D for a short demo, **Use everywhere** to apply one), and the settings: pack, mode (a different effect per control
  kind, or one everywhere), the effect for buttons / rows / tiles / art, intensity, frame rate and
  reduce motion.

**Keyboard:** Tab / Shift+Tab reach every control (focus shows the effect), Return or Space activates,
holding Space holds. `1` / `2` switch page, `T` turns effects on or off, Esc closes.

## System buttons

With System buttons on, the effect you've picked for buttons also plays on the outlined buttons inside the
Omarchy shell's own panels and popups (for example the DNS provider buttons in Network). Hover one and it
lights up exactly inside its outline, with the HUD corner brackets; press it and it reacts.

- Only buttons drawn with an outline. Plain rows, sliders, switches and the bar icons keep Omarchy's own look.
- Only the shell's panels and popups. Other apps (Files, Chromium, terminals) are never touched.
- HUD FX's own panel already has its effects, so it's skipped.

How it works: HUD FX runs inside the Omarchy shell, so it finds the shell's outlined buttons in the open
panel windows and places the effect inside each one, at its exact size and corner radius. It only listens
for hover, so clicks still go to the shell exactly as before. Nothing under Omarchy's install folder is
changed: the effect layers are added while the setting is on and removed when it's switched off or the
plugin is disabled.

Switch it off in the panel (Studio › **SYSTEM BUTTONS**) or with `omarchy-shell hudfx setSystemButtons false`.

## Settings

Stored in `~/.config/omarchy/hudfx.json`. The file is safe to delete; defaults come back. Keys:
- `enabled`
- `pack`: `christmas` | `classic` | `cosmos` | `neon` | `kinetic` | `flux` | `motion` | `seasonal`
  (seasonal is Christmas in December, Classic otherwise)
- `mode`: `mix` | `single`
- `effect`, `mix`
- `intensity`: 0.3–1.5
- `fps`: 30 | 60
- `systemButtons`: `true` | `false` (on by default)
- `reduceMotion`, `favourites`, `debugHud`

HUD FX never edits any other file.

## Commands

    omarchy-shell hudfx toggle                     # effects on / off
    omarchy-shell hudfx open | close               # the panel
    omarchy-shell hudfx setPack <christmas|classic|cosmos|neon|kinetic|flux|motion|seasonal>
    omarchy-shell hudfx setMode <mix|single>
    omarchy-shell hudfx setEffect <id>             # single mode, e.g. snow, lights, sleigh, shockwave
    omarchy-shell hudfx setMix <button|row|tile|art> <id>
    omarchy-shell hudfx next | prev                # cycle the single effect within the pack
    omarchy-shell hudfx setIntensity <0.3-1.5>
    omarchy-shell hudfx setFps <30|60>
    omarchy-shell hudfx setReduceMotion <true|false>
    omarchy-shell hudfx setSystemButtons <true|false> # effects on the shell's outlined buttons
    omarchy-shell hudfx systemButtons                 # toggle System buttons
    omarchy-shell hudfx status                        # JSON snapshot

Effect ids: `snow lights holly candy sleigh frost-xmas orn gift aurora stardust hearth icicles gingerbread snowglobe
cocoa tinsel northstar knit dither ink rd wave thermal melt phosphor led flow ascii vine
ripple caustics galaxy ridgelines dotsphere fireworks stainedglass clockwork bubbles vinyl hypno ocean mandala cymatics tileflip oilslick attractor sparkler jellyfish isowave julia
blackhole nebula comets constellation quasar ringworld supernova eclipse solarflare asteroids
laser disco dancefloor plasmaball hologram visualizer neonsign snake glowsticks neonrain
pendulum bounce fountain strings equalizer vortex swarm orbits helix spiro
synthwave pulsar magnet kaleido moire truchet fireflies lissajous prism inkswirl
shockwave ribbons ferrofluid lavalamp dotfield murmuration tunnel liquid splitflap shatter`.

### Optional keybinds (`~/.config/hypr/bindings.lua`)

```lua
o.bind("SUPER + ALT + H", "HUD FX panel", hl.dsp.exec_cmd("omarchy-shell hudfx open"))
o.bind("SUPER + ALT + SHIFT + H", "HUD FX on/off", hl.dsp.exec_cmd("omarchy-shell hudfx toggle"))
```

## Performance

Idle surfaces run at 0 fps, and effects are unloaded while the panel is hidden. Three effects revealed
plus a hold hold 60 fps in a VirGL VM. Set 30 fps or reduce motion for older GPUs.

## Requirements

None beyond Omarchy's built-in stack (Omarchy shell on Quickshell / Qt 6, Hyprland). Shaders ship precompiled.

## For plugin authors

`fx/` is a self-contained kit: drop `FxSurface { effect: "snow" }` inside any control. See `docs/EMBEDDING.md`.

## License

[MIT](LICENSE) © neshath
