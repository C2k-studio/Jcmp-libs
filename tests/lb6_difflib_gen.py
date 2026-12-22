# Cases for tests/difflib_test.jex: GNU diff -u (diffutils 3.12) is the reference. Each case is two files whose lines are all different from each other and whose common lines keep their order
# (so the longest common subsequence is only one and every correct diff is the same text); the file of each case is written to a temporary folder and `diff -u --label A --label B -U n` is run
# for n = 3, 1, 0. A line of the fixture: case HEX_A HEX_B U3 U1 U0 (each a hex text, "." for empty).
# Usage: python3 -I tests/lb6_difflib_gen.py > tests/fixtures/difflib_cases.txt
import random, subprocess, tempfile, os, sys
rnd = random.Random(77)
words = ["alpha", "beta", "gamma", "delta", "epsilon", "zeta", "eta", "theta", "iota", "kappa", "lambda", "mu", "nu", "xi", "omicron", "pi", "rho", "sigma", "tau", "upsilon", "phi", "chi", "psi", "omega", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "thai ก", "tab\tinside", " leading space", "trailing space ", "-dash", "+plus", "@@ at", "x"]
d = tempfile.mkdtemp()
def run(a, b, n):
    open(os.path.join(d, "a"), "w").write("".join(l + "\n" for l in a)); open(os.path.join(d, "b"), "w").write("".join(l + "\n" for l in b))
    r = subprocess.run(["diff", "-u%d" % n, "--label", "A", "--label", "B", os.path.join(d, "a"), os.path.join(d, "b")], capture_output=True, text=True)
    return r.stdout
def hx(s): return s.encode().hex() or "."
cases = []
cases.append(([], [])); cases.append((["a"], [])); cases.append(([], ["a"])); cases.append((["a"], ["b"])); cases.append((["a", "b", "c"], ["a", "b", "c"]))
for _ in range(120):
    n = rnd.randint(0, 14); a = rnd.sample(words, n); b = []
    pool = [w for w in words if w not in a]; rnd.shuffle(pool)
    for line in a:
        r = rnd.random()
        if r < 0.15: continue                                  # taken out
        if r < 0.30 and pool: b.append(pool.pop())             # put in before
        if r < 0.40 and pool: b.append(pool.pop()); continue   # changed (the line is replaced)
        b.append(line)
    if rnd.random() < 0.3 and pool: b.append(pool.pop())
    cases.append((a, b))
for a, b in cases:
    print("case", hx("\n".join(a)), hx("\n".join(b)), len(a), len(b), hx(run(a, b, 3)), hx(run(a, b, 1)), hx(run(a, b, 0)))
# lists with many equal lines (several longest common subsequences): only the distance (lines taken out + put in = len(a) + len(b) - 2 * LCS, by the table of dynamic programming) is checked
def lcs(a, b):
    t = [[0] * (len(b) + 1) for _ in range(len(a) + 1)]
    for i in range(len(a) - 1, -1, -1):
        for j in range(len(b) - 1, -1, -1):
            t[i][j] = t[i + 1][j + 1] + 1 if a[i] == b[j] else max(t[i + 1][j], t[i][j + 1])
    return t[0][0]
for _ in range(80):
    a = [rnd.choice("abc") for _ in range(rnd.randint(0, 25))]; b = [rnd.choice("abcd") for _ in range(rnd.randint(0, 25))]
    print("dist", hx("\n".join(a)), hx("\n".join(b)), len(a), len(b), len(a) + len(b) - 2 * lcs(a, b))
