# Changelog

## 1.4.1 — 2026-12-25

- **Effect cards play all the time.** No more blank cards: every card in the Christmas and Classic tabs
  previews its effect (30 fps; the hovered one at full rate, cards scrolled out of view paused).
  Effects that grow from the pointer now fill an un-hovered preview; Liquid and Thermal get a wandering
  ghost pointer and Bracket a looping fill sweep so their previews move too.

## 1.4.0 — 2026-12-25

- **Simpler panel, laid out like EdgeFx's.** Three tabs: Christmas, Classic and Tune. The pack tabs show every
  effect as a card that is itself a live effect: hover it to see the effect, press or hold it to see it
  react, click it to use it (✓ on the one in use). Tune holds one effect / pack mix, intensity, shell panels,
  app windows, reduce motion and FPS. The HUD page (Now Playing, calendar) and the Studio gallery are removed,
  with the components only they used; per-control mix effects are still set in `hudfx.json` or with
  `setMix`.
- **Flow Dither follows the theme's accent.** It used to fill with the theme's foreground (peach on Ethereal);
  the reveal is now the accent, slightly lighter at the core, with foreground cursor glow and accent brackets.

## 1.3.1 — 2026-12-25

- **App buttons on light buttons:** the effect's added light vanished on light buttons (white snow on a white
  button). The helper now reports when a box is light inside, and the effect is then drawn as ink over a
  transparent backdrop (`overlay_app.frag`): coloured parts keep their own hue at full strength (a candy cane
  stays red), white and grey parts become a lighter-drawn mid grey so the app's label reads through.

## 1.3.0 — 2026-12-25

