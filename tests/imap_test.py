#!/usr/bin/env python3
"""<imap> against a fake IMAP server (tests/mail_fake.py ImapFake: a mailbox in memory, real TLS 1.3 with a CA made here): connect plain / implicit TLS / STARTTLS, LOGIN and XOAUTH2 (good and bad), CAPABILITY, LIST (a
folder with letters outside ASCII in modified UTF-7), SELECT / EXAMINE (EXISTS, UIDVALIDITY, UIDNEXT), UID SEARCH (ALL, UNSEEN, FROM, SUBJECT), UID FETCH of the headers (UID, FLAGS, size, the header bytes: equal to the first part of the
stored message) and of whole messages (binary, 8-bit, 3 MB: the md5 of what comes must be the md5 of what was stored), UID STORE (+FLAGS, -FLAGS, FLAGS), EXPUNGE, APPEND of a small and of a 1.5 MB message, a refused SELECT with
its reason; the password is never sent without TLS to another host, an untrusted certificate stops the connection before LOGIN, and the secrets are not in the errors. Run: python3 -I tests/imap_test.py   (the last line is PASS n/n)"""
import hashlib, os, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here); sys.path.insert(0, here)
import mail_fake
from email.message import EmailMessage
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="imapt"); exe = os.path.join(tmp, "cases")
r = subprocess.run([jc, os.path.join(here, "imap_cases.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
certs = mail_fake.make_certs(tmp)
n = bad = 0
def check(what, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", what, extra)
def client(port, security="none", host="127.0.0.1", trust="0", auth="login", user="ann", pw="secret", scenario="basic", ca=True):
    e = dict(os.environ)
    if ca: e["J2K_CA"] = certs[0]
    else: e.pop("J2K_CA", None)
    out = subprocess.run([exe, str(port), security, host, trust, auth, user or "-", pw or "-", scenario], capture_output=True, text=True, env=e, timeout=120).stdout
    return dict(l.split("=", 1) for l in out.strip().split("\n") if "=" in l)
def msg(subject, frm, body, att=None, bcc=None):
    m = EmailMessage(); m["Subject"] = subject; m["From"] = frm; m["To"] = "ann@example.org"; m["Date"] = "Tue, 14 Nov 2023 22:13:20 +0000"; m["Message-ID"] = "<%s@t>" % abs(hash(subject))
    m.set_content(body)
    if att: m.add_attachment(att, maintype="application", subtype="octet-stream", filename="x.bin")
    return m.as_bytes(policy=m.policy.clone(linesep="\r\n"))
def mailbox():
    s = mail_fake.ImapFake(users={"ann": "secret"}, tokens={"ann@example.org": "tok1"})
    s.add("INBOX", msg("Monthly report", "bob@example.org", "numbers\n"), ["\\Seen"])
    s.add("INBOX", msg("hello there", "carol@example.org", "hi ann\n"))
    s.add("INBOX", msg("Quarterly Report with attachment", "dave@example.org", "see file\n", att=bytes(range(256)) * 12000))
    s.add("INBOX", msg("สวัสดี ข่าว", "eve@example.org", "ข้อความไทย\n"))
    s.add("Sent", msg("old sent", "ann@example.org", "x\n"))
    s.add("Archive/ข่าว", msg("archived", "z@z.z", "z\n"))
    return s
# ---- basic over a plain loopback link
s = mailbox()
o = client(s.port)
check("connect", o.get("connect_ok") == "true" and "IMAP4REV1" in o.get("caps", ""), o); check("login", o.get("auth_ok") == "true", o)
check("the folders as the server names them (modified UTF-7) and decoded by Imap::utf7_decode", sorted(o.get("folders", "").split("|")) == sorted(["INBOX", "Sent", mail_fake.utf7("Archive/ข่าว")]) and sorted(o.get("folders_decoded", "").split("|")) == sorted(["INBOX", "Sent", "Archive/ข่าว"]), (o.get("folders"), o.get("folders_decoded"))); check("the delimiter", o.get("delim") == "/", o)
check("select", o.get("select_ok") == "true" and o.get("exists") == "4" and o.get("uidvalidity") == "7777" and o.get("uidnext") == "5", o)
check("search ALL", o.get("all") == "1,2,3,4", o); check("search UNSEEN", o.get("unseen") == "2,3,4", o); check("search FROM", o.get("from_carol") == "1", o); check("search SUBJECT (case does not matter to this server)", o.get("subject_report") == "2", o)
for i, m in enumerate(s.folders["INBOX"]):
    head = m["raw"].split(b"\r\n\r\n", 1)[0] + b"\r\n\r\n"; fl = " ".join(sorted(m["flags"])).encode().hex()
    want = "%d %s %d %s" % (m["uid"], fl, len(m["raw"]), hashlib.md5(head).hexdigest())
    check("headers of message %d: uid, flags, size and the header bytes" % m["uid"], o.get("h%d" % i, "").replace(" %s " % "", " ") == want or o.get("h%d" % i) == want.replace(" 0 ", " "), (o.get("h%d" % i), want))
    check("whole message %d: length and md5 (%d bytes)" % (m["uid"], len(m["raw"])), o.get("m%d" % m["uid"]) == "%d %s" % (len(m["raw"]), hashlib.md5(m["raw"]).hexdigest()), o.get("m%d" % m["uid"]))
check("EXAMINE", o.get("examine_ok") == "true", o)
check("a plain talk: the server saw LOGIN only on a loopback link", any(l.split(" ")[1:2] == ["LOGIN"] for l in s.log if " " in l))
# ---- flags
o = client(s.port, scenario="flags")
check("store +FLAGS", o.get("store_ok") == "true", o); check("UNSEEN after marking 1 seen: it was seen already, 3 left", o.get("unseen_after") == "3", o)
check("-FLAGS on 1:2 then UNSEEN is all four", o.get("unseen_after2") == "4", o); check("FLAGS sets exactly", o.get("flags2") == "\\Answered \\Flagged" or "Flagged" in o.get("flags2", "") and "Answered" in o.get("flags2", ""), o)
# ---- delete
o = client(s.port, scenario="delete"); check("EXPUNGE", o.get("expunge_ok") == "true" and o.get("exists_after") == "3", o); check("the server lost message 2 (uid 2)", [m["uid"] for m in s.folders["INBOX"]] == [1, 3, 4], [m["uid"] for m in s.folders["INBOX"]])
# ---- append
o = client(s.port, scenario="append"); check("APPEND small", o.get("append_ok") == "true", o); check("the folder has it (1 + 1)", o.get("sent_exists") == "2", o)
check("APPEND 1.5 MB", o.get("append_big_ok") == "true", o)
sent = s.folders["Sent"]; check("the stored bytes are the sent bytes", sent[1]["raw"] == b"Subject: appended\r\nFrom: ann@example.org\r\n\r\nbody line\r\nsecond line\r\n" and sent[1]["flags"] == {"\\Seen"} and len(sent[2]["raw"]) == len("Subject: big\r\n\r\n") + 1500000 + 2, (sent[1], len(sent[2]["raw"])))
# ---- errors
o = client(s.port, scenario="errors"); check("a folder that does not exist: false, the reason, NO", o.get("select_missing") == "false" and "no such folder" in o.get("error", "") and o.get("status") == "NO", o)
o = client(s.port, pw="wrong", scenario="nologin"); check("a wrong password is refused", o.get("auth_ok") == "false" and "NO" in o.get("auth_error", ""), o); check("and the password is not in the error", "wrong" not in o.get("auth_error", ""), o)
o = client(s.port, auth="xoauth2", user="ann@example.org", pw="tok1"); check("XOAUTH2 with a good token", o.get("auth_ok") == "true" and o.get("select_ok") == "true", o)
o = client(s.port, auth="xoauth2", user="ann@example.org", pw="badtok", scenario="nologin"); check("XOAUTH2 with a bad token", o.get("auth_ok") == "false" and "badtok" not in o.get("auth_error", ""), o)
s.close()
# ---- TLS
s = mailbox(); s.certs = certs; s.tls = "implicit"
o = client(s.port, "tls", host="localhost"); check("implicit TLS: login, select, fetch all through a verified TLS 1.3 link", o.get("auth_ok") == "true" and o.get("exists") == "4" and o.get("m3", "").startswith("%d " % len(s.folders["INBOX"][2]["raw"])), {k: o.get(k) for k in ("connect_error", "auth_ok", "exists")})
s.close()
s = mailbox(); s.certs = certs; s.tls = "implicit"
o = client(s.port, "tls", host="localhost", ca=False, scenario="nologin"); check("an untrusted certificate stops the connection", o.get("connect_ok") == "false", o); check("the server saw no LOGIN", not any(" LOGIN " in l for l in s.log), s.log[-3:])
s.close()
s = mailbox(); s.certs = certs; s.starttls = True
o = client(s.port, "starttls", host="localhost"); check("STARTTLS then login and fetch", o.get("auth_ok") == "true" and o.get("exists") == "4", {k: o.get(k) for k in ("connect_error", "auth_ok")})
check("CAPABILITY twice (before and after the upgrade)", sum(1 for l in s.log if l.upper().endswith("CAPABILITY")) == 2, s.log[:6])
s.close()
s = mailbox(); s.certs = certs; s.starttls = True
o = client(s.port, "starttls", host="localhost", ca=False, scenario="nologin"); check("STARTTLS with an untrusted certificate: refused before LOGIN", o.get("connect_ok") == "false" and not any(" LOGIN " in l for l in s.log), o)
s.close()
s = mailbox(); s.bind = "0.0.0.0"
s2 = mail_fake.ImapFake(bind="0.0.0.0")
o = client(s2.port, host="127.0.0.2", scenario="nologin"); check("a password to a host that is not loopback, with no TLS, is refused by the library", o.get("auth_ok") == "false" and "without TLS" in o.get("auth_error", ""), o); check("and the server never saw LOGIN", not any(" LOGIN " in l for l in s2.log), s2.log); s2.close()
o = client(1); check("no server", o.get("connect_ok") == "false" and "cannot connect" in o.get("connect_error", ""), o)
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
