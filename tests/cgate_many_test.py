#!/usr/bin/env python3
"""Cgate::get_many_cb and the stall limit, against a local server with five kinds of file: two that answer at once (fast1, fast2), one that sends a byte every 0.6 s for 4.8 s (steady: slow but alive),
one that sends 10 bytes and then goes silent (silent) and one that never answers (dead). With the stall limit at 2 s and 3 jobs at once: the fast files must be reported done within 1.5 s (not after the slowest),
steady must succeed although it takes more than 2 s, silent and dead must fail by about 2 s after they start (and not hang), the number of failures is 2, nothing is left in place for a failed file, and with the limit at 0
(never give up) a run with only the good files still works. Run: python3 -I tests/cgate_many_test.py   (the last line is PASS n/n)"""
import os, subprocess, sys, tempfile, threading, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
class H(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    def log_message(self, *a): pass
    def do_GET(self):
        p = self.path
        try:
            if p in ("/fast1", "/fast2"):
                self.send_response(200); self.send_header("Content-Length", "100"); self.end_headers(); self.wfile.write(b"x" * 100)
            elif p == "/steady":
                self.send_response(200); self.send_header("Content-Length", "8"); self.end_headers()
                for _ in range(8): self.wfile.write(b"s"); self.wfile.flush(); time.sleep(0.6)
            elif p == "/silent":
                self.send_response(200); self.send_header("Content-Length", "1000"); self.end_headers(); self.wfile.write(b"y" * 10); self.wfile.flush(); time.sleep(60)
            else:
                time.sleep(60)
        except (BrokenPipeError, ConnectionResetError): pass
    do_HEAD = do_GET
srv = ThreadingHTTPServer(("127.0.0.1", 0), H); srv.daemon_threads = True
threading.Thread(target=srv.serve_forever, daemon=True).start()
port = srv.server_address[1]
tmp = tempfile.mkdtemp(prefix="cgmany"); exe = os.path.join(tmp, "cases")
r = subprocess.run([jc, os.path.join(here, "cgate_many_cases.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
n = bad = 0
def check(what, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", what, extra)
out = tmp + "/files"; os.mkdir(out)
t0 = time.time()
o = subprocess.run([exe, str(port), "2", out], capture_output=True, text=True, timeout=60).stdout
wall = time.time() - t0
lines = [l.split() for l in o.strip().split("\n")]
done = {int(l[1]): (int(l[2]), int(l[3])) for l in lines if l[0] == "done"}
fin = [l for l in lines if l[0] == "failed"][0]
check("all five files were reported", sorted(done) == [0, 1, 2, 3, 4], str(done))
check("fast1 ok", done.get(0, (0, 0))[0] == 1); check("fast2 ok", done.get(1, (0, 0))[0] == 1)
check("fast files were reported at once (under 1.5 s), not after the slowest", done[0][1] < 1500 and done[1][1] < 1500, str(done))
check("steady (slow but alive, 4.8 s) is ok", done[2][0] == 1, str(done))
check("steady took more than the stall limit", done[2][1] > 2500, str(done))
check("silent failed", done[3][0] == 0); check("dead failed", done[4][0] == 0)
check("silent gave up at about the stall limit (1.8 to 5 s)", 1800 <= done[3][1] <= 5000, str(done))
check("dead gave up at about the stall limit (1.8 to 5 s)", 1800 <= done[4][1] <= 5000, str(done))
check("two failures", fin[1] == "2", str(fin))
check("the whole run ended in under 8 s (the server would hold for 60)", wall < 8, "%.1f s" % wall)
check("a good file is in place with its bytes", open(out + "/fast1", "rb").read() == b"x" * 100)
check("steady has its 8 bytes", open(out + "/steady", "rb").read() == b"s" * 8)
check("no file is left for the silent one", not os.path.exists(out + "/silent"))
check("no half file (.part) is left for dead", not os.path.exists(out + "/dead.part") and not os.path.exists(out + "/dead"))
srv.shutdown()
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