- **App buttons** (on by default): the button effect now also plays on outlined buttons inside app windows
  (an app's settings window, a page in Chromium, dialogs). A small helper finds the outlined box under the
  pointer from the pixels around it (captured in memory only) and the effect fills exactly the inside of the
  outline, following square, rounded and pill corners, from a click-through overlay. Filled buttons, text,
  switches and checkboxes, terminals and fullscreen windows are left alone. Presses come from a
  non-consuming Hyprland mouse binding added while the helper runs and disabled when it stops. Panel switch
  (Studio › APP BUTTONS), `setAppButtons <true|false>` and `appButtons` commands.
- **Effects trimmed to Christmas and the original reference set (36).** Christmas keeps all 18; Classic is back
  to the 18 effects from the reference video: Flow Dither, Ink Bleed, Reaction–Diffusion, Liquid, Thermal,
  Pixel-Sort Melt, Phosphor, LED Matrix, Flow Field, ASCII Stream, Vine Bloom, Bracket, Flame, Matrix Rain, Frost,
  Electric, Arcade, Crystal Jade (the last six restored from 1.1.0). The Cosmos, Neon, Kinetic, Flux and Motion
  packs and Classic 30–50 are removed for now; their shader sources are kept in `tools/sfx/later` to come back
  later. Saved settings that name a removed pack fall back to Classic, and a removed effect falls back to the
  pack's default mix.
- **System buttons** (on by default): the button effect now also plays on the outlined buttons in the Omarchy
  shell's own panels and popups (for example Network's DNS buttons), with the HUD corner brackets drawn just
  inside each button. The effect is placed inside each button in-process, at its exact size and corner
  radius, and only listens for hover, so clicks are unchanged. Rows, sliders, switches, bar icons, other apps
  and HUD FX's own panel are left alone. Panel switch (Studio › SYSTEM BUTTONS), `setSystemButtons
  <true|false>` and `systemButtons` commands.
- FxSurface: `bracketOut` sets how far the corner brackets sit outside the rect (negative draws them inside).

## 1.2.0 · 2026-12-25

- **Twenty new Classic effects replace numbers 30–49** (Bracket through Warp Speed):
  Ripple Tank, Caustics, Spiral Galaxy, Ridgelines, Dot Sphere, Fireworks, Stained Glass, Clockwork, Bubbles,
  Vinyl, Hypno Spiral, Ocean Waves, Mandala, Cymatics, Tile Flip, Oil Slick, Strange Attractor, Sparkler,
  Jellyfish, Isometric Wave. The panel's preview now opens on Shockwave.
- **Cosmos and Neon replace Racing and Terminal**, and Julia Set replaces Rain Glass in Classic: 21 more
  effects in constant motion, coloured from the theme.
  - Cosmos: Black Hole, Nebula, Comets, Constellation, Quasar, Ringed Planet, Supernova, Eclipse, Solar Flare, Asteroid Belt.
  - Neon: Laser Show, Mirror Ball, Dance Floor, Plasma Globe, Hologram, Radial Visualizer, Neon Tube, Neon Snake, Glowsticks, Neon Rain.
- **Kinetic and Flux replace Design and Material:** 20 effects that never sit still, coloured entirely
  from the active theme and pushed around by the pointer, clicks and holds.
  - Kinetic: Pendulum Wave, Bounce, Fountain, Strings, Equalizer, Vortex, Swarm, Orbits, Helix, Spirograph.
  - Flux: Synthwave, Pulsar, Field Lines, Kaleidoscope, Moiré, Truchet, Fireflies, Lissajous, Prism, Ink Swirl.
- **A shared motion layer** (Shockwave-style) for surface effects: the pointer bulges the surface like a
  lens, hovering sends a travelling ripple, clicks blast refracting shock rings, holding draws it in and
  the completed hold releases a wave. Used across Classic and the new packs.
- **A finishing pass on all shader effects:** dithered gradients (no banding), a soft 1 px edge instead
  of a hard clip and a faint glass bevel. When the pointer is outside, the key light now drifts slowly,
  so metals, glass and leather keep catching light.
- **Reworked:** Shockwave (brighter lattice, idle ripple), Liquid (fuller pour, glass streak, meniscus
  glow), Ferrofluid.
- Split-Flap cards come to rest blank, so the control's own label stays readable.
- ASCII's filled state keeps a faint glyph texture.

## 1.1.0 · 2026-12-24

- **100 effects in seven packs.** Five new packs of ten, each effect lit, layered or physically animated:
  - Racing: Start Lights, Kerb, Carbon Fibre, Night Race, Shift Lights, Chequered Flag, Livery, Telemetry, Apex, Burnout.
  - Terminal: Caret, Tiling, Git Graph, Contributions, btop, Keycaps, Statusline, Boot Log, Diff, Pipes.
  - Design: Swiss, Riso, Mesh Gradient, Bauhaus, Op Art, Glass, Isometric, Beam, Kinetic Type, Guilloche.
  - Material: Liquid Chrome, Brushed Aluminium, Holographic Foil, Obsidian, Pave, Walnut, Ceramic, Mercury, Silk, Leather.
  - Motion: Shockwave, Ribbons, Ferrofluid, Lava Lamp, Dot Field, Murmuration, Tunnel, Liquid, Split-Flap, Shatter.
- The panel's pack picker is a ‹ › stepper; PgUp / PgDn and the pack label in the Studio jump between packs.
- **22 more effects in the original packs.** Christmas: Hearth Glow, Icicles, Gingerbread, Snow Globe, Cocoa Steam, Tinsel,
  North Star, Winter Knit. Classic: Grid Warp, Halftone, Laser Scan, Glitch, Topographic, Cells, Plasma, Radar,
  Bokeh, Circuit, Oscilloscope, Hex Grid, Warp Speed, Rain Glass. Each reacts to hover, cursor, click and hold.

- Candy Cane rolls a single peppermint across the control on hold.
- Bracket's inverted label shows again after the panel is reopened.
- Phosphor, Ink and Reaction-diffusion keep labels readable over their fills; Ink is marbled.
- Simpler panel: tabs in the header, a shorter Studio page, rarer settings under More options.
- D on the HUD page plays a scripted demo of Now Playing and the calendar.

## 1.0.0 · 2026-12-24

First release.

- **28 interaction effects** in two packs, all on the GPU (Qt 6 RHI shaders, shipped precompiled):
  - Christmas: Snowfall, String Lights, Holly, Candy Cane, Santa Sleigh, Frost, Ornaments, Gift Wrap,
    Aurora, Stardust.
  - Classic: Flow Dither, Ink Bleed, Reaction–Diffusion, Liquid, Thermal, Pixel-Sort Melt, Phosphor,
    LED Matrix, Flow Field, ASCII Stream, Vine Bloom, Bracket, Flame, Matrix Rain, Frost, Electric,
    Arcade, Crystal Jade.
- **Panel:**
  - HUD page with Now Playing (any MPRIS player; the art is an ambient Santa Sleigh sky) and a Calendar
    with ISO week numbers.
  - Studio page with a gallery of every effect, plus pack, mix or single mode, the effect per control
    kind, intensity, 30/60 fps and reduce motion.
- **Theme-aware:** colours come from the active Omarchy theme and re-tint live when it changes.
- **Keyboard:** Tab reaches every control, focus reveals the effect, Return / Space press, and holding
  Space holds.
- **Commands:** `omarchy-shell hudfx …` (toggle, open, close, setPack, setMode, setEffect, setMix, next,
  prev, setIntensity, setFps, setReduceMotion, toggleFavourite, setDebugHud, status).
- **Idle costs nothing:** 0 fps when nothing moves, and effects unload while the panel is hidden.
- `fx/` can be embedded in other plugins (`docs/EMBEDDING.md`).
