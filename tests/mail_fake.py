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
