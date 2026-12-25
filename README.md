# HUD FX

Interaction effects that live inside your buttons. Hover a control and the effect reveals itself from where
your cursor came in; click and it reacts; hold and it fills until the action fires. Tinted from your Omarchy
theme. With **System buttons** and **App buttons** on (the default), the button effect also plays on the
outlined buttons in Omarchy's own panels and popups, and inside your apps' windows.

![HUD FX on Tokyo Night](preview.png)

## Effects

36 effects in two packs:

- **Christmas (18):** Snowfall, String Lights, Holly, Candy Cane, Santa Sleigh, Frost, Ornaments, Gift Wrap, Aurora,
  Stardust, Hearth Glow, Icicles, Gingerbread, Snow Globe, Cocoa Steam, Tinsel, North Star, Winter Knit
- **Classic (18):** Flow Dither, Ink Bleed, Reaction–Diffusion, Liquid, Thermal, Pixel-Sort Melt, Phosphor, LED Matrix,
  Flow Field, ASCII Stream, Vine Bloom, Bracket, Flame, Matrix Rain, Frost, Electric, Arcade, Crystal Jade

Every colour comes from your Omarchy theme and changes the moment you switch themes:

![The same cards on Tokyo Night, Gruvbox, Everforest, Rosé Pine and Catppuccin](docs/screens/themes.png)

## Install / remove

    omarchy plugin add https://github.com/neshath/omarchy-hudfx.git --enable
    omarchy plugin remove io.github.neshath.hudfx

Then add the HUD FX widget to your bar from the shell's widget settings.

## Use

Click the HUD FX icon in the bar to open the panel. It has three tabs:

![The Christmas, Classic and Tune tabs](docs/screens/panel-tabs.png)

- **Christmas** and **Classic:** every effect of the pack as a card, each playing its effect. Press a card
  for a click, hold it to watch it fill. Click a card to use that effect everywhere; the one in use has
  a ✓.
- **Tune:** one effect or the pack mix (a different effect for buttons, rows and tiles), intensity, where
  effects play (shell panels, app windows), reduce motion and frame rate.

The power switch in the header turns effects on or off.

<img src="docs/screens/panel-hover.gif" alt="Hovering cards in the HUD FX panel" width="360">

**Keyboard:** Tab / Shift+Tab reach every card and control (focus shows the effect), Return or Space picks,
holding Space holds. `1`–`3` switch tab, `T` turns effects on or off, Esc closes.

## System buttons

With System buttons on, the effect you've picked for buttons also plays on the outlined buttons inside the
Omarchy shell's own panels and popups (for example the DNS provider buttons in Network). Hover one and it
lights up exactly inside its outline, with the HUD corner brackets; press it and it reacts.

- Only buttons drawn with an outline. Plain rows, sliders, switches and the bar icons keep Omarchy's own look.
- Only the shell's panels and popups here. Buttons inside app windows are covered by App buttons, below.
- HUD FX's own panel already has its effects, so it's skipped.

How it works: HUD FX runs inside the Omarchy shell, so it finds the shell's outlined buttons in the open
panel windows and places the effect inside each one, at its exact size and corner radius. It only listens
for hover, so clicks still go to the shell exactly as before. Nothing under Omarchy's install folder is
changed: the effect layers are added while the setting is on and removed when it's switched off or the
plugin is disabled.

Switch it off in the panel (Tune › **Shell panels**) or with `omarchy-shell hudfx setSystemButtons false`.

## App buttons

With App buttons on, the same effect plays on outlined buttons inside app windows: an app's settings
window, a web page in Chromium, a dialog. Hover one and the effect fills the box exactly inside its outline,
following its corner rounding (square, rounded and pill buttons), with the HUD corner brackets; press it
and it reacts.

![String Lights, Matrix Rain and Aurora on dark buttons; Snowfall, Candy Cane and Flame on light ones](docs/screens/app-buttons.png)

On light buttons the effect is drawn as ink instead of light, keeping its true colours.

