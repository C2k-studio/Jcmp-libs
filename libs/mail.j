// mail 0.1.0 -- the connection that the mail libraries share: a socket to a mail server, plain, with TLS from the start (smtps 465, imaps 993, pop3s 995) or upgraded after a plain talk (STARTTLS), a reader of lines and of exact numbers of bytes, and a way to keep secrets out of logs.   #import <mail>   (license: MPL-2.0)
//   using Mail;   // the short form: then write the calls without Mail::   (the full form Mail::name(...) always works)
//   MailConn c = MailConn::make();   c.timeout = 20;                        // seconds to wait for the server (default 15)
//   bool ok = c.open("mail.example.org", 587, false);                       // host, port, tls from the start (true: smtps / imaps); false: plain until c.upgrade(host)
//   if !ok { jout << c.error << "\n"; }                                     // c.error says what failed: the name, the connection, the certificate (a bad certificate is refused: there is no way to switch the check off for a real host)
//   bool up = c.upgrade("mail.example.org");                                // STARTTLS: after the server said "go ahead", the same socket talks TLS (the certificate is checked for that name)
//   c.send("EHLO me\r\n");   String line = c.line();   String five = c.take(5);   c.close();     // line(): up to the end of the line without CRLF ("" at the end with c.eof true); take(n): exactly n bytes (an IMAP literal)
//   Mail::redact("AUTH PLAIN dGVzdA==")  // "AUTH PLAIN ***"   hides the secret of AUTH, LOGIN, PASS and XOAUTH2 lines and "Bearer ..." in a text that is going to a log
// TLS is the 1.3 of the std library: a server that only speaks TLS 1.2 gives the error "the server does not speak TLS 1.3". The certificate chain, the dates and the host name are checked against the CA files of the std (J2K_CA, SSL_CERT_FILE, the system store).
// For tests against a server of your own on this machine: c.trust_loopback = true lets a connection to 127.0.0.1 / localhost skip the certificate check (only those two names: any other host is still checked).
// A line is at most 65536 bytes (longer: error "line too long"); a take() is at most 100 MB. Not safe for two threads at once.
#import <stdlib>
#import <net>

struct MailConn {
    i64 fd;
    i64 tls;                   // the handle of the TLS connection, 0 when the talk is plain
    String buf;                // bytes read and not yet given
    String error;
    String host;
    i64 timeout;
    bool eof;
    bool trust_loopback;
    bool made;

    static MailConn make() {
        MailConn c;
        c.fd = 0 - 1; c.tls = 0; c.buf = ""; c.error = ""; c.host = ""; c.timeout = 15; c.eof = false; c.trust_loopback = false; c.made = true;
        return c;
    }
    void free(self) { if !self.made { return; } self.close(); self.made = false; self.buf.free(); self.error.free(); self.host.free(); }
    bool is_loopback(self, String h) { return h == "127.0.0.1" || h == "localhost"; }
    bool fail(self, String why) { self.error = why + ""; return false; }

