# Cases for tests/metrics_test.jex: numpy computes the metrics from their definitions (scikit-learn's: a share with nothing to divide is 0, r2 of a constant is 1 or 0).
# Usage: python3 -I tests/lb6_metrics_gen.py > scratch/data_metrics.txt
import numpy as np, sys
rs = np.random.RandomState(12)
out = []
def il(a): return 'il("%s")' % ",".join(str(int(x)) for x in np.asarray(a).reshape(-1))
def dl(a): return 'dl("%s")' % ",".join(repr(float(x)) for x in np.asarray(a).reshape(-1))
def cls_case(name, t, g, k):
    cm = np.zeros((k, k), dtype=int)
    for a, b in zip(t, g): cm[a, b] += 1
    acc = float((np.array(t) == np.array(g)).mean())
    P = []; R = []; F = []
    for c in range(k):
        tp = cm[c, c]; col = cm[:, c].sum(); row = cm[c, :].sum()
        p = tp / col if col else 0.0; r = tp / row if row else 0.0
        f = 2 * p * r / (p + r) if p + r else 0.0
        P.append(p); R.append(r); F.append(f)
    out.append('    class_case("%s", %s, %s, %d, %r, %s, %s, %s, %s, %r);' % (name, il(t), il(g), k, acc, il(cm), dl(P), dl(R), dl(F), float(np.mean(F))))
t = rs.randint(0, 4, 40); g = np.where(rs.rand(40) < 0.7, t, rs.randint(0, 4, 40))
cls_case("4 classes, 40 items", t, g, 4)
t = rs.randint(0, 3, 30); g = np.where(t == 2, 0, t)            # class 2 is never guessed: its precision is 0 and the recall too
cls_case("a class that is never guessed", t, g, 3)
cls_case("all right", [0, 1, 2, 1, 0], [0, 1, 2, 1, 0], 3)
cls_case("all wrong", [0, 1, 0, 1], [1, 0, 1, 0], 2)
cls_case("one class that is not in the truth", [0, 0, 1, 1], [0, 2, 1, 1], 3)
cls_case("one item", [1], [1], 2)
def reg_case(name, y, p):
    y = np.array(y, dtype=float); p = np.array(p, dtype=float)
    mse = float(((y - p) ** 2).mean()); mae = float(np.abs(y - p).mean())
    tot = float(((y - y.mean()) ** 2).sum()); res = float(((y - p) ** 2).sum())
    r2 = (1.0 if res == 0 else 0.0) if tot == 0 else 1 - res / tot
    out.append('    reg_case("%s", %s, %s, %r, %r, %r, %r);' % (name, dl(y), dl(p), mse, mae, float(np.sqrt(mse)), r2))
y = rs.randn(30) * 3 + 1; reg_case("30 numbers with noise", y, y + rs.randn(30) * 0.5)
reg_case("a perfect guess", [1.0, 2.0, 3.0], [1.0, 2.0, 3.0])
reg_case("the mean guess gives r2 = 0", [1.0, 2.0, 3.0, 4.0], [2.5, 2.5, 2.5, 2.5])
reg_case("worse than the mean: r2 < 0", [1.0, 2.0, 3.0], [3.0, 2.0, 1.0])
reg_case("a constant y, perfect", [5.0, 5.0, 5.0], [5.0, 5.0, 5.0])
reg_case("a constant y, wrong", [5.0, 5.0, 5.0], [5.0, 6.0, 5.0])
reg_case("one number", [2.0], [3.0])
# log loss
for name, n, k in (("20 rows, 4 classes", 20, 4), ("3 rows, 2 classes", 3, 2)):
    z = rs.randn(n, k) * 2; pr = np.exp(z) / np.exp(z).sum(axis=1, keepdims=True); t = rs.randint(0, k, n)
    ll = float(np.mean([-np.log(np.clip(pr[i, t[i]], 1e-15, 1)) for i in range(n)]))
    out.append('    ll_case("%s", %s, %s, %d, %r);' % (name, il(t), dl(pr), k, ll))
pr = np.array([[1.0, 0.0], [0.0, 1.0]]); out.append('    ll_case("a sure and wrong guess is cut at 1e-15 (34.54)", il("1,0"), %s, 2, %r);' % (dl(pr), float(-np.log(1e-15))))
# argmax rows
s = rs.randn(8, 5); s[3] = [2, 2, 1, 0, 2]
am = [int(np.argmax(r)) for r in s]            # numpy argmax: the first on a tie
out.append('    argmax_case(%s, 8, 5, %s);' % (dl(s), il(am)))
sys.stdout.write("\n".join(out) + "\n")
