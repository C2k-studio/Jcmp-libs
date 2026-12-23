#!/usr/bin/env python3
"""<smtp> against a fake SMTP server (tests/mail_fake.py) on 127.0.0.1: plain, implicit TLS and STARTTLS (a real TLS 1.3 handshake, the certificate of a CA made here and trusted through J2K_CA, checked for the name
localhost); AUTH PLAIN, LOGIN and XOAUTH2 with good and bad secrets; the message that the server stores must be equal to the one sent with CRLF line ends (dots at the start of a line survive the dot-stuffing, a last line
without a line end is completed); refused recipients; a message over the SIZE limit; DATA refused; a password is not sent without TLS (to a host that is not loopback the refusal comes before any secret goes out); a certificate
that is not trusted stops the connection and nothing is sent; the secrets are not in the error texts. Run: python3 -I tests/smtp_test.py   (the last line is PASS n/n)"""
import os, subprocess, sys, tempfile, time
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here); sys.path.insert(0, here)
import mail_fake
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="smtpt"); exe = os.path.join(tmp, "cases")
r = subprocess.run([jc, os.path.join(here, "smtp_cases.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
certs = mail_fake.make_certs(tmp)
n = bad = 0
def check(what, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", what, extra)
def client(port, security, host="127.0.0.1", trust="0", auth="none", user="", pw="", scenario="send", ca=True):
    e = dict(os.environ)
    if ca: e["J2K_CA"] = certs[0]
    else: e.pop("J2K_CA", None)
    out = subprocess.run([exe, str(port), security, host, trust, auth, user or "-", pw or "-", scenario], capture_output=True, text=True, env=e, timeout=60).stdout
    return dict(l.split("=", 1) for l in out.strip().split("\n") if "=" in l)
WANT = "Subject: test\r\n\r\nline one\r\n.starts with a dot\r\n..two dots\r\nlast line without end\r\n"
# ---- plain to loopback: PLAIN, LOGIN
s = mail_fake.SmtpFake(users={"ann": "secret"}, refuse=("nobody@example.org",))
o = client(s.port, "none", auth="plain", user="ann", pw="secret")
check("plain connect", o.get("connect_ok") == "true", o); check("auth plain over a plain loopback link is allowed", o.get("auth_ok") == "true", o); check("sent", o.get("send_ok") == "true", o)
check("the server stored one message", len(s.messages) == 1)
if s.messages:
    sender, rc, data = s.messages[0]
    check("sender", sender == "<ann@example.org>", sender); check("both recipients", rc == ["<bob@example.org>", "<carol@example.org>"], rc); check("the message arrived whole (dots, line ends)", data == WANT, repr(data))
o = client(s.port, "none", auth="login", user="ann", pw="secret"); check("auth login", o.get("auth_ok") == "true" and o.get("send_ok") == "true", o)
o = client(s.port, "none", auth="plain", user="ann", pw="wrong"); check("a wrong password is refused", o.get("auth_ok") == "false" and "535" in o.get("auth_error", ""), o); check("and nothing is sent after it", len(s.messages) == 2)
check("the password does not appear in the error", "wrong" not in o.get("auth_error", ""), o)
o = client(s.port, "none", auth="login", user="ann", pw="wrong"); check("a wrong password with LOGIN", o.get("auth_ok") == "false", o)
o = client(s.port, "none", scenario="refuse"); check("one recipient refused, the message goes to the other", o.get("send_ok") == "true" and o.get("rejected") == "nobody@example.org", o); check("the server has it for bob only", s.messages[-1][1] == ["<bob@example.org>"], s.messages[-1][1])
check("and the error says it", "refused" in o.get("send_error", ""), o)
o = client(s.port, "none", scenario="allrefused"); check("all recipients refused: not sent", o.get("send_ok") == "false" and "no recipient" in o.get("send_error", ""), o)
cnt = len(s.messages)
s.close()
# ---- size limit, DATA failure
s = mail_fake.SmtpFake(size=2000)
o = client(s.port, "none", scenario="big"); check("a message over the SIZE limit is refused before DATA", o.get("send_ok") == "false" and "at most 2000" in o.get("send_error", ""), o); check("the server never saw DATA", not any(l.upper() == "DATA" for l in s.log), s.log); s.close()
s = mail_fake.SmtpFake(fail_data=True)
o = client(s.port, "none"); check("DATA refused (554)", o.get("send_ok") == "false" and "DATA" in o.get("send_error", ""), o); s.close()
# ---- TLS at once, checked certificate (name localhost)
s = mail_fake.SmtpFake(certs=certs, tls="implicit")
o = client(s.port, "tls", host="localhost", auth="plain", user="ann", pw="secret"); check("implicit TLS with a trusted certificate", o.get("connect_ok") == "true" and o.get("auth_ok") == "true" and o.get("send_ok") == "true", o)
check("the message arrived over TLS", len(s.messages) == 1 and s.messages[0][2] == WANT)
o = client(s.port, "tls", host="localhost", ca=False); check("a certificate that is not trusted stops the connection", o.get("connect_ok") == "false", o); check("with a reason that speaks of TLS", "TLS" in o.get("connect_error", ""), o)
check("and the server saw no command from that connection (its log has only the commands of the first, good connection)", s.log.count("EHLO test.host") == 1, s.log)
o = client(s.port, "tls", host="127.0.0.1"); check("KNOWN LIMIT of the std check: a certificate with an IP address as the name (IP:127.0.0.1) is not accepted for a connection by IP (only DNS names are matched): the connection is refused with that reason", o.get("connect_ok") == "false" and "not made for the name" in o.get("connect_error", ""), o)
s.close()
# ---- STARTTLS
s = mail_fake.SmtpFake(certs=certs, starttls=True)
o = client(s.port, "starttls", host="localhost", auth="login", user="ann", pw="secret"); check("STARTTLS then AUTH LOGIN then send", o.get("connect_ok") == "true" and o.get("auth_ok") == "true" and o.get("send_ok") == "true", o)
check("STARTTLS: the message arrived", len(s.messages) == 1 and s.messages[0][2] == WANT)
check("the server saw EHLO twice (before and after the upgrade)", sum(1 for l in s.log if l.upper().startswith("EHLO")) == 2, s.log)
s.close()
s = mail_fake.SmtpFake(certs=certs, starttls=True)
o = client(s.port, "starttls", host="localhost", ca=False, auth="login", user="ann", pw="secret"); check("STARTTLS with a certificate that is not trusted is refused", o.get("connect_ok") == "false", o)
check("the password did not go out: the server never saw AUTH", not any(l.upper().startswith("AUTH") for l in s.log), s.log)
s.close()
s = mail_fake.SmtpFake(certs=certs, starttls=False)
o = client(s.port, "starttls", host="localhost"); check("a server with no STARTTLS: refused with a reason", o.get("connect_ok") == "false" and "STARTTLS" in o.get("connect_error", ""), o); s.close()
# ---- a password is not sent without TLS to a host that is not loopback: the refusal needs no network, so the proof is by the name 127.0.0.2 which also reaches this machine
s = mail_fake.SmtpFake(users={"ann": "secret"}, bind="0.0.0.0")
o = client(s.port, "none", host="127.0.0.2", auth="plain", user="ann", pw="secret"); check("plain AUTH to a host that is not 127.0.0.1 / localhost is refused by the library", o.get("auth_ok") == "false" and "without TLS" in o.get("auth_error", ""), o)
check("the server never saw AUTH", not any(l.upper().startswith("AUTH") for l in s.log), s.log); s.close()
# ---- XOAUTH2
s = mail_fake.SmtpFake(tokens={"ann@example.org": "tok123"})
o = client(s.port, "none", auth="xoauth2", user="ann@example.org", pw="tok123"); check("XOAUTH2 with a good token", o.get("auth_ok") == "true" and o.get("send_ok") == "true", o)
o = client(s.port, "none", auth="xoauth2", user="ann@example.org", pw="badtoken"); check("XOAUTH2 with a bad token is refused", o.get("auth_ok") == "false", o); check("the token is not in the error", "badtoken" not in o.get("auth_error", ""), o); s.close()
# ---- no server, a server that closes
o = client(1, "none"); check("no server: the error says it cannot connect", o.get("connect_ok") == "false" and "cannot connect" in o.get("connect_error", ""), o)
o = client(1, "bogus"); check("a wrong security word", o.get("connect_ok") == "false" and "tls, starttls or none" in o.get("connect_error", ""), o)
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
