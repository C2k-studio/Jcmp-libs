// pop3 0.1.0 -- download mail by POP3 (RFC 1939): connect with TLS at once (995) or STLS, log in with USER / PASS, count the messages, list their sizes and unique ids, fetch a whole message or only its top, delete, quit.   #import <pop3>   (license: MPL-2.0)
//   using Pop3;   // the short form: then write the calls without Pop3::   (the full form Pop3::name(...) always works)
//   Pop3Client c = Pop3::connect("pop.example.org", 995, "tls");                       // security: "tls", "starttls" (the command STLS), "none"
//   if !c.ok { jerr << c.error << "\n"; return; }
//   c.login("ann@example.org", "password");                                            // USER and PASS: refused without TLS (except 127.0.0.1 / localhost)
//   c.stat();   c.count   c.octets                                                      // the number of messages and their size
//   c.list();   c.sizes[i] (the size of message i + 1)       c.uidl();   c.uids[i]     // the unique ids: they stay when other messages go
//   String raw = c.retr(3);   String top = c.top(3, 10);                                // message number 3 (from 1); the header and 10 lines of the body
//   c.dele(3);   c.rset();   c.quit();   c.free();                                      // the deleted messages go when you quit
// The text of a message comes back as bytes with CRLF line ends and the doubled dots taken out (byte stuffing). A line of 64 KB and a message of 100 MB are the limits. Not here: APOP, the AUTH command, pipelining.
#import <stdlib>
#import <mail>

struct Pop3Client {
    MailConn c;
    bool ok;
    String error;
    String host;
    bool secure;
    String status;             // the last answer line after +OK / -ERR
    i64 count;
    i64 octets;
    i64[] sizes;
    String[] uids;
    bool made;

    void free(self) { if !self.made { return; } self.made = false; self.c.free(); self.error.free(); self.host.free(); self.status.free(); self.sizes.free(); for i = 0 < self.uids.len; i++ { self.uids[i].free(); } self.uids.free(); }
    bool fail(self, String why) { self.ok = false; self.error = why + ""; return false; }
    // reads the status line: true for +OK; false for -ERR (the text is in status) or a broken connection
    bool reply(self) {
        String l = self.c.line();
        if l.len == 0 && (self.c.eof || self.c.error.len > 0) { String why = self.c.error + ""; if self.c.eof { why = "the server closed the connection"; } self.error = why + ""; self.status = ""; return false; }
        if l.starts_with("+OK") { self.status = l.slice(3, l.len).trim() + ""; return true; }
        self.status = l + "";
        if l.starts_with("-ERR") { self.status = l.slice(4, l.len).trim() + ""; }
        self.error = "the server refused: " + Mail::redact(self.status);
        return false;
    }
    bool cmd(self, String line) {
        if !self.c.send(line + "\r\n") { self.error = self.c.error + ""; return false; }
        return self.reply();
    }
    // the lines of a multi-line answer, up to the line with a single dot; the dot stuffing is taken out; joined with CRLF (a text of the lines, ending in CRLF)
    String body(self) {
        String o = "";
        i64 total = 0;
        while true {
            String l = self.c.line();
            if l.len == 0 && (self.c.eof || self.c.error.len > 0) { self.error = "the connection ended inside an answer"; return o; }
            if l == "." { return o; }
            if l.starts_with("..") { l = l.slice(1, l.len); }
            total += l.len + 2;
            if total > 104857600 { self.error = "a message over 100 MB is refused"; return o; }
            o.append(l);
            o.append("\r\n");
        }
        return o;
    }
    bool login(self, String user, String pass) {
        if !self.ok { return false; }
        if !(self.secure || self.c.is_loopback(self.host)) { return self.fail("refusing to send a password without TLS"); }
        if !self.cmd("USER " + user) { return self.fail("login refused: " + self.status); }
        if !self.cmd("PASS " + pass) { return self.fail("login refused: " + Mail::redact(self.status)); }
        return true;
    }
    bool stat(self) {
        if !self.ok { return false; }
        if !self.cmd("STAT") { return self.fail("STAT: " + self.status); }
        String[] w = self.status.split(" ");
        if w.len < 2 { return self.fail("STAT answered with something unexpected"); }
        self.count = w[0].to_int();
        self.octets = w[1].to_int();
        return true;
    }
    bool list(self) {
        if !self.ok { return false; }
        self.sizes.clear();
        if !self.cmd("LIST") { return self.fail("LIST: " + self.status); }
        String b = self.body();
        String[] ls = b.split("\r\n");
        for i = 0 < ls.len; i++ { String[] w = ls[i].split(" "); if w.len >= 2 { self.sizes.push(w[1].to_int()); } }
        ls.free();
        return true;
    }
    bool uidl(self) {
        if !self.ok { return false; }
        for i = 0 < self.uids.len; i++ { self.uids[i].free(); }
        self.uids.clear();
        if !self.cmd("UIDL") { return self.fail("UIDL: " + self.status); }
        String b = self.body();
        String[] ls = b.split("\r\n");
        for i = 0 < ls.len; i++ { String[] w = ls[i].split(" "); if w.len >= 2 { self.uids.push(w[1] + ""); } }
        ls.free();
        return true;
    }
    String retr(self, i64 n) {
        if !self.ok { return ""; }
        if !self.cmd("RETR " + stg(n)) { self.fail("RETR " + stg(n) + ": " + self.status); return ""; }
        return self.body();
    }
    String top(self, i64 n, i64 lines) {
        if !self.ok { return ""; }
        if !self.cmd("TOP " + stg(n) + " " + stg(lines)) { self.fail("TOP " + stg(n) + ": " + self.status); return ""; }
        return self.body();
    }
    bool dele(self, i64 n) { if !self.ok { return false; } if !self.cmd("DELE " + stg(n)) { return self.fail("DELE " + stg(n) + ": " + self.status); } return true; }
    bool rset(self) { if !self.ok { return false; } return self.cmd("RSET"); }
    void quit(self) { if self.c.fd >= 0 { self.cmd("QUIT"); } self.c.close(); }
}

struct Pop3 {
    static Pop3Client connect(String host, i64 port, String security) { return Pop3::connect_with(host, port, security, false); }
    static Pop3Client connect_with(String host, i64 port, String security, bool trust_loopback) {
        Pop3Client s;
        s.c = MailConn::make();
        s.c.trust_loopback = trust_loopback;
        s.ok = true; s.error = ""; s.host = host + ""; s.secure = false; s.status = ""; s.count = 0; s.octets = 0; s.sizes = arr(8); s.uids = arr(8); s.made = true;
        if security != "tls" && security != "starttls" && security != "none" { s.fail("the security is tls, starttls or none"); return s; }
        if !s.c.open(host, port, security == "tls") { s.fail(s.c.error + ""); return s; }
        s.secure = security == "tls";
        if !s.reply() { s.fail("the server did not greet: " + s.error + ""); return s; }
        if security == "starttls" {
            if !s.cmd("STLS") { s.fail("STLS was refused: " + s.status); return s; }
            if !s.c.upgrade(host) { s.fail(s.c.error + ""); return s; }
            s.secure = true;
        }
        return s;
    }
}
