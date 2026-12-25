#!/usr/bin/env python3
"""HUD FX "App buttons" helper.

Spawned by AppButtons.qml (one per shell). Finds the outlined button under the pointer in whatever app
window it is over and reports it on stdout, so the shell can fill that box with the active effect from a
click-through overlay:

  B x y w h r l the pointer is inside an outlined box; inner rect (inside the outline) and corner radius,
                logical px, global layout coordinates; l = 1 when the inside of the box is light
  N             the pointer is in no outlined box
  M x y         pointer position while a box is shown
  D / U         left button pressed / released

Boxes are found by looking at the pixels: when the pointer settles somewhere new, a small area around it
is captured with grim (kept in memory only, never written anywhere) and searched for a closed rectangle
outline around the pointer. Window positions and the pointer come from Hyprland's request socket.
Presses come from a non-consuming Hyprland mouse bind added at runtime (never written to a config file)
whose Lua function appends to a file under $XDG_RUNTIME_DIR/hudfx; the bind is disabled on exit.
No network, no root.
"""
import json
import os
import signal
import socket
import subprocess
import sys
import threading
import time

TERMINALS = {
    "foot", "footclient", "kitty", "alacritty", "com.mitchellh.ghostty", "ghostty",
    "org.wezfurlong.wezterm", "wezterm", "xterm", "konsole", "org.gnome.console",
    "org.gnome.terminal", "gnome-terminal-server", "tilix", "terminator", "st",
}
# Layers that mean an Omarchy shell panel is open (the pointer is then over the shell, not an app).
PANEL_LAYERS = {"omarchy-keyboard-panel"}
GRAB_W, GRAB_H = 360, 90          # half-size of the area captured around the pointer (logical px)
MIN_W, MAX_W, MIN_H, MAX_H = 24, 720, 18, 160   # under 18 px tall: switches, checkboxes (left alone)
TOL = 20                           # colour tolerance for "same outline colour"

RUNTIME = os.environ.get("XDG_RUNTIME_DIR") or "/run/user/%d" % os.getuid()
SIG = os.environ.get("HYPRLAND_INSTANCE_SIGNATURE", "")
HYPR = os.path.join(RUNTIME, "hypr", SIG)
OUT_DIR = os.path.join(RUNTIME, "hudfx")
CLICKS = os.path.join(OUT_DIR, "clicks")


def emit(line):
    try:
        sys.stdout.write(line + "\n")
        sys.stdout.flush()
    except (BrokenPipeError, ValueError):
        shutdown()


def hypr(cmd):
    """One request on Hyprland's request socket; returns the reply text ('' on failure)."""
    try:
        s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        s.settimeout(0.5)
        s.connect(os.path.join(HYPR, ".socket.sock"))
        s.sendall(cmd.encode())
        chunks = []
        while True:
            b = s.recv(65536)
            if not b:
                break
            chunks.append(b)
        s.close()
        return b"".join(chunks).decode("utf-8", "replace")
    except OSError:
        return ""


def hypr_json(cmd, default):
    try:
        return json.loads(hypr("j/" + cmd))
    except ValueError:
        return default


# ---- click bind -------------------------------------------------------------------------------
LUA_ALIVE = 'local function alive(k) return k ~= nil and tostring(k) ~= "HL.Keybind(expired)" end '


def lua_enable():
    p = CLICKS.replace("\\", "\\\\").replace('"', '\\"')
    w = 'function(c) return function() local f = io.open("%s", "a"); if f then f:write(c); f:close() end end end' % p
    return (
        LUA_ALIVE
        + "_G.hudfx_binds = _G.hudfx_binds or {}; local b = _G.hudfx_binds; local w = " + w + "; "
        + 'if not alive(b.press) then b.press = hl.bind("mouse:272", w("d\\n"), { non_consuming = true, transparent = true }) end; '
        + 'if not alive(b.release) then b.release = hl.bind("mouse:272", w("u\\n"), { release = true, non_consuming = true, transparent = true, ignore_mods = true }) end; '
        + "b.press:set_enabled(true); b.release:set_enabled(true)"
    )


LUA_DISABLE = (
    LUA_ALIVE
    + "local b = _G.hudfx_binds; if b then "
    + "if alive(b.press) then b.press:set_enabled(false) end; "
    + "if alive(b.release) then b.release:set_enabled(false) end end"
)


def binds(on):
    hypr("eval " + (lua_enable() if on else LUA_DISABLE))


