# Cases for tests/dataset_test.jex: numpy computes the scaling of the columns (StandardScaler with the std of the whole column, MinMaxScaler; a column that does not change gives 0),
# one-hot, the rows taken and the batches; the CSV numbers are read by Python float(); the size of a split follows scikit-learn: ceil(test_share * rows).
import numpy as np, sys, math
rs = np.random.RandomState(8)
def dl(a): return 'dl("%s")' % ",".join(repr(float(x)) for x in np.asarray(a).reshape(-1))
def il(a): return 'il("%s")' % ",".join(str(int(x)) for x in np.asarray(a).reshape(-1))
out = []
for name, X in (("6 x 3 random", rs.randn(6, 3) * 5 + 2), ("a column that does not change", np.array([[1.0, 5.0], [2.0, 5.0], [3.0, 5.0]])), ("one row", np.array([[4.0, -1.0]])), ("big and small numbers", np.array([[1e6, 1e-6], [2e6, 3e-6], [4e6, 9e-6], [8e6, 2.7e-5]]))):
    r, c = X.shape
    mean = X.mean(axis=0); sd = X.std(axis=0); sd2 = np.where(sd == 0, 1.0, sd)
    z = (X - mean) / sd2
    lo = X.min(axis=0); hi = X.max(axis=0); span = np.where(hi - lo == 0, 1.0, hi - lo)
    m = (X - lo) / span
    out.append('    scale_case("%s", %s, %d, %d, %s, %s);' % (name, dl(X), r, c, dl(z), dl(m)))
lab = [2, 0, 1, 1, 3, 0]
out.append('    hot_case(%s, 4, %s);' % (il(lab), dl(np.eye(4)[lab])))
out.append('    hot_case(%s, 1, %s);' % (il([0, 0]), dl([1, 1])))
X = np.arange(20, dtype=float).reshape(5, 4)
out.append('    take_case(%s, 4, %s, %s);' % (dl(X), il([4, 0, 0, 2]), dl(X[[4, 0, 0, 2]])))
for start, size in ((0, 2), (2, 2), (4, 2), (3, 10), (5, 2), (0, 5)):
    out.append('    batch_case(%s, 5, 4, %d, %d, %s);' % (dl(X), start, size, dl(X[start:start + size])))
for rows, size in ((10, 3), (9, 3), (1, 5), (0, 4), (64, 64), (65, 64)):
    out.append('    check_int("batch_count %d / %d", Dataset::batch_count(%d, %d), %d);' % (rows, size, rows, size, math.ceil(rows / size)))
for rows, share in ((10, 0.2), (10, 0.25), (7, 0.3), (100, 0.15), (3, 0.0), (3, 1.0), (1, 0.5), (0, 0.5), (10, 0.3)):
    nt = math.ceil(rows * share - 1e-9)
    out.append('    split_case(%d, %r, %d, %d);' % (rows, share, nt, rows - nt))
csv = [("a,b\n1,2\n3,4.5\n5,-6e1\n", True, 3, 2, [1, 2, 3, 4.5, 5, -60.0]), ("1,2,3\n4,5,6", False, 2, 3, [1, 2, 3, 4, 5, 6]), ("x\n\n 7 \n 8\n", True, 2, 1, [7, 8]),
       ("1.5E2,-3\n+4,.5\n", False, 2, 2, [150.0, -3, 4, 0.5]), ("1,2\n3\n", False, None, None, None), ("a\nb\n", False, None, None, None), ("1,2\n3,x\n", False, None, None, None), ("", False, 0, 0, []), ("h1,h2\n", True, 0, 0, []),
       ("1e,2\n", False, None, None, None), ("1,2\n3,\n", False, None, None, None), ("--1,2\n", False, None, None, None), (".,1\n", False, None, None, None)]
for text, hdr, r, c, vals in csv:
    ok = r is not None
    out.append('    csv_case("%s", %s, %d, %s, %s);' % (text.encode().hex() or ".", "true" if hdr else "false", 1 if ok else 0, "%d, %d" % (r, c) if ok else "0, 0", dl(vals) if ok else 'dl("")'))
sys.stdout.write("\n".join(out) + "\n")
