#!/usr/bin/env python3
"""<pop3> against a fake POP3 server (tests/mail_fake.py Pop3Fake) with real TLS 1.3: USER / PASS (good, bad), STAT, LIST, UIDL, RETR of messages with lines that start with dots (byte stuffing), a binary-ish body and a 2 MB one
(the md5 of what comes must be the md5 of what was stored, line ends CRLF), TOP, DELE (the message goes when QUIT is said, RSET brings it back before), an answer -ERR for a message that is not there, implicit TLS and STLS, an untrusted
certificate stops everything before the password, and no password without TLS to a host that is not loopback. Run: python3 -I tests/pop3_test.py   (the last line is PASS n/n)"""
import hashlib, os, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here); sys.path.insert(0, here)
import mail_fake
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="pop3t"); exe = os.path.join(tmp, "cases")
r = subprocess.run([jc, os.path.join(here, "pop3_cases.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
certs = mail_fake.make_certs(tmp)
n = bad = 0
def check(what, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", what, extra)
def client(port, security="none", host="127.0.0.1", trust="0", user="ann", pw="secret", scenario="basic", ca=True):
    e = dict(os.environ)
    if ca: e["J2K_CA"] = certs[0]
    else: e.pop("J2K_CA", None)
    out = subprocess.run([exe, str(port), security, host, trust, user, pw, scenario], capture_output=True, text=True, env=e, timeout=120).stdout
    return dict(l.split("=", 1) for l in out.strip().split("\n") if "=" in l)
M = [b"Subject: one\r\n\r\nfirst line\r\n.starts with a dot\r\n..two dots\r\nlast\r\n", b"Subject: two\r\n\r\n" + bytes(range(1, 256)).replace(b"\r", b"").replace(b"\n", b"") + b"\r\n", b"Subject: big\r\n\r\n" + (b"y" * 70 + b"\r\n") * 30000]
def box(**kw): return mail_fake.Pop3Fake(messages=[m for m in M], **kw)
s = box()
o = client(s.port); check("connect and login", o.get("connect_ok") == "true" and o.get("auth_ok") == "true", o)
check("STAT", o.get("count") == "3" and o.get("octets") == str(sum(len(m) for m in M)), o); check("LIST sizes", o.get("sizes") == ",".join(str(len(m)) for m in M), o); check("UIDL", o.get("uids") == "UID00001,UID00002,UID00003", o)
for i, m in enumerate(M): check("RETR %d (%d bytes): length and md5, dots restored" % (i + 1, len(m)), o.get("m%d" % (i + 1)) == "%d %s" % (len(m), hashlib.md5(m).hexdigest()), o.get("m%d" % (i + 1)))
head, _, body = M[0].partition(b"\r\n\r\n"); top = head + b"\r\n\r\n" + b"\r\n".join(body.split(b"\r\n")[:2]) + b"\r\n"
check("TOP 1 2: the header and two lines", o.get("top") == "%d %s" % (len(top), hashlib.md5(top).hexdigest()), o.get("top"))
o = client(s.port, user="ann", pw="wrong", scenario="nologin"); check("a wrong password is refused", o.get("auth_ok") == "false" and "refused" in o.get("auth_error", ""), o); check("and is not in the error", "wrong" not in o.get("auth_error", ""), o)
o = client(s.port, scenario="errors"); check("a message that is not there: empty, -ERR told, the client is not broken", o.get("retr_len") == "0" and "no such message" in o.get("error", ""), o)
o = client(s.port, scenario="delete"); check("DELE then STAT", o.get("dele1") == "true" and o.get("count_after") == "2", o); check("RETR of a deleted message fails", o.get("retr_deleted") == "0", o); check("RSET brings it back", o.get("rset") == "true" and o.get("count_rset") == "3", o)
check("QUIT commits only what is deleted at that time (message 2)", s.deleted == {1}, s.deleted)
s.close()
s = box(certs=certs, tls="implicit")
o = client(s.port, "tls", host="localhost"); check("implicit TLS: login, retrieve all, md5 equal", o.get("auth_ok") == "true" and o.get("m3") == "%d %s" % (len(M[2]), hashlib.md5(M[2]).hexdigest()), {k: o.get(k) for k in ("connect_error", "auth_ok")})
s.close(); s = box(certs=certs, tls="implicit")
o = client(s.port, "tls", host="localhost", ca=False, scenario="nologin"); check("an untrusted certificate stops the connection", o.get("connect_ok") == "false", o); check("and the server saw no USER", not any(l.upper().startswith("USER") for l in s.log), s.log); s.close()
s = box(certs=certs, starttls=True)
o = client(s.port, "starttls", host="localhost"); check("STLS then login and retrieve", o.get("auth_ok") == "true" and o.get("count") == "3", o); s.close()
s = box(bind="0.0.0.0")
o = client(s.port, host="127.0.0.2", scenario="nologin"); check("a password without TLS to another host is refused", o.get("auth_ok") == "false" and "without TLS" in o.get("auth_error", ""), o); check("and the server never saw USER", not any(l.upper().startswith("USER") for l in s.log), s.log); s.close()
o = client(1); check("no server", o.get("connect_ok") == "false" and "cannot connect" in o.get("connect_error", ""), o)
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
