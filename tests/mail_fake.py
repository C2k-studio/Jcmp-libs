"""Fake mail servers for the tests of <smtp> and <imap> (Python sockets and ssl): the server of a test is made here, started on a free port of 127.0.0.1 and asked afterwards what it saw.
make_certs(dir) makes a CA and a server certificate (ECDSA P-256, names localhost and 127.0.0.1) with openssl; a client trusts them with J2K_CA=<ca.pem>. TLS is 1.3 only (the client of the std library speaks nothing else)."""
import base64, os, socket, ssl, subprocess, threading

def make_certs(d):
    def sh(*a): subprocess.run(a, cwd=d, check=True, capture_output=True)
    sh("openssl", "ecparam", "-name", "prime256v1", "-genkey", "-noout", "-out", "ca.key")
    sh("openssl", "req", "-x509", "-new", "-key", "ca.key", "-sha256", "-days", "30", "-subj", "/CN=Jex Test CA", "-out", "ca.pem",
       "-addext", "basicConstraints=critical,CA:TRUE", "-addext", "keyUsage=critical,keyCertSign,cRLSign")
    sh("openssl", "ecparam", "-name", "prime256v1", "-genkey", "-noout", "-out", "srv.key")
    sh("openssl", "req", "-new", "-key", "srv.key", "-subj", "/CN=localhost", "-out", "srv.csr")
    open(os.path.join(d, "ext.cnf"), "w").write("subjectAltName=DNS:localhost,IP:127.0.0.1\nbasicConstraints=CA:FALSE\nkeyUsage=digitalSignature\nextendedKeyUsage=serverAuth\n")
    sh("openssl", "x509", "-req", "-in", "srv.csr", "-CA", "ca.pem", "-CAkey", "ca.key", "-CAcreateserial", "-days", "30", "-sha256", "-extfile", "ext.cnf", "-out", "srv.pem")
    return os.path.join(d, "ca.pem"), os.path.join(d, "srv.pem"), os.path.join(d, "srv.key")

class Base:
    def __init__(self, certs=None, tls="none", bind="127.0.0.1"):
        self.certs = certs; self.tls = tls; self.log = []; self.lock = threading.Lock(); self.conns = 0
        self.sock = socket.socket(); self.sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); self.sock.bind((bind, 0)); self.sock.listen(8)
        self.port = self.sock.getsockname()[1]; self.stop = False
        threading.Thread(target=self.loop, daemon=True).start()
    def ctx(self):
        c = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER); c.minimum_version = ssl.TLSVersion.TLSv1_3; c.load_cert_chain(self.certs[1], self.certs[2]); return c
    def loop(self):
        while not self.stop:
            try: s, _ = self.sock.accept()
            except OSError: return
            with self.lock: self.conns += 1
            threading.Thread(target=self.serve, args=(s,), daemon=True).start()
    def close(self): self.stop = True; self.sock.close()
    def note(self, line):
        with self.lock: self.log.append(line)

class Chan:
    """a socket with lines and writes, plain or TLS (after upgrade)"""
    def __init__(self, s): self.s = s; self.buf = b""
    def upgrade(self, ctx): self.s = ctx.wrap_socket(self.s, server_side=True); self.buf = b""
    def line(self):
        while b"\n" not in self.buf:
            try: d = self.s.recv(65536)
            except Exception: return None
            if not d: return None
            self.buf += d
        l, self.buf = self.buf.split(b"\n", 1)
        return l.rstrip(b"\r").decode("latin-1")
    def exact(self, n):
        while len(self.buf) < n:
            d = self.s.recv(65536)
            if not d: break
            self.buf += d
        o, self.buf = self.buf[:n], self.buf[n:]
        return o
    def w(self, text): self.s.sendall(text.encode("latin-1") if isinstance(text, str) else text)

