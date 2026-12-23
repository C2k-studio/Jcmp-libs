#!/usr/bin/env python3
"""The lessons of docs/learn: the first ```jex block of each lesson is the same text as its file in examples/learn, it compiles, and the output of the program is the block under "The output is:" (written by hand
in the lesson from a calculation, not taken from the program). Run: python3 -I tests/learn_test.py   (the last line is PASS n/n)"""
import os, re, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="learn"); n = bad = 0
def check(what, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", what, str(extra)[:300])
for f in sorted(os.listdir(os.path.join(root, "docs", "learn"))):
    if re.match(r"\d\d-.*\.th\.md$", f):
        th = open(os.path.join(root, "docs", "learn", f)).read(); en = open(os.path.join(root, "docs", "learn", f[:-6] + ".md")).read()
        pat = (r"## Show.*?```jex\n(.*?)\n```", r"```text\n(.*?)\n```")
        check(f + " has the three parts", re.search(r"## Teach .*## Read .*## Show ", th, re.S) is not None)
        for q in pat: check(f + ": the same block as the English lesson", re.search(q, th, re.S) and re.search(q, en, re.S) and re.search(q, th, re.S).group(1) == re.search(q, en, re.S).group(1))
        continue
    if not re.match(r"\d\d-[^.]*\.md$", f): continue
    md = open(os.path.join(root, "docs", "learn", f)).read(); slug = f[:-3]
    code = re.search(r"## Show.*?```jex\n(.*?)\n```", md, re.S); out = re.search(r"The output is:\n\n```text\n(.*?)\n```", md, re.S)
    check(slug + " has a program and an output", bool(code and out))
    if not (code and out): continue
    check(slug + ": the block is the file of examples/learn", code.group(1) == open(os.path.join(root, "examples", "learn", slug + ".jex")).read().rstrip("\n"))
    exe = os.path.join(tmp, slug)
    r = subprocess.run([jc, os.path.join(root, "examples", "learn", slug + ".jex"), "-o", exe], env=env, capture_output=True, text=True)
    check(slug + " compiles", r.returncode == 0, r.stderr[-300:])
    if r.returncode: continue
    inp = re.search(r"Input: `([^`]*)`", md); stdin_text = inp.group(1).encode().decode("unicode_escape") if inp else ""
    runline = re.search(r"&& \./prog([^`]*)`", md); progargs = runline.group(1).split() if runline else []
    got = subprocess.run([exe] + progargs, input=stdin_text, capture_output=True, text=True, timeout=60, cwd=os.path.join(root, "examples", "learn")).stdout.rstrip("\n")
    check(slug + " prints the block", got == out.group(1), (got, out.group(1)))
    check(slug + " has a Next line or is the last", "Next:" in md)
    check(slug + " has the three parts Teach, Read, Show in this order", re.search(r"## Teach\n.*## Read\n.*## Show\n", md, re.S) is not None)
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
