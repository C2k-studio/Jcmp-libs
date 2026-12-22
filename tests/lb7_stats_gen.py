# Cases for tests/stats_more_test.jex: numpy (var ddof=1, percentile, unique, corrcoef, polyfit, convolve, histogram, cumsum, sort) on 40 random lists.
# Usage: python3 -I tests/lb7_stats_gen.py > tests/fixtures/stats_cases.txt   (needs numpy)
import numpy as np, random
rnd = random.Random(5)
F = lambda x: "%.12f" % float(x)
def L(a): return ",".join(F(x) for x in a) or "-"
for t in range(40):
    n = rnd.choice([1, 2, 3, 5, 8, 20, 50])
    xs = [round(rnd.uniform(-50, 50), rnd.choice([0, 1, 3])) for _ in range(n)]
    ys = [round(x * rnd.uniform(-2, 2) + rnd.uniform(-10, 10), 2) for x in xs]
    a = np.array(xs); b = np.array(ys)
    sv = float(np.var(a, ddof=1)) if n > 1 else 0.0
    vals, counts = np.unique(a, return_counts=True); mode = float(vals[np.argmax(counts)])
    cor = float(np.corrcoef(a, b)[0, 1]) if n > 1 and np.std(a) > 0 and np.std(b) > 0 else 0.0
    cov = float(np.mean((a - a.mean()) * (b - b.mean())))
    sd = float(np.std(a)); sk = float(np.mean(((a - a.mean()) / sd) ** 3)) if sd > 0 else 0.0
    if n >= 2 and np.var(a) > 0: bb, aa = np.polyfit(a, b, 1)
    else: aa = bb = 0.0
    w = rnd.choice([1, 2, 3]); ma = np.convolve(a, np.ones(w) / w, 'valid') if w <= n else np.array([])
    hist = np.histogram(a, bins=5, range=(-50, 50))[0]
    ps = [0, 10, 25, 50, 90, 100, 33.3]
    print("case|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%d|%s|%s|%s|%s" % (L(xs), L(ys), F(sv), F(sv ** 0.5), ",".join(F(np.percentile(a, p)) for p in ps), F(mode), F(cov), F(cor), F(sk), F(aa), F(bb), w, L(ma), ",".join(map(str, hist)), L(np.cumsum(a)), L(np.sort(a))))