- Only boxes drawn with an outline. Filled buttons, text, switches and checkboxes keep the app's own look.
- Terminals and fullscreen windows are left alone, and so is everything while an Omarchy panel is open.
- Clicks always go to the app: the effect is drawn on a click-through layer above the window.

How it works: Wayland doesn't let one program draw inside another's window, and most apps don't report
where their buttons are. So when your pointer settles over an app window, a small helper looks at the pixels
around it (a capture with `grim`, a few hundred pixels across, kept in memory only and never saved) and finds
the outlined box the pointer is inside. HUD FX then draws the effect in that box from an overlay. Presses are
picked up by a mouse binding the helper adds to Hyprland while it runs (it doesn't consume the click and is
never written to your config) and disables again when it stops. The helper is started and stopped with the
setting and with the plugin; it uses no network.

Switch it off in the panel (Tune › **App windows**) or with `omarchy-shell hudfx setAppButtons false`.

## Settings

Stored in `~/.config/omarchy/hudfx.json`. The file is safe to delete; defaults come back. Keys:
- `enabled`
- `pack`: `christmas` | `classic` | `seasonal`
  (seasonal is Christmas in December, Classic otherwise)
- `mode`: `mix` | `single`
- `effect`, `mix`
- `intensity`: 0.3–1.5
- `fps`: 30 | 60
- `systemButtons`: `true` | `false` (on by default)
- `appButtons`: `true` | `false` (on by default)
- `reduceMotion`, `favourites`, `debugHud`

HUD FX never edits any other file.

## Commands

    omarchy-shell hudfx toggle                     # effects on / off
    omarchy-shell hudfx open | close               # the panel
    omarchy-shell hudfx setPack <christmas|classic|seasonal>
    omarchy-shell hudfx setMode <mix|single>
    omarchy-shell hudfx setEffect <id>             # single mode, e.g. snow, lights, sleigh, bracket
    omarchy-shell hudfx setMix <button|row|tile|art> <id>
    omarchy-shell hudfx next | prev                # cycle the single effect within the pack
    omarchy-shell hudfx setIntensity <0.3-1.5>
    omarchy-shell hudfx setFps <30|60>
    omarchy-shell hudfx setReduceMotion <true|false>
    omarchy-shell hudfx setSystemButtons <true|false> # effects on the shell's outlined buttons
    omarchy-shell hudfx systemButtons                 # toggle System buttons
    omarchy-shell hudfx setAppButtons <true|false>    # effects on outlined buttons inside app windows
    omarchy-shell hudfx appButtons                    # toggle App buttons
    omarchy-shell hudfx status                        # JSON snapshot

Effect ids: `snow lights holly candy sleigh frost-xmas orn gift aurora stardust hearth icicles gingerbread snowglobe cocoa tinsel northstar knit
dither ink rd wave thermal melt phosphor led flow ascii vine bracket flame matrix frost electric arcade jade`.

### Optional keybinds (`~/.config/hypr/bindings.lua`)

```lua
o.bind("SUPER + ALT + H", "HUD FX panel", hl.dsp.exec_cmd("omarchy-shell hudfx open"))
o.bind("SUPER + ALT + SHIFT + H", "HUD FX on/off", hl.dsp.exec_cmd("omarchy-shell hudfx toggle"))
```

## Performance

Idle surfaces run at 0 fps, and effects are unloaded while the panel is hidden. While the panel is open,
its preview cards run at 30 fps (the hovered one at full rate) and cards scrolled out of view pause. Three effects revealed
plus a hold hold 60 fps in a VirGL VM. Set 30 fps or reduce motion for older GPUs. The App buttons helper
uses under 1% CPU while idle and about 2% while the pointer is on a button.

## Requirements

None beyond Omarchy's built-in stack (Omarchy shell on Quickshell / Qt 6, Hyprland, `grim`, Python 3).
Shaders ship precompiled.

## For plugin authors

`fx/` is a self-contained kit: drop `FxSurface { effect: "snow" }` inside any control. See `docs/EMBEDDING.md`.

## License

[MIT](LICENSE) © neshath
