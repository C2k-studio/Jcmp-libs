#!/usr/bin/env python3
"""What the terminal receives from TermCanvas: the text of frame() for each golden scene is decoded by a small terminal written here (ESC[H, ESC[38;2;r;g;bm sets the top colour, ESC[48;2;r;g;bm the bottom,
the character U+2580 puts a cell: the top half in the foreground colour and the bottom half in the background colour, a new line goes to the next row) and the dots that come out must be the dots of the reference
pictures tests/golden/*.ppm (64 x 48), which were checked by hand in tests/golden_places_test.py. Run: python3 -I tests/termcanvas_frame_test.py   (the last line is PASS n/n)"""
import os, re, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="termframe"); exe = os.path.join(tmp, "probe")
r = subprocess.run([jc, os.path.join(here, "termcanvas_probe.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
out = subprocess.run([exe], capture_output=True, text=True).stdout.strip().split("\n")
def load(name):
    d = open(os.path.join(here, "golden", name + "_64x48.ppm"), "rb").read().split(b"\n", 3)[3]
    return [tuple(d[i:i + 3]) for i in range(0, len(d), 3)]
def decode(text, cols, rows):
    img = [None] * (cols * rows * 2); fg = bg = (0, 0, 0); x = y = 0; i = 0
    while i < len(text):
        c = text[i]
        if c == "\x1b":
            m = re.match(r"\x1b\[(?:(H)|(0)m|(38|48);2;(\d+);(\d+);(\d+)m)", text[i:])
            assert m, "unknown escape at %d" % i
            if m.group(1): x = y = 0
            elif m.group(2): fg = bg = None        # a reset: the terminal goes back to its own colours, so a cell drawn now has no colour
            elif m.group(3) == "38": fg = tuple(int(m.group(k)) for k in (4, 5, 6))
            else: bg = tuple(int(m.group(k)) for k in (4, 5, 6))
            i += m.end(); continue
        if c == "\n": x = 0; y += 1; i += 1; continue
        if c == "▀":
            img[(2 * y) * cols + x] = fg; img[(2 * y + 1) * cols + x] = bg; x += 1; i += 1; continue
        i += 1       # a reset code or another character at the end
    return img
n = bad = 0
for line in out:
    name, hx = line.split(" ")
    text = bytes.fromhex(hx).decode("utf-8")
    img = decode(text, 64, 24); ref = load(name)
    n += 1
    diff = [i for i in range(len(ref)) if img[i] != ref[i]]
    if diff: bad += 1; print("FAIL", name, len(diff), "dots differ, the first at", diff[0] % 64, diff[0] // 64, img[diff[0]], ref[diff[0]])
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
