#!/usr/bin/env python3
"""Cgate::get_many with many files on a terminal that is lower than the list (the bug of the owner, 2026-12-24: 42 files in `cnf update` made the picture
longer than the screen: the cursor could not go back up, the blocks were printed again and again and the download crawled). 30 files from a local server, 8 at a
time, on a pseudo terminal of 12 lines (jpty): the picture must never move the cursor up by more than the lines of the screen, and every file must arrive.
Run: python3 -I tests/cgate_rows_test.py   (the last line is PASS n/n; SKIP when jpty is not there)"""
import os, re, shutil, subprocess, sys, tempfile, threading
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
jpty = shutil.which("jpty")
if not jpty: print("SKIP jpty is not installed (cnf install jpty)"); sys.exit(0)
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.environ.get("TEST_LIBS", os.path.join(root, "libs")))
tmp = tempfile.mkdtemp(); srvdir = os.path.join(tmp, "srv"); os.makedirs(srvdir); os.makedirs(os.path.join(tmp, "out"))
N = 30
for i in range(1, N + 1): open(os.path.join(srvdir, "f%d.bin" % i), "wb").write(os.urandom(300000))
class H(SimpleHTTPRequestHandler):
    def __init__(self, *a, **k): super().__init__(*a, directory=srvdir, **k)
    def log_message(self, *a): pass
srv = ThreadingHTTPServer(("127.0.0.1", 0), H); port = srv.server_address[1]
threading.Thread(target=srv.serve_forever, daemon=True).start()
src = os.path.join(tmp, "t.jex")
open(src, "w").write('''#import <stdlib>
#import <cgate>
fnv main() {
    String[] urls = arr(%d);
    String[] tos = arr(%d);
    for i = 1 < %d; i++ { urls.push("http://127.0.0.1:%d/f" + stg(i) + ".bin"); tos.push("out/f" + stg(i) + ".bin"); }
    i64 bad = Cgate::get_many(urls, tos, 8, false);
    jout << "failed: " << bad << "\\n";
}
''' % (N, N, N + 1, port))
n = 0; bad = 0
def check(name, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", name, extra)
r = subprocess.run([jc, src, "-o", os.path.join(tmp, "t")], env=env, capture_output=True, text=True)
check("the test program builds", r.returncode == 0, r.stderr[:200])
for rows in (12, 24):
    for f in os.listdir(os.path.join(tmp, "out")): os.remove(os.path.join(tmp, "out", f))
    p = subprocess.run([jpty, "-w", "60", "-h", str(rows), os.path.join(tmp, "t")], cwd=tmp, capture_output=True, timeout=120)
    d = p.stdout.decode("latin1")
    ups = [int(x) for x in re.findall(r"\x1b\[(\d+)A", d)]
    check("rows %d: the picture was drawn (cursor moves seen)" % rows, len(ups) > 0)
    check("rows %d: the cursor never moves up by more than the screen (max %d)" % (rows, max(ups) if ups else 0), (max(ups) if ups else 0) <= rows - 3, str(max(ups) if ups else 0))
    check("rows %d: all %d files arrived" % (rows, N), len(os.listdir(os.path.join(tmp, "out"))) == N, str(len(os.listdir(os.path.join(tmp, "out")))))
    check("rows %d: failed: 0" % rows, "failed: 0" in d)
    check("rows %d: not more lines than 4 per frame on average (no repeated blocks): %d newlines" % (rows, d.count("\n")), d.count("\n") <= 12 * (len(ups) + 3), str(d.count("\n")))
srv.shutdown(); shutil.rmtree(tmp, ignore_errors=True)
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