    // connects; tls true: TLS at once. False and c.error filled on a failure.
    bool open(self, String host, i64 port, bool tls) {
        self.close();
        self.host = host + "";
        self.eof = false;
        self.buf = "";
        self.error = "";
        Result<String, Error> ip = Net::dns_try_lookup(host);
        String addr = "";
        switch ip { Result::Ok(a): { addr = a; } Result::Err(e): { return self.fail("cannot find the server " + host + ": " + e.message); } }
        Result<i64, Error> r = Net::tcp_connect(addr, port);
        switch r { Result::Ok(f): { self.fd = f; } Result::Err(e): { return self.fail("cannot connect to " + host + ":" + stg(port) + ": " + e.message); } }
        Sys::set_receive_timeout(self.fd, self.timeout);
        Sys::set_send_timeout(self.fd, self.timeout);
        if tls { return self.upgrade(host); }
        return true;
    }
    // TLS on the open socket (STARTTLS, or at once); the certificate is checked for `host`
    bool upgrade(self, String host) {
        if self.fd < 0 { return self.fail("not connected"); }
        i64 insecure = 0;
        if self.trust_loopback && self.is_loopback(host) { insecure = 1; }
        Result<i64, Error> r = Crypto::tls_connect(self.fd, host, insecure);
        switch r {
            Result::Ok(h): { self.tls = h; self.buf = ""; Sys::set_receive_timeout(self.fd, self.timeout); return true; }
            Result::Err(e): { self.fd = 0 - 1; return self.fail("TLS to " + host + " failed: " + e.message); }
        }
        return false;
    }
    bool send(self, String data) {
        if self.fd < 0 { return self.fail("not connected"); }
        if self.tls != 0 { if !Crypto::tls_send(self.tls, data) { return self.fail("the connection broke while sending"); } return true; }
        Result<i64, Error> r = Net::send(self.fd, data);
        switch r { Result::Ok(n): { return true; } Result::Err(e): { return self.fail("send failed: " + e.message); } }
        return false;
    }
    // one more piece of data into the buffer; false at the end of the connection, a timeout or an error
    bool fill(self) {
        if self.fd < 0 { return false; }
        String more = "";
        if self.tls != 0 { more = Crypto::tls_recv(self.tls); }
        else {
            Result<String, Error> r = Net::recv(self.fd, 16384);
            switch r { Result::Ok(v): { more = v; } Result::Err(e): { if e.message.find("timed out") >= 0 { self.error = "the server did not answer in time (" + stg(self.timeout) + " s)"; } else { self.error = "receive failed: " + e.message; } return false; } }
        }
        if more.len == 0 { self.eof = true; return false; }
        self.buf.append(more);
        return true;
    }
    // a line without its CRLF ("" and c.eof or c.error set when the server is gone or too slow)
    String line(self) {
        while true {
            i64 nl = self.buf.find("\n");
            if nl >= 0 {
                String l = self.buf.slice(0, nl);
                self.buf = self.buf.slice(nl + 1, self.buf.len);
                if l.len > 0 && l[l.len - 1] == '\r' { l = l.slice(0, l.len - 1); }
                return l;
            }
            if self.buf.len > 65536 { self.error = "line too long"; return ""; }
            if !self.fill() { String rest = self.buf + ""; self.buf = ""; if rest.len > 0 { return rest; } if self.error.len == 0 && !self.eof { self.error = "the server did not answer in time"; } return ""; }
        }
        return "";
    }
    // exactly n bytes (less when the connection ends: check the length)
    String take(self, i64 n) {
        if n > 104857600 { self.error = "a literal over 100 MB is refused"; return ""; }
        while self.buf.len < n { if !self.fill() { break; } }
        i64 k = n;
        if self.buf.len < k { k = self.buf.len; }
        String out = self.buf.slice(0, k);
        self.buf = self.buf.slice(k, self.buf.len);
        return out;
    }
    void close(self) {
        if self.tls != 0 { Crypto::tls_close(self.tls); self.tls = 0; self.fd = 0 - 1; }
        else if self.fd >= 0 { Sys::close(self.fd); self.fd = 0 - 1; }
    }
}

struct Mail {
    // hides secrets in one line of a log: the argument of AUTH / LOGIN / PASS, a base64 token after AUTH XOAUTH2, "Bearer xxx"
    static String redact(String text) {
        String[] lines = text.split("\n");
        String o = "";
        for i = 0 < lines.len; i++ {
            String l = lines[i] + "";
            String up = l.upper();
            String out = l;
            i64 a = up.find("AUTH PLAIN ");
            if a >= 0 { out = l.slice(0, a + 11) + "***"; }
            i64 b = up.find("AUTH XOAUTH2 ");
            if b >= 0 { out = l.slice(0, b + 13) + "***"; }
            i64 c = up.find(" LOGIN ");
            if c >= 0 { out = l.slice(0, c + 7) + "***"; }
            if up.starts_with("PASS ") { out = "PASS ***"; }
            i64 d = up.find("BEARER ");
            if d >= 0 { out = out.slice(0, d + 7) + "***"; }
            if i > 0 { o.push('\n'); }
            o.append(out);
        }
        return o;
    }
}
