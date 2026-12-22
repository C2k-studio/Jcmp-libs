#!/usr/bin/env python3
"""The mistakes of the caller in <metrics>, <dataset>, <kmeans> and <slab> stop the program with `panic: text` (exit code 134), they do not return a number: a program is built for each mistake and run.
Run: JCMP=path python3 -I tests/ml_panic_test.py   (the last line is PASS n/n)"""
import os, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
CASES = [
    ("different lengths", 'Metrics::accuracy(il("0,1"), il("0"));', "Metrics: the two lists have different lengths (2 and 1)"),
    ("empty list", 'Metrics::accuracy(il(""), il(""));', "Metrics: an empty list"),
    ("a class outside 0 .. 2", 'Metrics::confusion(il("0,3"), il("0,1"), 3);', "Metrics: a class number outside 0 .. 2"),
    ("no classes", 'Metrics::confusion(il("0"), il("0"), 0);', "Metrics: classes must be 1 or more"),
    ("mse of empty lists", 'Metrics::mse(dl(""), dl(""));', "Metrics: an empty list"),
    ("log_loss with a wrong size", 'Metrics::log_loss(il("0,1"), dl("0.5,0.5,0.5"), 2);', "Metrics: probs must have rows * classes numbers"),
    ("log_loss with a class out of range", 'Metrics::log_loss(il("5"), dl("0.5,0.5"), 2);', "Metrics: a class number outside 0 .. 1"),
    ("argmax_rows with a wrong size", 'Metrics::argmax_rows(dl("1,2,3"), 2, 2);', "Metrics: scores must have rows * cols numbers"),
    ("zscore of a table of the wrong size", 'Dataset::zscore(dl("1,2,3"), 2, 2);', "Dataset: the table must have rows * cols numbers"),
    ("one_hot with a label out of range", 'Dataset::one_hot(il("0,3"), 3);', "Dataset: a label outside 0 .. 2"),
    ("one_hot of 0 classes", 'Dataset::one_hot(il("0"), 0);', "Dataset: classes must be 1 or more"),
    ("split with a share over 1", 'Dataset::split(10, 1.5, 1);', "Dataset: the test share must be from 0.0 to 1.0"),
    ("take_rows past the table", 'Dataset::take_rows(dl("1,2,3,4"), 2, il("2"));', "Dataset: a row number outside the table"),
    ("batch_count with size 0", 'Dataset::batch_count(10, 0);', "Dataset: a batch has 1 row or more"),
    ("kmeans with k 0", 'Kmeans::fit(dl("1,2,3,4"), 2, 2, 0, 10);', "Kmeans: k must be from 1 to the number of rows"),
    ("kmeans with k over the rows", 'Kmeans::fit(dl("1,2,3,4"), 2, 2, 3, 10);', "Kmeans: k must be from 1 to the number of rows"),
    ("kmeans with a table of the wrong size", 'Kmeans::fit(dl("1,2,3"), 2, 2, 1, 10);', "Kmeans: the table must have rows * cols numbers"),
    ("slab with a block of 0 numbers", 'Slab::make(0, 4);', "Slab: a block has 1 number or more and there is 1 block or more"),
    ("slab with 0 blocks", 'Slab::make(2, 0);', "Slab: a block has 1 number or more and there is 1 block or more"),
    ("ptr of a block that is not in use", 'Slab s = Slab::make(2, 4); s.ptr(1);', "Slab: ptr of a block that is not in use"),
    ("predict_one with a row of the wrong size", 'Kmeans m = Kmeans::fit(dl("1,2,3,4"), 2, 2, 1, 10); m.predict_one(dl("1,2,3"));', "Kmeans: a row must have cols numbers"),
]
HEAD = '''#import <stdlib>
#import <metrics>
#import <dataset>
#import <kmeans>
#import <slab>
i64[] il(String t) { i64[] r = arr(8); String[] p = t.split(","); for i in 0..p.len { if p[i].len > 0 { r.push(p[i].to_int()); } } return r; }
double[] dl(String t) { double[] r = arr(8); String[] p = t.split(","); for i in 0..p.len { if p[i].len > 0 { r.push(p[i].to_double()); } } return r; }
fnv main() {
    %s
    jout << "no stop\\n";
}
'''
n = bad = 0
d = tempfile.mkdtemp()
for name, call, msg in CASES:
    src = os.path.join(d, "p.jex"); open(src, "w").write(HEAD % call)
    b = subprocess.run([jc, src, "-o", os.path.join(d, "p")], capture_output=True, text=True, env=env)
    r = subprocess.run([os.path.join(d, "p")], capture_output=True, text=True, timeout=20) if b.returncode == 0 else None
    n += 2
    if r is None: bad += 2; print("FAIL build", name, b.stderr[:200]); continue
    if r.returncode != 134: bad += 1; print("FAIL", name, "exit code", r.returncode, "want 134")
    text = r.stdout + r.stderr
    if ("panic: " + msg) not in text or "no stop" in text: bad += 1; print("FAIL", name, "message:", text.strip()[:160])
print("PASS %d/%d" % (n, n) if bad == 0 else "FAILED %d of %d" % (bad, n))
sys.exit(1 if bad else 0)