class SmtpFake(Base):
    """caps: the extension lines after EHLO; users: {name: password}; starttls: offer it; greet_code: 220 or something else; tls "implicit" wraps at once"""
    def __init__(self, certs=None, tls="none", starttls=False, users=None, size=0, refuse=(), fail_data=False, tokens=None, bind="127.0.0.1"):
        super().__init__(certs, tls, bind); self.starttls = starttls; self.users = users or {"ann": "secret"}; self.size = size; self.messages = []; self.refuse = set(refuse); self.fail_data = fail_data; self.tokens = tokens or {}
    def serve(self, s):
        try:
            if self.tls == "implicit": s = self.ctx().wrap_socket(s, server_side=True)
            ch = Chan(s); secure = self.tls == "implicit"; ch.w("220 fake.example ESMTP ready\r\n")
            user = None; sender = None; rcpts = []
            while True:
                l = ch.line()
                if l is None: return
                self.note(l); u = l.upper()
                if u.startswith("EHLO") or u.startswith("HELO"):
                    caps = ["250-fake.example", "250-8BITMIME"]
                    if self.size: caps.append("250-SIZE %d" % self.size)
                    if self.starttls and not secure: caps.append("250-STARTTLS")
                    caps.append("250 AUTH PLAIN LOGIN XOAUTH2"); ch.w("\r\n".join(caps) + "\r\n")
                elif u == "STARTTLS":
                    if not self.starttls: ch.w("502 not offered\r\n"); continue
                    ch.w("220 go ahead\r\n"); ch.upgrade(self.ctx()); secure = True
                elif u.startswith("AUTH PLAIN"):
                    parts = base64.b64decode(l.split(" ", 2)[2]).split(b"\0"); ok = self.users.get(parts[1].decode()) == parts[2].decode()
                    ch.w("235 ok\r\n" if ok else "535 bad credentials\r\n"); user = parts[1].decode() if ok else None
                elif u == "AUTH LOGIN":
                    ch.w("334 VXNlcm5hbWU6\r\n"); name = base64.b64decode(ch.line() or "").decode(); self.note("<user line>")
                    ch.w("334 UGFzc3dvcmQ6\r\n"); pw = base64.b64decode(ch.line() or "").decode(); self.note("<password line>")
                    ok = self.users.get(name) == pw; ch.w("235 ok\r\n" if ok else "535 bad credentials\r\n")
                elif u.startswith("AUTH XOAUTH2"):
                    blob = base64.b64decode(l.split(" ", 2)[2]).decode(); name = blob.split("\x01")[0][5:]; tok = blob.split("\x01")[1][len("auth=Bearer "):]
                    if self.tokens.get(name) == tok: ch.w("235 ok\r\n")
                    else: ch.w("334 eyJzdGF0dXMiOiI0MDEifQ==\r\n"); ch.line(); ch.w("535 token refused\r\n")
                elif u.startswith("MAIL FROM:"):
                    if self.size and "SIZE=" in u and int(u.split("SIZE=")[1].split()[0]) > self.size: ch.w("552 too big\r\n"); continue
                    sender = l[10:].strip(); rcpts = []; ch.w("250 ok\r\n")
                elif u.startswith("RCPT TO:"):
                    a = l[8:].strip()
                    if a.strip("<>") in self.refuse: ch.w("550 no such user\r\n")
                    else: rcpts.append(a); ch.w("250 ok\r\n")
                elif u == "DATA":
                    if self.fail_data: ch.w("554 transaction failed\r\n"); continue
                    ch.w("354 end with <CRLF>.<CRLF>\r\n"); lines = []
                    while True:
                        d = ch.line()
                        if d is None: return
                        if d == ".": break
                        lines.append(d[1:] if d.startswith("..") else d)
                    with self.lock: self.messages.append((sender, rcpts, "\r\n".join(lines) + "\r\n"))
                    ch.w("250 queued\r\n")
                elif u == "RSET": ch.w("250 ok\r\n")
                elif u == "NOOP": ch.w("250 ok\r\n")
                elif u == "QUIT": ch.w("221 bye\r\n"); return
                else: ch.w("500 what?\r\n")
        except Exception as e:
            self.note("server error: %r" % e)
        finally:
            try: s.close()
            except Exception: pass

