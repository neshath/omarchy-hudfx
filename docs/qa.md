# HUD FX · QA checklist (M6)

Run in the `omarchy-dev` VM: Omarchy 4.5.0-3, Quickshell 0.3.2, Hyprland 0.56, 1280×800 @ 75 Hz, VirGL.
Date: 2026-12-24. Screenshots are in `docs/screens/`.

## Install and lifecycle
- ⏳ `omarchy plugin add <repo-url> --enable`: needs the public repo, so it runs in the M7 fresh-VM test.
- ✅ The panel opens from the bar widget, from `omarchy-shell hudfx open` and from `shell summon`. Escape closes it (`qa-live-retint-reduce-motion-keyboard-esc.png`, last frame). Clicking outside is handled by Omarchy's own `KeyboardPanel`.
- ✅ Disable removes the `hudfx` IPC target and the widget, and leaves no clocks. Re-enable returns an identical `status` JSON.
- ✅ Shell restart: settings preserved, one `hudfx` target, nothing duplicated.
- ⏳ `omarchy plugin remove`: runs in the M7 fresh-VM test. The plugin writes only `~/.config/omarchy/hudfx.json`.

## Effects (all 28)
- ✅ Hover reveals from the entry point, leave retracts, click reacts at the cursor, and hold fills, fires once and cancels on early release. Covered by the scripted autoplay for every effect (contact sheets `m4-*.png` and earlier milestone sheets).
- ✅ Never draws outside the control: checked with `decoration:rounding = 12` (set at runtime, then restored) in `qa-rounded-corners.png`; at radius 0 the rect clip applies.
- ✅ The label stays readable: effects either sit under the label or pull its colour (`labelMix`).
- ✅ Compared with `reference/stills/<id>/` while porting each effect.

## Themes
- ✅ Tokyo Night, Catppuccin Latte (light) and Everforest, both pages (`m5-hud-themes.png`, `m5-studio-themes.png`).
- ✅ Nord, Gruvbox, Catppuccin, Rose Pine, Flexoki Light and Jade Horse (`qa-themes-6.png`).
- ✅ A theme switch with the panel open re-tints live: Jade Horse → Tokyo Night in `qa-live-retint-…png`, frames 1–2.

## Bars and displays
- ⏳ Vertical and transparent bars: these are set in `~/.config/omarchy/shell.json`, which needs the owner's OK to change.
- ✅ Fractional scale 1.25 (runtime `hl.monitor`, restored to 1): edges stay crisp. A short screen (640 logical px) scrolls the page, and keyboard focus scrolls into view (`qa-scale-1.25-scroll.png`).
- n/a Two monitors: the VM has one output.

## Performance and comfort
- ✅ Idle = 0 fps on every surface (debugHud readout). Panel hidden = effects unloaded; shell CPU 0.0 %.
- ✅ Three effects revealed plus one hold (debugHud `S` stress key): 60–61 fps per surface at the 60 setting (`qa-fps-cap.png`). Shell CPU: 17–34 % of one core under VirGL, depending on the effect (Snow is highest).
- ✅ The 30 fps setting gives 30–31 fps. Fixed in M6: the cap used to drop the remainder, so a 75 Hz display got 38 and 26 fps.
- ✅ `reduceMotion`: a calm tint reveal only, no particles (`qa-live-…png`, frame 3).
- ✅ The keyboard reaches every control. Focus is visible (accent border plus the effect's reveal), Enter activates, and holding Space works as a hold (`m5-now-playing-keyboard.png`, `m5-calendar-keyboard.png`, `qa-live-…png` frames 4–5).

## Safety and hygiene
- ✅ No network, no sudo, no `Process`/exec. Writes only `hudfx.json`.
- ✅ `tools/preflight.sh` is green (with `/usr/lib/qt6/bin` on PATH for qmllint); no symlinks.
- ✅ Five-minute scripted session (every effect's demo, both pages, media, keyboard, pack switches): **0 HUD FX warnings**, no crash. The first run showed `ImageParticle: Too many particles` from Stardust. Cause: a cursor-speed spike on leave jumps. Fixed by computing velocity only from moves inside the control and capping every emitter.
