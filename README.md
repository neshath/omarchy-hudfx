# HUD FX

Interaction effects that live inside your buttons. Hover a control and the effect reveals itself from where
your cursor came in; click and it reacts; hold and it fills until the action fires. Nothing ever leaves the
control. Tinted from your Omarchy theme.

![HUD FX on Tokyo Night](preview.png)

## Effects

- **Christmas:** Snowfall, String Lights, Holly, Candy Cane, Santa Sleigh, Frost, Ornaments, Gift Wrap, Aurora, Stardust
- **Classic:** Flow Dither, Ink Bleed, Reaction–Diffusion, Liquid, Thermal, Pixel-Sort Melt, Phosphor, LED Matrix,
  Flow Field, ASCII Stream, Vine Bloom, Bracket, Flame, Matrix Rain, Frost, Electric, Arcade, Crystal Jade

## Install / remove

    omarchy plugin add https://github.com/neshath/omarchy-hudfx.git --enable
    omarchy plugin remove io.github.neshath.hudfx

Then add the HUD FX widget to your bar from the shell's widget settings.

## Use

Click the HUD FX icon in the bar to open the panel: a Now Playing card (any MPRIS player), a calendar, and the
Effect Studio, where you pick the pack, the effect per control type, intensity, frame rate and reduce motion.

## Settings

Stored in `~/.config/omarchy/hudfx.json` (safe to delete; defaults are restored): `enabled`, `pack`
(`christmas` | `classic` | `seasonal`), `mode` (`mix` | `single`), `effect`, `mix`, `intensity` (0.3–1.5),
`fps` (30 | 60), `reduceMotion`, `favourites`, `debugHud`.

## Commands / keybinds

    omarchy-shell hudfx toggle
    omarchy-shell hudfx open | close
    omarchy-shell hudfx setPack <christmas|classic|seasonal>
    omarchy-shell hudfx setEffect <id>        # e.g. snow, lights, sleigh
    omarchy-shell hudfx next | prev
    omarchy-shell hudfx status

## Requirements

None beyond Omarchy's built-in stack (Omarchy shell on Quickshell / Qt 6, Hyprland). Shaders ship precompiled.

## For plugin authors

`fx/` is a self-contained kit: drop `FxSurface { effect: "snow" }` inside any control. See `docs/EMBEDDING.md`.

## License

[MIT](LICENSE) © neshath