def utf7(s):
    out = ""; buf = ""
    def flush():
        nonlocal out, buf
        if buf: out += "&" + base64.b64encode(buf.encode("utf-16-be")).decode().rstrip("=").replace("/", ",") + "-"; buf = ""
    for ch in s:
        if 32 <= ord(ch) < 127:
            flush(); out += "&-" if ch == "&" else ch
        else: buf += ch
    flush(); return out

class ImapFake(Base):
    """a mailbox in memory: folders {name: [ {uid, flags(set), raw(bytes)} ]}; users {name: password}"""
    def __init__(self, certs=None, tls="none", starttls=False, users=None, folders=None, tokens=None, bind="127.0.0.1"):
        super().__init__(certs, tls, bind); self.starttls = starttls; self.users = users or {"ann": "secret"}; self.tokens = tokens or {}
        self.folders = folders if folders is not None else {"INBOX": []}; self.uidnext = {k: 1 + max([m["uid"] for m in v] or [0]) for k, v in self.folders.items()}; self.uidvalidity = 7777
    def add(self, folder, raw, flags=()):
        uid = self.uidnext.setdefault(folder, 1); self.uidnext[folder] = uid + 1
        self.folders.setdefault(folder, []).append({"uid": uid, "flags": set(flags), "raw": raw}); return uid
    def serve(self, s):
        try:
            if self.tls == "implicit": s = self.ctx().wrap_socket(s, server_side=True)
            ch = Chan(s); secure = self.tls == "implicit"; auth = False; sel = None; ch.w("* OK fake IMAP ready\r\n")
            def caps(): return "IMAP4rev1 AUTH=XOAUTH2" + (" STARTTLS" if self.starttls and not secure else "") + (" LOGINDISABLED" if False else "")
            while True:
                l = ch.line()
                if l is None: return
                self.note(l)
                tag, _, rest = l.partition(" "); verb, _, args = rest.partition(" "); V = verb.upper()
                if V == "CAPABILITY": ch.w("* CAPABILITY %s\r\n%s OK done\r\n" % (caps(), tag))
                elif V == "STARTTLS":
                    ch.w("%s OK begin TLS\r\n" % tag); ch.upgrade(self.ctx()); secure = True
                elif V == "LOGIN":
                    import shlex
                    parts = shlex.split(args); ok = self.users.get(parts[0]) == parts[1]
                    if ok: auth = True; ch.w("%s OK logged in\r\n" % tag)
                    else: ch.w("%s NO [AUTHENTICATIONFAILED] bad credentials\r\n" % tag)
                elif V == "AUTHENTICATE":
                    blob = base64.b64decode(args.split(" ")[1]).decode(); name = blob.split("\x01")[0][5:]; tok = blob.split("\x01")[1][len("auth=Bearer "):]
                    if self.tokens.get(name) == tok: auth = True; ch.w("%s OK authenticated\r\n" % tag)
                    else: ch.w("+ eyJzdGF0dXMiOiI0MDEifQ==\r\n"); ch.line(); ch.w("%s NO token refused\r\n" % tag)
                elif not auth: ch.w("%s BAD login first\r\n" % tag)
                elif V == "LIST":
                    for name in sorted(self.folders):
                        ch.w('* LIST (\\HasNoChildren) "/" "%s"\r\n' % utf7(name).replace('"', '\\"'))
                    ch.w("%s OK listed\r\n" % tag)
                elif V in ("SELECT", "EXAMINE"):
                    import shlex
                    name = shlex.split(args)[0]
                    real = next((k for k in self.folders if utf7(k) == name or k == name), None)
                    if real is None: ch.w("%s NO no such folder\r\n" % tag); continue
                    sel = real; msgs = self.folders[sel]
                    ch.w("* %d EXISTS\r\n* 0 RECENT\r\n* OK [UIDVALIDITY %d] ok\r\n* OK [UIDNEXT %d] ok\r\n* FLAGS (\\Seen \\Answered \\Flagged \\Deleted \\Draft)\r\n%s OK [%s] done\r\n" % (len(msgs), self.uidvalidity, self.uidnext.get(sel, 1), tag, "READ-ONLY" if V == "EXAMINE" else "READ-WRITE"))
                elif V == "UID" and sel is not None:
                    sub, _, a2 = args.partition(" "); S = sub.upper(); msgs = self.folders[sel]
                    def uidset(spec):
                        out = set()
                        for part in spec.split(","):
                            if ":" in part:
                                a, b = part.split(":"); lo = int(a); hi = (max([m["uid"] for m in msgs] or [0]) if b == "*" else int(b)); out |= {m["uid"] for m in msgs if lo <= m["uid"] <= hi}
                            else: out |= {m["uid"] for m in msgs if m["uid"] == int(part)}
                        return out
                    if S == "SEARCH":
                        import shlex, email
                        toks = shlex.split(a2); hits = []
                        for m in msgs:
                            ok = True; i = 0; hdr = email.message_from_bytes(m["raw"])
                            while i < len(toks):
                                t = toks[i].upper()
                                if t == "ALL": pass
                                elif t == "UNSEEN": ok &= "\\Seen" not in m["flags"]
                                elif t == "SEEN": ok &= "\\Seen" in m["flags"]
                                elif t == "FROM": i += 1; ok &= toks[i].lower() in str(hdr["from"]).lower()
                                elif t == "SUBJECT": i += 1; ok &= toks[i].lower() in str(hdr["subject"]).lower()
                                i += 1
                            if ok: hits.append(m["uid"])
                        ch.w("* SEARCH%s\r\n%s OK searched\r\n" % ("".join(" %d" % u for u in hits), tag))
                    elif S == "FETCH":
                        spec, _, items = a2.partition(" "); ids = uidset(spec)
                        for k, m in enumerate(msgs):
                            if m["uid"] not in ids: continue
                            raw = m["raw"]; head = raw.split(b"\r\n\r\n", 1)[0] + b"\r\n\r\n"; out = b"* %d FETCH (UID %d" % (k + 1, m["uid"]); it = items.upper()
                            if "FLAGS" in it: out += b" FLAGS (" + " ".join(sorted(m["flags"])).encode() + b")"
                            if "RFC822.SIZE" in it: out += b" RFC822.SIZE %d" % len(raw)
                            if "BODY.PEEK[HEADER]" in it: out += b" BODY[HEADER] {%d}\r\n" % len(head) + head
                            elif "BODY.PEEK[]" in it: out += b" BODY[] {%d}\r\n" % len(raw) + raw
                            ch.w(out + b")\r\n")
                        ch.w("%s OK fetched\r\n" % tag)
                    elif S == "STORE":
                        spec, how, flagtxt = a2.split(" ", 2); fl = set(flagtxt.strip("()").split())
                        for m in msgs:
                            if m["uid"] in uidset(spec):
                                if how.upper() == "+FLAGS": m["flags"] |= fl
                                elif how.upper() == "-FLAGS": m["flags"] -= fl
                                else: m["flags"] = set(fl)
                        ch.w("%s OK stored\r\n" % tag)
                    else: ch.w("%s BAD unknown UID command\r\n" % tag)
                elif V == "EXPUNGE" and sel is not None:
                    msgs = self.folders[sel]; i = 0
                    while i < len(msgs):
                        if "\\Deleted" in msgs[i]["flags"]: del msgs[i]; ch.w("* %d EXPUNGE\r\n" % (i + 1))
                        else: i += 1
                    ch.w("%s OK expunged\r\n" % tag)
                elif V == "APPEND":
                    spec, n_txt = args.rsplit(" {", 1); n = int(n_txt.rstrip("}"))
                    folder = spec.split('"')[1] if spec.startswith('"') else spec.split(" ")[0]
                    flags = set(spec[spec.index("(") + 1:spec.index(")")].split()) if "(" in spec else set()
                    ch.w("+ ready\r\n"); data = ch.exact(n); ch.line()
                    self.add(folder, data, flags); ch.w("%s OK appended\r\n" % tag)
                elif V == "NOOP": ch.w("%s OK\r\n" % tag)
                elif V == "LOGOUT": ch.w("* BYE bye\r\n%s OK logout\r\n" % tag); return
                else: ch.w("%s BAD unknown command\r\n" % tag)
        except Exception as e:
            self.note("server error: %r" % e)
        finally:
            try: s.close()
            except Exception: pass


