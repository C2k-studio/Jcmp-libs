#!/usr/bin/env python3
"""CliScreen of <cli>: scripts of windows, text and fills (overlapping windows, windows partly outside the screen, wide letters, Thai marks, clipped titles, bodies longer than the window, colours) are played by the library and
by a model written here from the rules in the header (a cell grid; a window is the box of the style, the title as " title " from column x + 2, the body lines from x + 2 clipped to the inner width with an ellipsis, the last
visible line ending in " …" when there are more lines than rows; the later drawing is on top). The text that render() gives is decoded (colour codes ESC[0m and ESC[0;Nm) into a grid and the grids must be equal cell for cell,
with the colour of each cell. Run: python3 -I tests/cli_screen_test.py   (the last line is PASS n/n)"""
import os, random, re, subprocess, sys, tempfile, unicodedata
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="cliscr"); exe = os.path.join(tmp, "probe")
r = subprocess.run([jc, os.path.join(here, "cli_screen_probe.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
def cw(ch):
    if unicodedata.combining(ch) or unicodedata.category(ch) in ("Mn", "Me", "Cf"): return 0
    return 2 if unicodedata.east_asian_width(ch) in ("W", "F") else 1
def tw(s): return sum(cw(c) for c in s)
STY = {"single": "┌┐└┘─│", "double": "╔╗╚╝═║", "round": "╭╮╰╯─│", "heavy": "┏┓┗┛━┃", "ascii": "++++-|"}
class Model:
    def __init__(s, w, h): s.w, s.h = w, h; s.g = [[(" ", "") for _ in range(w)] for _ in range(h)]; s.style, s.colour = "single", ""
    def put(s, x, y, ch, col):
        if 0 <= x < s.w and 0 <= y < s.h:
            old = s.g[y][x][0]
            if old == "" and x > 0: s.g[y][x - 1] = (" ", s.g[y][x - 1][1])       # the second half of a wide letter is overwritten: the first half becomes a blank
            if old and cw(old[0]) == 2 and x + 1 < s.w and s.g[y][x + 1][0] == "": s.g[y][x + 1] = (" ", s.g[y][x + 1][1])
            s.g[y][x] = (ch, col)
    def text(s, x, y, t, col):
        last = None
        for ch in t:
            w = cw(ch)
            if w == 0:
                if last is not None: s.g[last[1]][last[0]] = (s.g[last[1]][last[0]][0] + ch, s.g[last[1]][last[0]][1])
                continue
            last = (x, y) if (0 <= x < s.w and 0 <= y < s.h) else None
            if w == 2 and (x < 0 or x + 1 >= s.w): s.put(x, y, " ", col); s.put(x + 1, y, " ", col)
            else:
                s.put(x, y, ch, col)
                if w == 2: s.put(x + 1, y, "", col)
            x += w
    def fill(s, x, y, w, h, ch, col):
        for yy in range(y, y + h):
            for xx in range(x, x + w): s.put(xx, yy, ch, col)
    def clip(s, t, n):
        if n <= 0: return ""
        if tw(t) <= n: return t
        o = ""; u = 0
        for ch in t:
            if u + cw(ch) > n - 1: break
            o += ch; u += cw(ch)
        return o + "…"
    def window(s, x, y, w, h, title, body):
        w = max(w, 6); h = max(h, 3); c = STY[s.style]; col = s.colour
        s.fill(x, y, w, h, " ", "")
        s.put(x, y, c[0], col); s.put(x + w - 1, y, c[1], col); s.put(x, y + h - 1, c[2], col); s.put(x + w - 1, y + h - 1, c[3], col)
        for i in range(1, w - 1): s.put(x + i, y, c[4], col); s.put(x + i, y + h - 1, c[4], col)
        for j in range(1, h - 1): s.put(x, y + j, c[5], col); s.put(x + w - 1, y + j, c[5], col)
        if title: s.text(x + 2, y, " " + s.clip(title, w - 7) + " ", col)
        lines = []
        for para in body.split("\n"):
            cur = ""
            for word in para.split(" "):
                if cur == "": cur = word
                elif tw(cur) + 1 + tw(word) <= w - 4: cur += " " + word
                else: lines.append(cur); cur = word
            lines.append(cur)
        room = h - 2
        for j in range(min(room, len(lines))):
            t = lines[j]
            if j == room - 1 and len(lines) > room: t = lines[j] + " …"
            s.text(x + 2, y + 1 + j, s.clip(t, w - 4), "")
def decode(text, w, h):
    rows = text.split("\n"); g = []
    for row in rows:
        cells = []; col = ""; i = 0
        while i < len(row):
            m = re.match(r"\x1b\[(0|0;[0-9;]+)m", row[i:])
            if m: col = "" if m.group(1) == "0" else m.group(1)[2:]; i += m.end(); continue
            ch = row[i]; i += 1
            if cw(ch) == 0 and cells: cells[-1] = (cells[-1][0] + ch, cells[-1][1]); continue
            cells.append((ch, col))
            if cw(ch) == 2: cells.append(("", col))
        g.append(cells)
    return g
rnd = random.Random(6); H = lambda s: s.encode().hex() or "."
titles = ["", "Files", "สถานะ", "日本語", "a long title for a small window", "😀"]
bodies = ["", "one", "one\ntwo\nthree", "a\nb\nc\nd\ne\nf\ng\nh", "สวัสดี 日本語\nok", "averyveryverylongwordthatcannotfitinthewindowatall", "x😀y\nz"]
n = bad = 0
for case in range(60):
    w, h = rnd.choice([(20, 6), (40, 12), (30, 8), (12, 5)])
    steps = []; m = Model(w, h)
    for _ in range(rnd.randrange(1, 7)):
        kind = rnd.choice(["look", "window", "window", "text", "fill"])
        if kind == "look":
            st, c = rnd.choice(list(STY)), rnd.choice(["", "36", "1;33", "31"]); m.style, m.colour = st, c; steps.append("look %s %s" % (st, c or "."))
        elif kind == "window":
            x, y, ww, hh = rnd.randrange(-5, w), rnd.randrange(-3, h), rnd.randrange(3, 30), rnd.randrange(2, 12)
            t, b = rnd.choice(titles), rnd.choice(bodies); m.window(x, y, ww, hh, t, b); steps.append("window %d %d %d %d %s %s" % (x, y, ww, hh, H(t), H(b)))
        elif kind == "text":
            x, y, t, c = rnd.randrange(-6, w), rnd.randrange(-2, h), rnd.choice(["hello", "สวัสดี", "日本語テスト", "a😀b", "ก็", ""]), rnd.choice(["", "1", "32"]); m.text(x, y, t, c); steps.append("text %d %d %s %s" % (x, y, H(t), c or "."))
        else:
            x, y, ww, hh, ch, c = rnd.randrange(-3, w), rnd.randrange(-3, h), rnd.randrange(0, 15), rnd.randrange(0, 6), rnd.choice(["#", ".", "·"]), rnd.choice(["", "34"]); m.fill(x, y, ww, hh, ch, c); steps.append("fill %d %d %d %d %s %s" % (x, y, ww, hh, H(ch), c or "."))
    path = os.path.join(tmp, "s.txt"); open(path, "w").write("\n".join(steps) + "\n")
    hx = subprocess.run([exe, path, str(w), str(h)], capture_output=True, text=True).stdout.strip()
    got = decode(bytes.fromhex(hx).decode("utf-8"), w, h)
    n += 1
    want = [[c for c in row] for row in m.g]
    if got != want:
        bad += 1
        for y in range(h):
            if got[y] != want[y]: print("FAIL case", case, "row", y, "\n got ", "".join(c[0] for c in got[y]), "\n want", "".join(c[0] for c in want[y]), "\n", steps); break
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
