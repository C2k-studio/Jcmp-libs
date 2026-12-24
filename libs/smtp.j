// smtp 0.1.0 -- send mail by SMTP (RFC 5321): connect with TLS at once (465) or STARTTLS (587) or plain (a server of your own), log in with PLAIN, LOGIN or XOAUTH2, send a message (the text of <mime>) to some addresses, quit.   #import <smtp>   (license: MPL-2.0)
//   using Smtp;   // the short form: then write the calls without Smtp::   (the full form Smtp::name(...) always works)
//   SmtpClient s = Smtp::connect("smtp.example.org", 587, "starttls", "my.host");     // security: "tls" (implicit), "starttls", "none"; the last name is what you say in EHLO
//   if !s.ok { jerr << s.error << "\n"; return; }                                       // s.ok false: s.error says why; s.code and s.reply are the last answer of the server
//   s.auth_plain("ann@example.org", "password");        // or s.auth_login(user, pass), s.auth_xoauth2(user, access_token): true when the server said 235
//   bool sent = s.send("ann@example.org", "bob@example.org, carol@example.org", raw);   // raw: the whole message (from <mime>: MimeBuild.render); false: s.error and s.rejected (the addresses that the server refused)
//   s.quit();   s.free();
// Safe by default: the certificate of the server is checked (there is no switch for a real host); a password is never sent without TLS (a refusal with an error), except to 127.0.0.1 / localhost; the secrets are not kept in s.error or s.reply.
// The message is sent as it is, with its line ends made CRLF and a dot at the start of a line doubled (RFC 5321 4.5.2). The server's SIZE limit is checked before DATA. Not here: pipelining, DSN, SMTPUTF8, CRAM-MD5.
#import <stdlib>
#import <mail>
#import <mime>

struct SmtpClient {
    MailConn c;
    bool ok;
    String error;
    i64 code;                  // the number of the last answer, 0 when there was none
    String reply;              // its text (all the lines)
    String caps;               // the lines of the answer to EHLO, upper case, one on each line
    String host;
    bool secure;               // the talk is encrypted
    String rejected;           // the recipients that the server refused, a text with ", " between
    i64 size_limit;            // from the SIZE extension, 0 when not given
    bool made;

