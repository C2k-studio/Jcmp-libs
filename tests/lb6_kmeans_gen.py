# Cases for tests/kmeans_test.jex: numpy runs the same method (farthest-first start, Lloyd rounds until no row changes, an empty cluster keeps its middle) written here from the
# description in the head of kmeans.j; the blobs of the property cases have known true clusters.
import numpy as np, sys
def dl(a): return 'dl("%s")' % ",".join(repr(float(x)) for x in np.asarray(a).reshape(-1))
def il(a): return 'il("%s")' % ",".join(str(int(x)) for x in np.asarray(a).reshape(-1))
def kmeans(X, k, max_rounds):
    n, d = X.shape
    C = [X[0].copy()]
    for c in range(1, k):
        near = np.array([min(((X[r] - m) ** 2).sum() for m in C) for r in range(n)])
        C.append(X[int(np.argmax(near))].copy())               # argmax: the first on a tie
    C = np.array(C); lab = -np.ones(n, dtype=int); rounds = 0; changed = True
    while changed and rounds < max_rounds:
        changed = False
        D = ((X[:, None, :] - C[None, :, :]) ** 2).sum(axis=2)
        new = D.argmin(axis=1)
        if (new != lab).any(): changed = True
        lab = new
        for c in range(k):
            if (lab == c).any(): C[c] = X[lab == c].mean(axis=0)
        rounds += 1
    inertia = float(sum(((X[r] - C[lab[r]]) ** 2).sum() for r in range(n)))
    return C, lab, inertia, rounds
rs = np.random.RandomState(21); out = []
def case(name, X, k, mr=100):
    C, lab, ine, rd = kmeans(X, k, mr)
    out.append('    fit_case("%s", %s, %d, %d, %d, %d, %s, %s, %r, %d);' % (name, dl(X), X.shape[0], X.shape[1], k, mr, dl(C), il(lab), ine, rd))
blobs = np.vstack([rs.randn(20, 2) * 0.4 + [0, 0], rs.randn(20, 2) * 0.4 + [6, 6], rs.randn(20, 2) * 0.4 + [0, 7]])
case("3 blobs, k = 3", blobs, 3)
case("3 blobs, k = 2", blobs, 2)
case("3 blobs, k = 1", blobs, 1)
case("3 blobs, k = 5", blobs, 5)
case("random 50 x 3, k = 4", rs.randn(50, 3), 4)
case("random 12 x 1, k = 3", rs.randn(12, 1) * 3, 3)
case("max 1 round", blobs, 3, 1)
case("k = rows (every row a cluster)", rs.randn(6, 2), 6)
case("equal rows", np.array([[1.0, 1.0], [1.0, 1.0], [5.0, 5.0], [5.0, 5.0]]), 2)
case("a line", np.arange(10, dtype=float).reshape(10, 1), 3)
truth = np.array([0] * 20 + [1] * 20 + [2] * 20)
out.append('    blobs_case(%s, %s);' % (dl(blobs), il(truth)))
# predict: points near the blob middles
pts = np.array([[0.1, -0.2], [5.8, 6.3], [0.3, 6.8], [3.0, 3.0]])
C, lab, ine, rd = kmeans(blobs, 3, 100)
pred = [int(np.argmin(((C - p) ** 2).sum(axis=1))) for p in pts]
out.append('    predict_case(%s, %s, %s, %s);' % (dl(blobs), dl(pts), il(pred), 4))
sys.stdout.write("\n".join(out) + "\n")
