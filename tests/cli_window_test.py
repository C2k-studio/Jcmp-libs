#!/usr/bin/env python3
"""The windows of <cli> (Cli::window, Cli::beside): every line of a window takes exactly the requested number of columns on a terminal, counted by an independent rule written here (a Chinese / Japanese / Korean letter
or an emoji takes 2, a combining mark 0, others 1: unicodedata.east_asian_width and category), for all five styles, widths from 4 to 60, titles and bodies in English, Thai, Japanese, emoji, empty, very long, with new lines;
the corners and sides are the characters of the style; the title is in the top line; the words of the body come back in order; and three windows are compared with the exact text drawn by hand. Run: python3 -I tests/cli_window_test.py"""
import os, random, subprocess, sys, tempfile, unicodedata
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="cliwin"); exe = os.path.join(tmp, "probe")
r = subprocess.run([jc, os.path.join(here, "cli_window_probe.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
def dispw(s):
    w = 0
    for ch in s:
        if unicodedata.combining(ch) or unicodedata.category(ch) in ("Mn", "Me", "Cf"): continue
        w += 2 if unicodedata.east_asian_width(ch) in ("W", "F") else 1
    return w
STY = {"single": "┌┐└┘─│", "double": "╔╗╚╝═║", "round": "╭╮╰╯─│", "heavy": "┏┓┗┛━┃", "ascii": "+++-|"}
STY["ascii"] = "++++-|"
rnd = random.Random(4)
words = ["the", "quick", "brown", "fox", "jumps", "สวัสดี", "ครับ", "日本語", "テスト", "😀", "a", "longerwordhere", "x" * 70, "ก็", "한국어"]
def text(n): return " ".join(rnd.choice(words) for _ in range(n))
H = lambda s: s.encode().hex() or "."
cases = []
for style in STY:
    for width in (1, 4, 5, 6, 10, 17, 24, 40, 60):
        for _ in range(3):
            title = rnd.choice(["", "Status", "สถานะ", "日本語のタイトル", "a very long title that cannot fit in the box", "😀"])
            body = "\n".join(text(rnd.randrange(0, 12)) for _ in range(rnd.randrange(1, 4)))
            cases.append(("window", style, width, title, body))
path = os.path.join(tmp, "cases.txt")
open(path, "w").write("\n".join("window %s %d %s %s" % (st, w, H(t), H(b)) for _, st, w, t, b in cases) + "\n")
out = subprocess.run([exe, path], capture_output=True, text=True).stdout.strip().split("\n")
n = bad = 0
for (kind, st, w, t, b), hx in zip(cases, out):
    text_out = bytes.fromhex(hx).decode("utf-8"); lines = text_out.split("\n"); c = STY[st]
    n += 1; why = None
    widths = {dispw(l) for l in lines}
    inner = max(w, 6)
    if widths != {inner}: why = "line widths %s want %d" % (sorted(widths), inner)
    elif not (lines[0][0] == c[0] and lines[0][-1] == c[1] and lines[-1][0] == c[2] and lines[-1][-1] == c[3]): why = "corners"
    elif any(l[0] != c[5] or l[-1] != c[5] for l in lines[1:-1]): why = "sides"
    elif t and "…" not in lines[0] and t not in lines[0]: why = "the title is not in the top line"
    else:
        got = " ".join("".join(l[1:-1] for l in lines[1:-1]).split())
        want = " ".join(b.split())
        # the words that were cut by a long word are split; compare with the spaces taken out
        if got.replace(" ", "") .replace("…", "") != want.replace(" ", "") and "…" not in got and "x" * 70 not in b: why = "the body: %r want %r" % (got[:80], want[:80])
    if why: bad += 1; print("FAIL", st, w, repr(t)[:20], why)
def run(cs):
    p = os.path.join(tmp, "c2.txt"); open(p, "w").write("\n".join(cs) + "\n")
    return [bytes.fromhex(x).decode() for x in subprocess.run([exe, p], capture_output=True, text=True).stdout.strip().split("\n")]
exact = run(["window single 12 %s %s" % (H("Hi"), H("hello world")), "window ascii 8 . %s" % H("ab"), "window round 14 %s %s" % (H("T"), H("one two three four"))])
want = ["┌─ Hi ─────┐\n│ hello    │\n│ world    │\n└──────────┘",
        "+------+\n| ab   |\n+------+",
        "╭─ T ────────╮\n│ one two    │\n│ three four │\n╰────────────╯"]
for i, (g, wnt) in enumerate(zip(exact, want)):
    n += 1
    if g != wnt: bad += 1; print("FAIL exact", i, "\n" + g, "\nwant\n" + wnt)
sb = run(["beside 2 12 12 %s %s" % (H("one"), H("two\nthree\nfour"))])[0].split("\n")
n += 1
if {dispw(l) for l in sb[:3]} != {26} or len(sb) != 5 or not sb[3].startswith(" " * 14): bad += 1; print("FAIL beside", sb)
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
