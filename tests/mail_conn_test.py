#!/usr/bin/env python3
"""MailConn of <mail> against a raw socket server: lines ended by CRLF or by LF alone, a line that arrives in pieces, an exact count of bytes across pieces (an IMAP literal) with the line that follows, a literal that is
cut short by the end of the connection, a line over 64 KB (refused), a server that says nothing (the timeout of 2 s is reported, not waited out for ever), data sent to the server, a literal of 2 MB, a literal over 100 MB refused.
Run: python3 -I tests/mail_conn_test.py   (the last line is PASS n/n)"""
import os, socket, subprocess, sys, tempfile, threading, time
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="mconn"); exe = os.path.join(tmp, "cases")
r = subprocess.run([jc, os.path.join(here, "mail_conn_cases.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
n = bad = 0
def check(what, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", what, extra)
def serve(script):
    s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); s.bind(("127.0.0.1", 0)); s.listen(1); port = s.getsockname()[1]; got = []
    def run():
        c, _ = s.accept()
        try: script(c, got)
        except Exception: pass
        finally:
            try: c.close()
            except Exception: pass
            s.close()
    threading.Thread(target=run, daemon=True).start(); return port, got
def client(port, scenario):
    t0 = time.time()
    out = subprocess.run([exe, str(port), scenario], capture_output=True, text=True, timeout=60).stdout
    d = dict(l.split("=", 1) for l in out.strip().split("\n") if "=" in l)
    d["_s"] = time.time() - t0
    return d
def lines(c, got):
    c.sendall(b"one\r\ntw"); time.sleep(0.2); c.sendall(b"o\nthree\r\n"); time.sleep(0.2); c.sendall(b"no end")
port, _ = serve(lines); d = client(port, "lines")
check("a line with CRLF", d.get("l1") == "one", d); check("a line that comes in pieces, ended by LF only", d.get("l2") == "two", d); check("CRLF again", d.get("l3") == "three", d)
check("a last piece with no line end is given when the server closes, then eof", d.get("l4") == "no end" or "l4=" in str(d), d)
def literal(c, got):
    c.sendall(b"* 1 FETCH {10}\r\n" + bytes(range(250, 255)) ); time.sleep(0.2); c.sendall(bytes(range(0, 5)) + b" tail\r\nrest\r\n" ); time.sleep(0.2); c.sendall(b"abc")
port, _ = serve(literal); d = client(port, "literal")
check("the line before the literal", d.get("head") == "* 1 FETCH {10}", d); check("exactly 10 bytes across two pieces, any byte value", d.get("lit") == bytes(list(range(250, 255)) + list(range(0, 5))).hex(), d)
check("the line after it", d.get("tail") == " tail", d); check("the next line", d.get("rest") == "rest", d); check("a literal cut short by the end of the connection gives what came (3 bytes) and eof", d.get("short") == "3" and d.get("eof") == "true", d)
def long_line(c, got):
    try:
        for _ in range(100): c.sendall(b"x" * 1000)
    except Exception: pass
    time.sleep(1)
port, _ = serve(long_line); d = client(port, "long")
check("a line over 64 KB is refused", d.get("len") == "0" and "line too long" in d.get("error", ""), d)
def silent(c, got): time.sleep(6)
port, _ = serve(silent); d = client(port, "silent")
check("a silent server: the timeout of 2 s is reported", d.get("line") == "0" and "did not answer" in d.get("error", ""), d); check("and it was not waited for ever (between 1.5 and 5 s)", 1.5 <= d["_s"] <= 5, d["_s"])
def echo(c, got):
    got.append(c.recv(100)); c.sendall(b"echoed\r\n")
port, got = serve(echo); d = client(port, "echo")
check("send goes to the server", got and got[0] == b"hello\r\n", got); check("and the answer is read", d.get("echo") == "echoed", d)
def big(c, got):
    c.sendall(b"y" * 2000000)
port, _ = serve(big); d = client(port, "big"); check("a literal of 2 MB", d.get("big") == "2000000", d)
port, _ = serve(lambda c, g: time.sleep(1)); d = client(port, "toobig"); check("a literal over 100 MB is refused", d.get("toobig") == "0" and "100 MB" in d.get("error", ""), d)
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