# ---- Hyprland state ---------------------------------------------------------------------------
class State:
    def __init__(self):
        self.lock = threading.Lock()
        self.clients = []
        self.active_ws = set()
        self.panel_open = False
        self.dirty = True
        self.reloaded = False
        self.moved = False         # a window moved/resized/closed: the shown box may be stale


ST = State()


def refresh_hypr():
    clients = hypr_json("clients", [])
    monitors = hypr_json("monitors", [])
    panel_open = False
    lay = hypr_json("layers", {})
    for mon in lay.values() if isinstance(lay, dict) else []:
        for lvl in mon.get("levels", {}).values():
            for l in lvl:
                if l.get("namespace") in PANEL_LAYERS:
                    panel_open = True
    ws = set()
    for m in monitors if isinstance(monitors, list) else []:
        ws.add((m.get("activeWorkspace") or {}).get("id"))
        sp = (m.get("specialWorkspace") or {}).get("id")
        if sp:
            ws.add(sp)
    with ST.lock:
        ST.clients = clients if isinstance(clients, list) else []
        ST.active_ws = ws
        ST.panel_open = panel_open


def events_thread():
    while True:
        try:
            s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
            s.connect(os.path.join(HYPR, ".socket2.sock"))
            buf = b""
            while True:
                b = s.recv(4096)
                if not b:
                    break
                buf += b
                while b"\n" in buf:
                    line, buf = buf.split(b"\n", 1)
                    ev = line.split(b">>", 1)[0]
                    if ev == b"configreloaded":
                        ST.reloaded = True
                    if ev in (b"movewindow", b"movewindowv2", b"resizewindow", b"closewindow", b"workspace",
                              b"workspacev2", b"changefloatingmode", b"fullscreen", b"openwindow"):
                        ST.moved = True
                    ST.dirty = True
        except OSError:
            time.sleep(1.0)


def window_at(x, y):
    with ST.lock:
        cands = []
        for c in ST.clients:
            if not c.get("mapped", True) or c.get("hidden"):
                continue
            if (c.get("workspace") or {}).get("id") not in ST.active_ws:
                continue
            ax, ay = c.get("at", [0, 0])
            w, h = c.get("size", [0, 0])
            if ax <= x < ax + w and ay <= y < ay + h:
                cands.append(c)
    if not cands:
        return None
    full = [c for c in cands if c.get("fullscreen")]
    if full:
        return full[0]
    floating = [c for c in cands if c.get("floating")]
    pool = floating or cands
    return min(pool, key=lambda c: c.get("focusHistoryID", 99))


# ---- pixels -----------------------------------------------------------------------------------
def grab(x, y, w, h):
    """Captures a logical-px rect; returns (width, height, rgb bytes, scale) or None."""
    try:
        r = subprocess.run(["grim", "-t", "ppm", "-g", "%d,%d %dx%d" % (x, y, w, h), "-"],
                           capture_output=True, timeout=1.5)
    except (OSError, subprocess.SubprocessError):
        return None
    d = r.stdout
    if r.returncode != 0 or not d.startswith(b"P6"):
        return None
    # header: P6 <w> <h> <max> then one whitespace byte
    vals, i = [], 2
    while len(vals) < 3 and i < len(d):
        while i < len(d) and d[i:i + 1].isspace():
            i += 1
        if d[i:i + 1] == b"#":
            while i < len(d) and d[i:i + 1] != b"\n":
                i += 1
            continue
        j = i
        while j < len(d) and not d[j:j + 1].isspace():
            j += 1
        vals.append(int(d[i:j]))
        i = j
    iw, ih = vals[0], vals[1]
    px = d[i + 1:]
    if len(px) < iw * ih * 3:
        return None
    return iw, ih, px, iw / float(max(w, 1))