class Pop3Fake(Base):
    """a POP3 mailbox in memory: messages is a list of bytes; users {name: password}; starttls: offer STLS"""
    def __init__(self, certs=None, tls="none", starttls=False, users=None, messages=None, bind="127.0.0.1"):
        super().__init__(certs, tls, bind); self.starttls = starttls; self.users = users or {"ann": "secret"}; self.messages = list(messages or []); self.deleted = set(); self.committed = None
    def serve(self, s):
        try:
            if self.tls == "implicit": s = self.ctx().wrap_socket(s, server_side=True)
            ch = Chan(s); secure = self.tls == "implicit"; user = None; auth = False; ch.w("+OK fake POP3 ready\r\n"); gone = set()
            def stuff(b):
                out = []
                for ln in b.split(b"\r\n"):
                    out.append((b"." + ln) if ln.startswith(b".") else ln)
                return b"\r\n".join(out)
            while True:
                l = ch.line()
                if l is None: return
                self.note(l); parts = l.split(" "); V = parts[0].upper()
                if V == "STLS":
                    if not self.starttls or secure: ch.w("-ERR no\r\n"); continue
                    ch.w("+OK begin TLS\r\n"); ch.upgrade(self.ctx()); secure = True
                elif V == "USER": user = parts[1] if len(parts) > 1 else ""; ch.w("+OK\r\n")
                elif V == "PASS":
                    ok = self.users.get(user) == (l[5:] if len(l) > 5 else "")
                    if ok: auth = True; ch.w("+OK logged in\r\n")
                    else: ch.w("-ERR invalid password\r\n")
                elif not auth: ch.w("-ERR login first\r\n")
                elif V == "STAT":
                    live = [m for i, m in enumerate(self.messages) if i not in gone]; ch.w("+OK %d %d\r\n" % (len(live), sum(len(m) for m in live)))
                elif V in ("LIST", "UIDL"):
                    ch.w("+OK\r\n")
                    for i, m in enumerate(self.messages):
                        if i in gone: continue
                        ch.w(("%d %d\r\n" % (i + 1, len(m))) if V == "LIST" else ("%d UID%05d\r\n" % (i + 1, i + 1)))
                    ch.w(".\r\n")
                elif V in ("RETR", "TOP"):
                    i = int(parts[1]) - 1
                    if i < 0 or i >= len(self.messages) or i in gone: ch.w("-ERR no such message\r\n"); continue
                    m = self.messages[i]
                    if V == "TOP":
                        head, _, body = m.partition(b"\r\n\r\n"); m = head + b"\r\n\r\n" + b"\r\n".join(body.split(b"\r\n")[:int(parts[2])]) + b"\r\n"
                    if not m.endswith(b"\r\n"): m += b"\r\n"
                    ch.w(b"+OK\r\n" + stuff(m) + b".\r\n")
                elif V == "DELE":
                    i = int(parts[1]) - 1
                    if i < 0 or i >= len(self.messages) or i in gone: ch.w("-ERR no such message\r\n")
                    else: gone.add(i); ch.w("+OK deleted\r\n")
                elif V == "RSET": gone.clear(); ch.w("+OK\r\n")
                elif V == "NOOP": ch.w("+OK\r\n")
                elif V == "QUIT":
                    self.deleted |= gone; ch.w("+OK bye\r\n"); return
                else: ch.w("-ERR unknown\r\n")
        except Exception as e:
            self.note("server error: %r" % e)
        finally:
            try: s.close()
            except Exception: pass
