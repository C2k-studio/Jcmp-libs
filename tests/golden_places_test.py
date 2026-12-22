#!/usr/bin/env python3
"""The reference pictures tests/golden/*.ppm are a record of what SoftCanvas drew when somebody looked at them. This test checks them against a hand calculation that does not use the library:
the colours at places whose answer is known (the background, the inside of the box, the middle of the see-through circle, a point of the thick line, the overlaps of the translucent boxes: the blend
source * a + background * (1 - a) worked with whole numbers, 1 off allowed for the rounding), and that the text picture holds only the colours of the text and the background.
Run: python3 -I tests/golden_places_test.py   (the last line is PASS n/n)"""
import os, sys
here = os.path.dirname(os.path.abspath(__file__))
def load(name):
    d = open(os.path.join(here, "golden", name + "_64x48.ppm"), "rb").read()
    parts = d.split(b"\n", 3)
    assert parts[0] == b"P6" and parts[1] == b"64 48" and parts[2] == b"255", name
    return parts[3]
def px(img, x, y): i = (y * 64 + x) * 3; return tuple(img[i:i + 3])
def blend(src, a, dst): return tuple(round((s * a + d * (255 - a)) / 255) for s, d in zip(src, dst))
n = bad = 0
def check(what, got, want, tol=1):
    global n, bad
    n += 1
    if any(abs(g - w) > tol for g, w in zip(got, want)): bad += 1; print("FAIL", what, "got", got, "want", want)
BG = (10, 20, 40)
s = load("shapes")
check("shapes: the background at (2, 2)", px(s, 2, 2), BG)
check("shapes: the inside of the box (x 8..32, y 6..18) at (16, 12)", px(s, 16, 12), (255, 200, 60))
check("shapes: the middle of the see-through circle (48, 18)", px(s, 48, 18), blend((255, 255, 255), 128, BG))
check("shapes: the inside of the triangle (20, 42)", px(s, 20, 42), (60, 220, 120), tol=2)
# the line is 2 dots wide and soft at its edge: its middle pixel is mostly red (the pixel centre is 0.4 of a dot from the line, so about 80% covered)
r, g, b = px(s, 32, 24); n += 1
if not (r > 150 and g < 60 and b < 60): bad += 1; print("FAIL shapes: the line at (32, 24) is not mostly red:", (r, g, b))
check("shapes: far from everything (60, 46) is background", px(s, 60, 46), BG)
t = load("text")
cols = {}
for i in range(0, len(t), 3): cols[tuple(t[i:i + 3])] = cols.get(tuple(t[i:i + 3]), 0) + 1
n += 1
extra = [c for c in cols if c not in {BG, (255, 255, 255), (255, 200, 60)}]
if extra: bad += 1; print("FAIL text: colours that are not the text or the background:", extra[:3])
n += 1
if cols.get((255, 255, 255), 0) < 20 or cols.get((255, 200, 60), 0) < 20: bad += 1; print("FAIL text: too few dots of text", cols)
a = load("alpha")
check("alpha: the red box alone, at (8, 8) (box 6.4..38.4): 25% red over the background", px(a, 8, 8), blend((255, 0, 0), 64, BG))
red_then_green = blend((0, 255, 0), 128, blend((255, 0, 0), 64, BG))
check("alpha: red and green over each other at (24, 20)", px(a, 24, 20), red_then_green)
check("alpha: far from the boxes (62, 2)", px(a, 62, 2), BG)
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
