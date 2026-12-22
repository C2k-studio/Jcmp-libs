#!/usr/bin/env python3
"""The unified diff of <difflib> must be accepted by GNU patch and turn a into b, also for lists with many equal lines or moved lines (where the diff is not the same text as GNU diff's but
is as short): 100 random pairs, contexts 0, 1 and 3, and the cases of an empty side. A program is built that prints Difflib::unified of two files given as arguments.
Run: JCMP=path python3 -I tests/difflib_patch_test.py   (the last line is PASS n/n)"""
import os, random, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
d = tempfile.mkdtemp()
src = os.path.join(d, "u.jex")
open(src, "w").write('''#import <stdlib>
#import <difflib>
fnv main() {
    String[] a = Env::args();
    String ta = Fs::read_text(a[1]).unwrap();
    String tb = Fs::read_text(a[2]).unwrap();
    jout << Difflib::unified(Difflib::lines(ta), Difflib::lines(tb), "a", "b", a[3].to_int());
}
''')
b = subprocess.run([jc, src, "-o", os.path.join(d, "u")], capture_output=True, text=True, env=env)
if b.returncode: print("FAILED build:", b.stderr[:300]); sys.exit(1)
rnd = random.Random(5); n = bad = 0
def check(name, a, bb, ctx):
    global n, bad
    fa = os.path.join(d, "fa"); fb = os.path.join(d, "fb"); fp = os.path.join(d, "fp")
    open(fa, "w").write("".join(l + "\n" for l in a)); open(fb, "w").write("".join(l + "\n" for l in bb))
    r = subprocess.run([os.path.join(d, "u"), fa, fb, str(ctx)], capture_output=True, text=True)
    n += 1
    if a == bb:
        if r.stdout != "": bad += 1; print("FAIL", name, "equal files must give an empty diff")
        return
    open(fp, "w").write(r.stdout)
    out = os.path.join(d, "out")
    p = subprocess.run(["patch", "-s", "-o", out, fa, fp], capture_output=True, text=True)
    if p.returncode != 0: bad += 1; print("FAIL", name, "patch refused:", p.stdout[:120], p.stderr[:120]); return
    if open(out).read() != open(fb).read(): bad += 1; print("FAIL", name, "patch gave another file"); return
    # the diff is as short as GNU diff's (the number of - and + lines)
    g = subprocess.run(["diff", "-u0", fa, fb], capture_output=True, text=True).stdout
    mine = sum(1 for l in r.stdout.split("\n") if l[:1] in "+-" and not l.startswith(("---", "+++")))
    gnu = sum(1 for l in g.split("\n") if l[:1] in "+-" and not l.startswith(("---", "+++")))
    n += 1
    if mine != gnu: bad += 1; print("FAIL", name, "changed lines", mine, "against GNU diff", gnu)
for i in range(100):
    k = rnd.choice(["ab", "abc", "abcdef", "abcdefghij"])
    a = [rnd.choice(k) for _ in range(rnd.randint(0, 30))]
    bb = list(a)
    for _ in range(rnd.randint(0, 8)):
        op = rnd.random()
        if op < 0.35 and bb: del bb[rnd.randrange(len(bb))]
        elif op < 0.7: bb.insert(rnd.randint(0, len(bb)), rnd.choice(k))
        elif bb and len(bb) > 1: x = rnd.randrange(len(bb)); y = rnd.randrange(len(bb)); bb[x], bb[y] = bb[y], bb[x]
    check("random %d" % i, a, bb, rnd.choice([0, 1, 3]))
check("empty to something", [], ["x", "y"], 3)
check("something to empty", ["x", "y"], [], 3)
check("equal", ["x"], ["x"], 3)
check("one line to another", ["x"], ["y"], 3)
check("a long file with one change in the middle", [str(i) for i in range(200)], [str(i) if i != 100 else "changed" for i in range(200)], 3)
print("PASS %d/%d" % (n, n) if bad == 0 else "FAILED %d of %d" % (bad, n))
sys.exit(1 if bad else 0)