    void free(self) { if !self.made { return; } self.made = false; self.c.free(); self.error.free(); self.reply.free(); self.caps.free(); self.host.free(); self.rejected.free(); }
    bool fail(self, String why) { self.ok = false; self.error = why + ""; return false; }
    // reads one answer (lines "250-..." then "250 ..."): the number, or 0 on a failure
    i64 read_reply(self) {
        String all = "";
        i64 num = 0;
        while true {
            String l = self.c.line();
            if l.len == 0 && (self.c.eof || self.c.error.len > 0) { self.code = 0; self.reply = all + ""; self.error = "no answer from the server: " + self.c.error; if self.c.eof { self.error = "the server closed the connection"; } return 0; }
            if l.len < 3 { continue; }
            num = l.slice(0, 3).to_int();
            if all.len > 0 { all.push('\n'); }
            all.append(l.slice(0, l.len));
            if l.len == 3 || l[3] == ' ' { break; }
        }
        self.code = num;
        self.reply = all + "";
        return num;
    }
    i64 cmd(self, String line) {
        if !self.c.send(line + "\r\n") { self.error = self.c.error + ""; return 0; }
        return self.read_reply();
    }
    bool has(self, String cap) { String probe = "\n" + cap.upper(); String hay = "\n" + self.caps; return hay.find(probe) >= 0; }
    bool ehlo(self, String name) {
        i64 n = self.cmd("EHLO " + name);
        if n != 250 { return self.fail("EHLO was refused: " + self.reply); }
        self.caps = "";
        String[] ls = self.reply.split("\n");
        for i = 1 < ls.len; i++ { if ls[i].len > 4 { if self.caps.len > 0 { self.caps.push('\n'); } self.caps.append(ls[i].slice(4, ls[i].len).upper()); } }
        self.size_limit = 0;
        String[] cs = self.caps.split("\n");
        for i = 0 < cs.len; i++ { if cs[i].starts_with("SIZE ") { self.size_limit = cs[i].slice(5, cs[i].len).to_int(); } }
        return true;
    }
    bool may_send_secret(self) { return self.secure || self.c.is_loopback(self.host); }
    bool auth_plain(self, String user, String pass) {
        if !self.ok { return false; }
        if !self.may_send_secret() { return self.fail("refusing to send a password without TLS"); }
        String blob = "";
        blob.push((char)0); blob.append(user); blob.push((char)0); blob.append(pass);
        i64 n = self.cmd("AUTH PLAIN " + Mime::base64_encode(blob, false));
        if n != 235 { return self.fail("login refused: " + stg(n) + " " + Mail::redact(self.reply)); }
        return true;
    }
    bool auth_login(self, String user, String pass) {
        if !self.ok { return false; }
        if !self.may_send_secret() { return self.fail("refusing to send a password without TLS"); }
        i64 n = self.cmd("AUTH LOGIN");
        if n != 334 { return self.fail("AUTH LOGIN is not accepted: " + self.reply); }
        n = self.cmd(Mime::base64_encode(user, false));
        if n != 334 { return self.fail("login refused: " + self.reply); }
        n = self.cmd(Mime::base64_encode(pass, false));
        if n != 235 { return self.fail("login refused: " + stg(n) + " " + Mail::redact(self.reply)); }
        return true;
    }
    bool auth_xoauth2(self, String user, String token) {
        if !self.ok { return false; }
        if !self.may_send_secret() { return self.fail("refusing to send a token without TLS"); }
        String blob = "user=" + user;
        blob.push((char)1);
        blob.append("auth=Bearer " + token);
        blob.push((char)1);
        blob.push((char)1);
        i64 n = self.cmd("AUTH XOAUTH2 " + Mime::base64_encode(blob, false));
        if n == 334 { n = self.cmd(""); }
        if n != 235 { return self.fail("login refused: " + stg(n) + " " + Mail::redact(self.reply)); }
        return true;
    }
    static String angle(String a) { String t = a.trim(); if t.starts_with("<") { return t + ""; } return "<" + t + ">"; }
    // the message with CRLF line ends and the dots at a line start doubled, ended by CRLF . CRLF
    static String data_form(String raw) {
        String o = "";
        String[] ls = raw.split("\n");
        for i = 0 < ls.len; i++ {
            String l = ls[i] + "";
            if i == ls.len - 1 && l.len == 0 { break; }
            if l.len > 0 && l[l.len - 1] == '\r' { l = l.slice(0, l.len - 1); }
            if l.len > 0 && l[0] == '.' { o.push('.'); }
            o.append(l);
            o.append("\r\n");
        }
        o.append(".\r\n");
        ls.free();
        return o;
    }
    bool send(self, String from, String to_list, String raw) {
        if !self.ok { return false; }
        self.rejected = "";
        if self.size_limit > 0 && raw.len > self.size_limit { return self.fail("the message is " + stg(raw.len) + " bytes and the server takes at most " + stg(self.size_limit)); }
        i64 n = self.cmd("MAIL FROM:" + SmtpClient::angle(from));
        if n != 250 { return self.fail("the sender was refused: " + self.reply); }
        String[] names = arr(4);
        String[] addrs = arr(4);
        Mime::address_list(to_list, names, addrs);
        i64 good = 0;
        for i = 0 < addrs.len; i++ {
            n = self.cmd("RCPT TO:" + SmtpClient::angle(addrs[i]));
            if n == 250 || n == 251 { good += 1; } else { if self.rejected.len > 0 { self.rejected.append(", "); } self.rejected.append(addrs[i]); }
        }
        names.free();
        addrs.free();
        if good == 0 { self.cmd("RSET"); return self.fail("no recipient was accepted: " + self.rejected); }
        n = self.cmd("DATA");
        if n != 354 { return self.fail("DATA was refused: " + self.reply); }
        if !self.c.send(SmtpClient::data_form(raw)) { return self.fail(self.c.error + ""); }
        n = self.read_reply();
        if n != 250 { return self.fail("the message was refused: " + self.reply); }
        if self.rejected.len > 0 { self.error = "sent, but these recipients were refused: " + self.rejected; }
        return true;
    }
    void quit(self) { if self.c.fd >= 0 { self.cmd("QUIT"); } self.c.close(); }
}

struct Smtp {
    // connects, reads the greeting, says EHLO; with "starttls" upgrades and says EHLO again. Look at s.ok.
    static SmtpClient connect(String host, i64 port, String security, String ehlo_name) { return Smtp::connect_with(host, port, security, ehlo_name, false); }
    // trust_loopback true: a server on 127.0.0.1 / localhost is not checked for a certificate (tests only)
    static SmtpClient connect_with(String host, i64 port, String security, String ehlo_name, bool trust_loopback) {
        SmtpClient s;
        s.c = MailConn::make();
        s.c.trust_loopback = trust_loopback;
        s.ok = true; s.error = ""; s.code = 0; s.reply = ""; s.caps = ""; s.host = host + ""; s.secure = false; s.rejected = ""; s.size_limit = 0; s.made = true;
        if security != "tls" && security != "starttls" && security != "none" { s.fail("the security is tls, starttls or none"); return s; }
        if !s.c.open(host, port, security == "tls") { s.fail(s.c.error + ""); return s; }
        s.secure = security == "tls";
        i64 n = s.read_reply();
        if n != 220 { s.fail("the server did not greet: " + s.error + " " + s.reply); return s; }
        if !s.ehlo(ehlo_name) { return s; }
        if security == "starttls" {
            if !s.has("STARTTLS") { s.fail("the server does not offer STARTTLS"); return s; }
            n = s.cmd("STARTTLS");
            if n != 220 { s.fail("STARTTLS was refused: " + s.reply); return s; }
            if !s.c.upgrade(host) { s.fail(s.c.error + ""); return s; }
            s.secure = true;
            if !s.ehlo(ehlo_name) { return s; }
        }
        return s;
    }
}