def find_box(img, cx, cy, py, vertical=False):
    """Closest closed rectangle outline around (cx, cy) in image px, found by
    scanning left along row py (the pointer's row, or a row just above the pointer's fingertip).
    Returns (left, top, right, bottom, thickness, radius) of the outline, inclusive, or None."""
    W, H, px, sc = img

    def col(x, y):
        i = (y * W + x) * 3
        return px[i], px[i + 1], px[i + 2]

    # With software cursors (VMs, some GPUs) the capture includes the pointer itself: a black hand with
    # a white outline whose fingertip is the hotspot. Its pixels are unknown, so line checks treat them
    # as matching and samples skip them. They are found as the black area touching the hotspot, grown
    # over the outline (and given up on if it is huge, i.e. the app itself is black there).
    cur = set()
    x0, x1 = max(0, cx - int(14 * sc)), min(W - 1, cx + int(22 * sc))
    y0_, y1_ = max(0, cy - int(3 * sc)), min(H - 1, cy + int(30 * sc))

    def black(xx, yy):
        r_, g_, b_ = col(xx, yy)
        return max(r_, g_, b_) < 14

    seeds = [(xx, yy) for yy in range(cy, min(H, cy + int(6 * sc) + 1))
             for xx in range(max(0, cx - int(3 * sc)), min(W, cx + int(3 * sc) + 1)) if black(xx, yy)]
    core, seen = [], set(seeds)
    while seeds:
        xx, yy = seeds.pop()
        core.append((xx, yy))
        for nx, ny in ((xx + 1, yy), (xx - 1, yy), (xx, yy + 1), (xx, yy - 1)):
            if x0 <= nx <= x1 and y0_ <= ny <= y1_ and (nx, ny) not in seen and black(nx, ny):
                seen.add((nx, ny))
                seeds.append((nx, ny))
    if len(core) > 420 * sc * sc:
        core = []
    grow = max(2, int(round(2 * sc)))
    for xx, yy in core:
        for ddy in range(-grow, grow + 1):
            for ddx in range(-grow, grow + 1):
                cur.add((xx + ddx, yy + ddy))

    def m(x, y):
        return (x, y) in cur


    def same(a, b, tol=TOL):
        return abs(a[0] - b[0]) <= tol and abs(a[1] - b[1]) <= tol and abs(a[2] - b[2]) <= tol

    def hrun(x0, y, c, xmax):
        x = x0
        while x + 1 < min(W, xmax) and (m(x + 1, y) or same(col(x + 1, y), c)):
            x += 1
        return x

    R = int(26 * sc)    # how far a rounded (or pill) corner can bend away from the straight edges

    def verify(xl, c):
        while xl - 1 >= 0 and same(col(xl - 1, py), c):      # outer column of a thick left edge
            xl -= 1
        # left side: a vertical run of the outline colour through the pointer's row
        y0 = py
        while y0 - 1 >= 0 and (m(xl, y0 - 1) or same(col(xl, y0 - 1), c)):
            y0 -= 1
        y1 = py
        while y1 + 1 < H and (m(xl, y1 + 1) or same(col(xl, y1 + 1), c)):
            y1 += 1
        if y1 - y0 + 1 < 4:
            return None
        real = sum(1 for yy in range(y0, y1 + 1) if not m(xl, yy))
        if real < 0.7 * (y1 - y0 + 1):
            return None
        # it must be a line, not the edge of a filled block: just inside differs from it
        inner_diff = 0
        samples = 0
        for yy in range(y0, y1 + 1, max(1, (y1 - y0) // 6)):
            samples += 1
            if m(min(W - 1, xl + 3), yy):
                inner_diff += 1
            elif not same(col(min(W - 1, xl + 3), yy), c, 14):
                inner_diff += 1
        if inner_diff * 2 < samples:
            return None
        # ... and the outside differs from it too (otherwise it is just background)
        outer_diff = 0
        for yy in range(y0, y1 + 1, max(1, (y1 - y0) // 6)):
            if xl - 2 >= 0 and (m(xl - 2, yy) or not same(col(xl - 2, yy), c, 18)):
                outer_diff += 1
        if outer_diff * 2 < samples:
            return None
        # top edge: a row of the same colour starting at (or just right of) the left line
        top = None
        for yt in range(y0, max(-1, y0 - R), -1):
            for s in range(xl, min(W, xl + R)):
                if same(col(s, yt), c):
                    e = hrun(s, yt, c, W)
                    real_t = sum(1 for xx in range(s, e + 1) if not m(xx, yt))
                    if e > cx and e - s >= 6 and real_t >= 0.6 * (e - s + 1):
                        top = (yt, s, e)
                    break
            if top:
                break
        if not top:
            return None
        yt, ts, te = top
        mid = (ts + te) // 2
        while yt - 1 >= 0 and same(col(mid, yt - 1), c):      # outer row of a thick top edge
            yt -= 1
        # right side: a vertical line of the colour just past the top edge's end
        right = None
        for xr in range(te, min(W, te + R)):
            if xr <= cx:
                continue
            run = 0
            real = 0
            for yy in range(y0, y1 + 1):
                if m(xr, yy):
                    run += 1
                elif same(col(xr, yy), c):
                    run += 1
                    real += 1
            unmasked = sum(1 for yy in range(y0, y1 + 1) if not m(xr, yy))
            if run >= (y1 - y0 + 1) * 0.8 and real >= min(4, (y1 - y0 + 1) // 2) and real >= 0.8 * unmasked:
                right = xr
                while right + 1 < W and same(col(right + 1, (y0 + y1) // 2), c):
                    right += 1
                break
        if right is None:
            return None
        # bottom edge
        bottom = None
        for yb in range(y1, min(H, y1 + R)):
            if yb <= cy:
                continue
            hits = 0
            n = 0
            for xx in range(ts, te + 1, max(1, (te - ts) // 12)):
                if m(xx, yb):
                    continue
                n += 1
                if same(col(xx, yb), c):
                    hits += 1
            if n >= 1 and hits >= n * 0.8:
                bottom = yb
                while bottom + 1 < H and same(col(mid, bottom + 1), c):
                    bottom += 1
                break
        if bottom is None:
            return None
        if not (xl < cx < right and yt < cy < bottom):
            return None
        # the left line spans most of the box (a letter stem doesn't) and the top edge stops at it
        if (y1 - y0 + 1) < 0.6 * (bottom - yt + 1):
            return None
        if xl - 2 >= 0 and (same(col(xl - 2, yt), c) or same(col(xl - 2, bottom), c)):
            return None
        # outline thickness (1..3) and corner radius
        t = 1 if not same(col(xl + 1, py), c) else (2 if not same(col(xl + 2, py), c) else 3)
        # corner radius: where the straight top edge begins, measured from the left edge
        k = 0
        while k < R and not same(col(xl + k, yt), c):
            k += 1
        radius = k if k < R else 0
        return xl, yt, right, bottom, t, radius

    def near(a, b):
        return same(a, b, 70)

    def verify_v(yt, c, qx):
        """Box found from a horizontal top edge at row yt (for pills and strongly rounded buttons)."""
        while yt - 1 >= 0 and same(col(qx, yt - 1), c):
            yt -= 1
        ts = te = qx                  # the straight top edge, anti-aliased ends included
        while ts - 1 >= 0 and (m(ts - 1, yt) or same(col(ts - 1, yt), c, 40)):
            ts -= 1
        while te + 1 < W and (m(te + 1, yt) or same(col(te + 1, yt), c, 40)):
            te += 1
        if te - ts < 10:
            return None
        if sum(1 for xx in range(ts, te + 1) if not m(xx, yt)) < 0.7 * (te - ts + 1):
            return None
        # a line, not the top of a block: rows just outside and inside differ from it
        probe = [xx for xx in range(ts, te + 1, max(1, (te - ts) // 8)) if not m(xx, yt + 3)]
        if not probe or sum(1 for xx in probe if not same(col(xx, yt + 3), c, 14)) * 2 < len(probe):
            return None
        if yt >= 2 and sum(1 for xx in probe if not same(col(xx, yt - 2), c, 18)) * 2 < len(probe):
            return None
        # bottom edge: same colour below the pointer, spanning the same columns
        bottom = None
        for yb in range(cy + 1, min(H, cy + int(MAX_H * sc))):
            inset = (te - ts) // 10
            pts = [xx for xx in range(ts + inset, te - inset + 1, max(1, (te - ts) // 12)) if not m(xx, yb)]
            if len(pts) >= 3 and sum(1 for xx in pts if same(col(xx, yb), c, 40)) >= 0.8 * len(pts):
                bottom = yb
                break
        if bottom is None:
            return None
        while bottom + 1 < H and same(col((ts + te) // 2, bottom + 1), c):
            bottom += 1
        # rounded ends: on the middle row, the outline colour within R of the straight edges' ends
        ym = (yt + bottom) // 2
        xl = next((xx for xx in range(ts, max(-1, ts - R), -1) if not m(xx, ym) and near(col(xx, ym), c)), None)
        xr = next((xx for xx in range(te, min(W, te + R)) if not m(xx, ym) and near(col(xx, ym), c)), None)
        if xl is None or xr is None or not (xl < cx < xr and yt < cy < bottom):
            return None

        def vrun(xx):
            n = 0
            for yy in range(yt, bottom + 1):
                if near(col(xx, yy), c):
                    n += 1
            return n
        # a round end is a short curve; a long straight side belongs to a neighbouring box
        if vrun(xl) > 0.6 * (bottom - yt + 1) or vrun(xr) > 0.6 * (bottom - yt + 1):
            return None
        t = 1 if not same(col((ts + te) // 2, yt + 1), c) else 2
        return xl, yt, xr, bottom, t, ts - xl

    def fits(b, c, pill=False):
        l, t, rt, bt, th, rad = b
        w = (rt - l + 1) / sc
        h = (bt - t + 1) / sc
        if not (MIN_W <= w <= MAX_W and MIN_H <= h <= MAX_H):
            return False
        if pill and (h > 64 or rad < 0.25 * (bt - t + 1)):
            return False
        # an outline, not a filled block: just inside each edge is a different colour from the line
        d = th + 2
        ok = 0
        xs = range(l + rad + 2, rt - rad - 1, max(1, (rt - l) // 10))
        ys = range(t + rad // 2 + d, bt - rad // 2 - d + 1, max(1, (bt - t) // 6))
        if pill:                      # round ends: only the middle rows reach the outermost columns
            ys = range((t + bt) // 2 - 1, (t + bt) // 2 + 2)
        lx, rx = l, rt
        # (inside sample, edge pixel next to it)
        for pairs in ([((xx, t + d), (xx, t)) for xx in xs],
                      [((xx, bt - d), (xx, bt)) for xx in xs],
                      [((lx + d, yy), (lx, yy)) for yy in ys],
                      [((rx - d, yy), (rx, yy)) for yy in ys]):
            pairs = [(q, e) for q, e in pairs if 0 <= q[0] < W and 0 <= q[1] < H and not m(*q) and not m(*e)]
            if not pairs:
                ok += 1
                continue
            good = sum(1 for q, e in pairs if not same(col(*q), c) and not same(col(*q), col(*e)))
            if good >= 0.7 * len(pairs):
                ok += 1
        return ok == 4

    scale = img[3]
    if vertical:
        # scan up from the pointer's column, or from columns beside it when it is over a round end
        for qx in (cx, cx + int(14 * sc), cx - int(14 * sc), cx + int(28 * sc), cx - int(28 * sc)):
            if not 0 <= qx < W:
                continue
            for y in range(cy - 1, max(0, cy - int(64 * sc)) - 1, -1):
                if m(qx, y):
                    continue
                c = col(qx, y)
                if same(c, col(qx, y + 1), 16):
                    continue
                b = verify_v(y, c, qx)
                if b is not None and fits(b, c, pill=True):
                    return b
        return None
    for x in range(cx - 1, max(0, cx - int(GRAB_W * scale)) - 1, -1):
        if m(x, py):
            continue
        c = col(x, py)
        if same(c, col(x + 1, py), 16):
            continue
        b = verify(x, c)
        if b is not None and fits(b, c):
            return b
    return None


def find_box_v(img, cx, cy):
    """Fallback for pills: scan up from the pointer to a top edge, then close the box."""
    return find_box(img, cx, cy, cy, vertical=True)


def detect(x, y, win):
    """Outlined box around logical (x, y) inside window `win`; returns (x, y, w, h, r) inner, or None."""
    ax, ay = win.get("at", [0, 0])
    ww, wh = win.get("size", [0, 0])
    gx0 = max(ax, x - GRAB_W)
    gy0 = max(ay, y - GRAB_H)
    gx1 = min(ax + ww, x + GRAB_W)
    gy1 = min(ay + wh, y + GRAB_H)
    if gx1 - gx0 < 20 or gy1 - gy0 < 14:
        return None
    img = grab(gx0, gy0, gx1 - gx0, gy1 - gy0)
    if img is None:
        return None
    s = img[3]
    cx = int((x - gx0) * s)
    cy = int((y - gy0) * s)
    if not (1 <= cx < img[0] - 1 and 1 <= cy < img[1] - 1):
        return None
    b = None
    for py in (cy - int(6 * s), cy, cy - int(10 * s)):
        if 1 <= py < img[1] - 1:
            b = find_box(img, cx, cy, py)
            if b is not None:
                break
    if b is None:
        b = find_box_v(img, cx, cy)
    if b is None:
        return None
    l, t, r, bt, th, rad = b
    ix = gx0 + (l + th) / s
    iy = gy0 + (t + th) / s
    iw = (r - l + 1 - 2 * th) / s
    ih = (bt - t + 1 - 2 * th) / s
    # light or dark inside? (an effect's added light vanishes on a light button, so it is drawn as ink)
    W, px = img[0], img[2]
    lum, n = 0.0, 0
    for k in range(1, 9):
        xx = l + th + 2 + rad // 2 + (r - l - 2 * th - 4 - rad) * k // 9
        for yy in (t + th + 2, bt - th - 2):
            i = (yy * W + xx) * 3
            lum += 0.2126 * px[i] + 0.7152 * px[i + 1] + 0.0722 * px[i + 2]
            n += 1
    light = 1 if n and lum / n > 150 else 0
    return ix, iy, iw, ih, max(0.0, (rad - th) / s), light


# ---- main loop --------------------------------------------------------------------------------
_stopping = False


def shutdown(*_):
    global _stopping
    if _stopping:
        return
    _stopping = True
    try:
        binds(False)
    finally:
        os._exit(0)


def read_clicks(pos):
    try:
        size = os.path.getsize(CLICKS)
    except OSError:
        return pos, ""
    if size < pos:
        pos = 0
    if size == pos:
        return pos, ""
    with open(CLICKS, "r") as f:
        f.seek(pos)
        data = f.read()
        pos = f.tell()
    if pos > 65536:
        open(CLICKS, "w").close()
        pos = 0
    return pos, data


def inside(rect, x, y):
    return rect is not None and rect[0] - 1 <= x < rect[0] + rect[2] + 1 and rect[1] - 1 <= y < rect[1] + rect[3] + 1


def main():
    if not SIG or not os.path.exists(os.path.join(HYPR, ".socket.sock")):
        sys.stderr.write("hudfx-apps: Hyprland not found\n")
        return 1
    os.makedirs(OUT_DIR, mode=0o700, exist_ok=True)
    open(CLICKS, "w").close()
    signal.signal(signal.SIGTERM, shutdown)
    signal.signal(signal.SIGINT, shutdown)
    signal.signal(signal.SIGHUP, shutdown)
    parent = os.getppid()
    binds(True)
    threading.Thread(target=events_thread, daemon=True).start()

    pos = 0
    last_xy = None
    last_move = 0.0
    shown = None            # inner rect of the box being shown
    last_try_xy = None
    last_try = 0.0
    tries_here = 0
    pressed = False
    last_refresh = 0.0
    while True:
        now = time.monotonic()
        if os.getppid() != parent:
            shutdown()
        if ST.reloaded:
            ST.reloaded = False
            binds(True)
        if ST.dirty or now - last_refresh > 2.0:
            ST.dirty = False
            last_refresh = now
            refresh_hypr()

        try:
            cp = json.loads(hypr("j/cursorpos"))
            x, y = int(cp["x"]), int(cp["y"])
        except (ValueError, KeyError, TypeError):
            time.sleep(0.1)
            continue
        moved = (x, y) != last_xy
        if moved:
            last_xy = (x, y)
            last_move = now

        c = window_at(x, y)
        excluded = ST.panel_open or c is None or c.get("fullscreen") \
            or str(c.get("class", "")).lower() in TERMINALS

        if ST.moved:
            ST.moved = False
            if shown is not None and not pressed:
                shown = None
                emit("N")
            last_try_xy = None

        if not pressed:
            if excluded:
                if shown is not None:
                    shown = None
                    emit("N")
            elif not inside(shown, x, y):
                if shown is not None:
                    shown = None
                    emit("N")
                # look once the pointer settles (or every 150 ms while it keeps moving)
                settled = now - last_move > 0.05
                far = last_try_xy is None or abs(x - last_try_xy[0]) + abs(y - last_try_xy[1]) > 4
                # apps animate their own hover state, so look again a few times while it settles
                again = not far and settled and tries_here < 4 and now - last_try > 0.25
                if (far and (settled or now - last_try > 0.15)) or again:
                    tries_here = 1 if far else tries_here + 1
                    last_try_xy = (x, y)
                    last_try = now
                    box = detect(x, y, c)
                    if box is not None and inside(box, x, y):
                        shown = box
                        emit("B %.1f %.1f %.1f %.1f %.1f %d" % box)
                        emit("M %d %d" % (x, y))
        if moved and shown is not None:
            emit("M %d %d" % (x, y))

        pos, data = read_clicks(pos)
        for ch in data:
            if ch == "d" and not pressed:
                pressed = True
                if shown is not None:
                    emit("D")
            elif ch == "u" and pressed:
                pressed = False
                emit("U")
                last_try_xy = None      # the app may have redrawn: look again

        busy = shown is not None or pressed or now - last_move < 0.6
        time.sleep(1 / 60 if busy else 1 / 20)


if __name__ == "__main__":
    try:
        sys.exit(main() or 0)
    except KeyboardInterrupt:
        shutdown()
