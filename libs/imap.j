// imap 0.1.0 -- read and manage mail by IMAP4rev1 (RFC 3501): connect with TLS at once (993) or STARTTLS (143), log in (LOGIN or XOAUTH2), list the folders, select one, search, fetch the headers or the whole message, set flags, delete, append, log out.   #import <imap>   (license: MPL-2.0)
//   using Imap;   // the short form: then write the calls without Imap::   (the full form Imap::name(...) always works)
//   ImapClient c = Imap::connect("imap.example.org", 993, "tls");                      // security: "tls" (implicit), "starttls", "none" (a server of your own)
//   if !c.ok { jerr << c.error << "\n"; return; }                                       // c.ok false: c.error says why; c.status ("OK" "NO" "BAD") and c.text are the last answer
//   c.login("ann@example.org", "password");                                            // or c.login_xoauth2(user, access_token): true when the server said OK
//   c.list("*");                                                                       // the folders: c.f_name[i], c.f_flags[i] (the text inside the brackets), c.f_delim
//   c.select("INBOX", false);                                                          // true: read only (EXAMINE). Then c.exists, c.recent, c.uidvalidity, c.uidnext
//   i64[] ids = c.search("UNSEEN");                                                    // UIDs (UID SEARCH with that text: ALL, UNSEEN, FROM "x", SINCE 1-Jan-2026 ...)
//   c.fetch_headers("1:*");                                                            // a UID set: fills c.m_uid[i], c.m_flags[i], c.m_size[i], c.m_head[i] (the header bytes: give them to <mime>)
//   String raw = c.fetch_message(uid);                                                 // the whole message (BODY.PEEK[]: the \Seen flag is not set)
//   c.store(uid_set, "+FLAGS", "<flag>");   c.expunge();   c.append("Sent", "<flag>", raw);          // a flag is written with a backslash: Seen, Flagged, Deleted ... as in RFC 3501   c.logout();   c.free();
// Safe by default: the certificate is checked, a password is never sent without TLS (refused, except to 127.0.0.1 / localhost), the secrets are not kept in c.error or c.text. A literal ({n}) is read with a limit of 100 MB; a line of 64 KB.
// Folder names with letters outside ASCII are in "modified UTF-7": use Imap::utf7_decode / utf7_encode. Not here: IDLE, CONDSTORE, QRESYNC, SORT / THREAD, partial fetch of a body, NAMESPACE (planned).
#import <stdlib>
#import <mail>
#import <mime>

struct ImapClient {
    MailConn c;
    bool ok;
    String error;
    String status;             // OK, NO or BAD: the last tagged answer
    String text;               // the text after it
    i64 tag;
    String caps;
    String host;
    bool secure;
    String[] f_name;           // list()
    String[] f_flags;
    String f_delim;
    i64 exists;                // select()
    i64 recent;
    i64 uidvalidity;
    i64 uidnext;
    i64[] m_uid;               // fetch_headers()
    String[] m_flags;
    i64[] m_size;
    String[] m_head;
    String[] un;               // the untagged lines of the last command; a literal is a marker: byte 1, the number of the literal, byte 1
    String[] lits;
    bool made;

    void free(self) {
        if !self.made { return; }
        self.made = false;
        self.c.free(); self.error.free(); self.status.free(); self.text.free(); self.caps.free(); self.host.free(); self.f_delim.free();
        for i = 0 < self.f_name.len; i++ { self.f_name[i].free(); self.f_flags[i].free(); }
        for i = 0 < self.m_flags.len; i++ { self.m_flags[i].free(); self.m_head[i].free(); }
        self.clear_un();
        self.f_name.free(); self.f_flags.free(); self.m_uid.free(); self.m_flags.free(); self.m_size.free(); self.m_head.free(); self.un.free(); self.lits.free();
    }
    bool fail(self, String why) { self.ok = false; self.error = why + ""; return false; }
    void clear_un(self) {
        for i = 0 < self.un.len; i++ { self.un[i].free(); }
        for i = 0 < self.lits.len; i++ { self.lits[i].free(); }
        self.un.clear();
        self.lits.clear();
    }
    String marker(self, i64 k) { String m = ""; m.push((char)1); m.append(stg(k)); m.push((char)1); return m; }

    // sends "Tn text" and reads everything up to the tagged answer; the untagged lines are in un (with markers for literals). false when the connection broke.
    bool run(self, String line, String shown) {
        self.clear_un();
        self.tag += 1;
        String t = "T" + stg(self.tag);
        if !self.c.send(t + " " + line + "\r\n") { return self.fail(self.c.error + ""); }
        while true {
            String l = self.c.line();
            if l.len == 0 && (self.c.eof || self.c.error.len > 0) { String why = self.c.error + ""; if self.c.eof { why = "the server closed the connection"; } return self.fail(why); }
            if l.starts_with(t + " ") {
                String rest = l.slice(t.len + 1, l.len);
                i64 sp = rest.find(" ");
                if sp < 0 { self.status = rest + ""; self.text = ""; } else { self.status = rest.slice(0, sp).upper() + ""; self.text = rest.slice(sp + 1, rest.len) + ""; }
                return true;
            }
            // an untagged line, with literals: "... {12}" then 12 bytes then the rest of the line
            String full = l + "";
            while full.len > 2 && full[full.len - 1] == '}' {
                i64 ob = full.len - 1;
                while ob >= 0 && full[ob] != '{' { ob -= 1; }
                if ob < 0 { break; }
                String num = full.slice(ob + 1, full.len - 1);
                if num.len > 0 && num[num.len - 1] == '+' { num = num.slice(0, num.len - 1); }
                bool digits = num.len > 0;
                for i = 0 < num.len; i++ { if num[i] < '0' || num[i] > '9' { digits = false; } }
                if !digits { break; }
                i64 n = num.to_int();
                String data = self.c.take(n);
                if data.len != n { return self.fail("the connection ended inside a literal"); }
                self.lits.push(data);
                full = full.slice(0, ob) + self.marker(self.lits.len - 1) + self.c.line();
            }
            self.un.push(full);
        }
        return true;
    }
    // run and demand OK
    bool must(self, String line, String what) {
        if !self.run(line, "") { return false; }
        if self.status != "OK" { return self.fail(what + " was refused: " + self.status + " " + Mail::redact(self.text)); }
        return true;
    }
    bool has(self, String cap) { String hay = " " + self.caps + " "; String probe = " " + cap.upper() + " "; return hay.find(probe) >= 0; }
    bool read_caps(self) {
        if !self.must("CAPABILITY", "CAPABILITY") { return false; }
        self.caps = "";
        for i = 0 < self.un.len; i++ { if self.un[i].upper().starts_with("* CAPABILITY ") { self.caps = self.un[i].slice(13, self.un[i].len).upper() + ""; } }
        return true;
    }
    bool may_send_secret(self) { return self.secure || self.c.is_loopback(self.host); }
    static String quote(String s) { String o = "\""; for i = 0 < s.len; i++ { if s[i] == '"' || s[i] == '\\' { o.push('\\'); } o.push(s[i]); } o.push('"'); return o; }

    bool login(self, String user, String pass) {
        if !self.ok { return false; }
        if !self.may_send_secret() { return self.fail("refusing to send a password without TLS"); }
        if !self.run("LOGIN " + ImapClient::quote(user) + " " + ImapClient::quote(pass), "") { return false; }
        if self.status != "OK" { return self.fail("login refused: " + self.status + " " + Mail::redact(self.text)); }
        return true;
    }
    bool login_xoauth2(self, String user, String token) {
        if !self.ok { return false; }
        if !self.may_send_secret() { return self.fail("refusing to send a token without TLS"); }
        String blob = "user=" + user;
        blob.push((char)1);
        blob.append("auth=Bearer " + token);
        blob.push((char)1);
        blob.push((char)1);
        self.tag += 1;
        String t = "T" + stg(self.tag);
        if !self.c.send(t + " AUTHENTICATE XOAUTH2 " + Mime::base64_encode(blob, false) + "\r\n") { return self.fail(self.c.error + ""); }
        while true {
            String l = self.c.line();
            if l.len == 0 && (self.c.eof || self.c.error.len > 0) { return self.fail("the server closed the connection"); }
            if l.starts_with("+ ") || l == "+" { self.c.send("\r\n"); continue; }
            if l.starts_with(t + " ") { String rest = l.slice(t.len + 1, l.len); if rest.upper().starts_with("OK") { return true; } return self.fail("login refused: " + Mail::redact(rest)); }
        }
        return false;
    }
    bool list(self, String pattern) {
        if !self.ok { return false; }
        for i = 0 < self.f_name.len; i++ { self.f_name[i].free(); self.f_flags[i].free(); }
        self.f_name.clear();
        self.f_flags.clear();
        if !self.must("LIST \"\" " + ImapClient::quote(pattern), "LIST") { return false; }
        for i = 0 < self.un.len; i++ {
            String l = self.un[i] + "";
            if !l.upper().starts_with("* LIST ") { continue; }
            i64 ob = l.find("(");
            i64 cb = l.find(")");
            if ob < 0 || cb < ob { continue; }
            String flags = l.slice(ob + 1, cb);
            String rest = l.slice(cb + 1, l.len).trim();
            // the delimiter: "/" or NIL, then the name: atom, "quoted" or a literal marker
            String delim = "";
            if rest.starts_with("\"") { String t = rest.slice(1, rest.len); i64 q2 = t.find("\""); delim = t.slice(0, q2) + ""; rest = t.slice(q2 + 1, t.len).trim(); }
            else if rest.upper().starts_with("NIL") { rest = rest.slice(3, rest.len).trim(); }
            self.f_delim = delim + "";
            String name = rest + "";
            if name.starts_with("\"") && name.len >= 2 { name = name.slice(1, name.len - 1); String un = ""; i64 k = 0; while k < name.len { if name[k] == '\\' && k + 1 < name.len { k += 1; } un.push(name[k]); k += 1; } name = un; }
            self.f_name.push(name + "");
            self.f_flags.push(flags + "");
        }
        return true;
    }
    bool select(self, String folder, bool readonly) {
        if !self.ok { return false; }
        String verb = "SELECT ";
        if readonly { verb = "EXAMINE "; }
        if !self.must(verb + ImapClient::quote(folder), "SELECT") { return false; }
        self.exists = 0; self.recent = 0; self.uidvalidity = 0; self.uidnext = 0;
        for i = 0 < self.un.len; i++ {
            String l = self.un[i] + "";
            String up = l.upper();
            if up.starts_with("* ") && up.ends_with(" EXISTS") { self.exists = l.slice(2, l.len - 7).to_int(); }
            if up.starts_with("* ") && up.ends_with(" RECENT") { self.recent = l.slice(2, l.len - 7).to_int(); }
            i64 a = up.find("[UIDVALIDITY ");
            if a >= 0 { String r = l.slice(a + 13, l.len); self.uidvalidity = r.slice(0, r.find("]")).to_int(); }
            i64 b = up.find("[UIDNEXT ");
            if b >= 0 { String r = l.slice(b + 9, l.len); self.uidnext = r.slice(0, r.find("]")).to_int(); }
        }
        return true;
    }
    // the UIDs that match (criteria such as ALL, UNSEEN, FROM "x", SUBJECT "x", SINCE 1-Jan-2026); an empty list when none or on an error (look at c.ok / c.error)
    i64[] search(self, String criteria) {
        i64[] out = arr(8);
        if !self.ok { return out; }
        if !self.must("UID SEARCH " + criteria, "SEARCH") { return out; }
        for i = 0 < self.un.len; i++ {
            String l = self.un[i] + "";
            if !l.upper().starts_with("* SEARCH") { continue; }
            String[] w = l.slice(8, l.len).trim().split(" ");
            for k = 0 < w.len; k++ { if w[k].len > 0 { out.push(w[k].to_int()); } }
        }
        return out;
    }
    // the value after a key in the text of one FETCH answer ("UID 14", "RFC822.SIZE 2048"), or -1
    static i64 number_after(String l, String key) {
        String up = l.upper();
        i64 a = up.find(" " + key + " ");
        if a < 0 { a = up.find("(" + key + " "); }
        if a < 0 { return 0 - 1; }
        String r = l.slice(a + key.len + 2, l.len);
        String d = "";
        for i = 0 < r.len; i++ { if r[i] >= '0' && r[i] <= '9' { d.push(r[i]); } else { break; } }
        if d.len == 0 { return 0 - 1; }
        return d.to_int();
    }
    String literal_after(self, String l, String key) {
        i64 a = l.upper().find(key);
        if a < 0 { return ""; }
        String r = l.slice(a + key.len, l.len);
        i64 m = r.find("\x01");
        if m < 0 { return ""; }
        String t = r.slice(m + 1, r.len);
        i64 e = t.find("\x01");
        return self.lits[t.slice(0, e).to_int()] + "";
    }
    bool fetch_headers(self, String uid_set) {
        if !self.ok { return false; }
        for i = 0 < self.m_flags.len; i++ { self.m_flags[i].free(); self.m_head[i].free(); }
        self.m_uid.clear(); self.m_flags.clear(); self.m_size.clear(); self.m_head.clear();
        if !self.must("UID FETCH " + uid_set + " (UID FLAGS RFC822.SIZE BODY.PEEK[HEADER])", "FETCH") { return false; }
        for i = 0 < self.un.len; i++ {
            String l = self.un[i] + "";
            if l.upper().find(" FETCH (") < 0 { continue; }
            i64 fo = l.upper().find("FLAGS (");
            String flags = "";
            if fo >= 0 { String r = l.slice(fo + 7, l.len); flags = r.slice(0, r.find(")")) + ""; }
            self.m_uid.push(ImapClient::number_after(l, "UID"));
            self.m_size.push(ImapClient::number_after(l, "RFC822.SIZE"));
            self.m_flags.push(flags + "");
            self.m_head.push(self.literal_after(l, "BODY[HEADER]"));
        }
        return true;
    }
    String fetch_message(self, i64 uid) {
        if !self.ok { return ""; }
        if !self.must("UID FETCH " + stg(uid) + " (BODY.PEEK[])", "FETCH") { return ""; }
        for i = 0 < self.un.len; i++ {
            String l = self.un[i] + "";
            if l.upper().find(" FETCH (") < 0 { continue; }
            return self.literal_after(l, "BODY[]");
        }
        self.fail("the server sent no message for UID " + stg(uid));
        return "";
    }
    // how is +FLAGS (add), -FLAGS (remove) or FLAGS (set); flag_text is the flags separated by spaces
    bool store(self, String uid_set, String how, String flag_text) {
        if !self.ok { return false; }
        return self.must("UID STORE " + uid_set + " " + how + " (" + flag_text + ")", "STORE");
    }
    bool expunge(self) { if !self.ok { return false; } return self.must("EXPUNGE", "EXPUNGE"); }
    // puts a message in a folder (flag_text "" for none); the server says + and waits for the bytes
    bool append(self, String folder, String flag_text, String raw) {
        if !self.ok { return false; }
        self.clear_un();
        self.tag += 1;
        String t = "T" + stg(self.tag);
        String fl = "";
        if flag_text.len > 0 { fl = " (" + flag_text + ")"; }
        String body = raw + "";
        if !self.c.send(t + " APPEND " + ImapClient::quote(folder) + fl + " {" + stg(body.len) + "}\r\n") { return self.fail(self.c.error + ""); }
        String l = self.c.line();
        if !l.starts_with("+") { return self.fail("APPEND was refused: " + Mail::redact(l)); }
        if !self.c.send(body + "\r\n") { return self.fail(self.c.error + ""); }
        while true {
            String r = self.c.line();
            if r.len == 0 && (self.c.eof || self.c.error.len > 0) { return self.fail("the server closed the connection"); }
            if r.starts_with(t + " ") { if r.slice(t.len + 1, r.len).upper().starts_with("OK") { return true; } return self.fail("APPEND was refused: " + Mail::redact(r)); }
        }
        return false;
    }
    void logout(self) { if self.c.fd >= 0 { self.run("LOGOUT", ""); } self.c.close(); }
}

struct Imap {
    static ImapClient connect(String host, i64 port, String security) { return Imap::connect_with(host, port, security, false); }
    // trust_loopback true: a server on 127.0.0.1 / localhost is not checked for a certificate (tests only)
    static ImapClient connect_with(String host, i64 port, String security, bool trust_loopback) {
        ImapClient s;
        s.c = MailConn::make();
        s.c.trust_loopback = trust_loopback;
        s.ok = true; s.error = ""; s.status = ""; s.text = ""; s.tag = 0; s.caps = ""; s.host = host + ""; s.secure = false; s.f_delim = ""; s.exists = 0; s.recent = 0; s.uidvalidity = 0; s.uidnext = 0;
        s.f_name = arr(8); s.f_flags = arr(8); s.m_uid = arr(8); s.m_flags = arr(8); s.m_size = arr(8); s.m_head = arr(8); s.un = arr(8); s.lits = arr(4);
        s.made = true;
        if security != "tls" && security != "starttls" && security != "none" { s.fail("the security is tls, starttls or none"); return s; }
        if !s.c.open(host, port, security == "tls") { s.fail(s.c.error + ""); return s; }
        s.secure = security == "tls";
        String g = s.c.line();
        if !g.starts_with("* OK") && !g.starts_with("* PREAUTH") { s.fail("the server did not greet: " + Mail::redact(g)); return s; }
        if !s.read_caps() { return s; }
        if security == "starttls" {
            if !s.has("STARTTLS") { s.fail("the server does not offer STARTTLS"); return s; }
            if !s.must("STARTTLS", "STARTTLS") { return s; }
            if !s.c.upgrade(host) { s.fail(s.c.error + ""); return s; }
            s.secure = true;
            if !s.read_caps() { return s; }
        }
        return s;
    }
    // modified UTF-7 of folder names (RFC 3501 5.1.3): "&AOk-" is "é"; & is written &-
    static String utf7_decode(String s) {
        String o = "";
        i64 i = 0;
        while i < s.len {
            if s[i] == '&' {
                i64 e = i + 1;
                while e < s.len && s[e] != '-' { e += 1; }
                String b = s.slice(i + 1, e);
                if b.len == 0 { o.push('&'); }
                else {
                    String std = "";
                    for k = 0 < b.len; k++ { if b[k] == ',' { std.push('/'); } else { std.push(b[k]); } }
                    String raw = Mime::base64_decode(std);
                    i64 k = 0;
                    while k + 1 < raw.len {
                        i64 u = ((raw[k] & 255) << 8) | (raw[k + 1] & 255);
                        k += 2;
                        if u >= 55296 && u < 56320 && k + 1 < raw.len { i64 lo = ((raw[k] & 255) << 8) | (raw[k + 1] & 255); k += 2; u = 65536 + ((u - 55296) << 10) + (lo - 56320); }
                        o.append(Utf8::encode(u));
                    }
                }
                i = e + 1;
                continue;
            }
            o.push(s[i]);
            i += 1;
        }
        return o;
    }
    static String utf7_encode(String s) {
        String o = "";
        i64 n = Utf8::count(s);
        i64 k = 0;
        while k < n {
            i64 cp = Utf8::at(s, k);
            if cp == 38 { o.append("&-"); k += 1; continue; }
            if cp >= 32 && cp < 127 { o.push((char)cp); k += 1; continue; }
            String raw = "";
            while k < n {
                i64 c2 = Utf8::at(s, k);
                if c2 >= 32 && c2 < 127 { break; }
                if c2 >= 65536 { i64 v = c2 - 65536; i64 hi = 55296 + (v >> 10); i64 lo = 56320 + (v & 1023); raw.push((char)(hi >> 8)); raw.push((char)(hi & 255)); raw.push((char)(lo >> 8)); raw.push((char)(lo & 255)); }
                else { raw.push((char)(c2 >> 8)); raw.push((char)(c2 & 255)); }
                k += 1;
            }
            String b = Mime::base64_encode(raw, false);
            String t = "";
            for q = 0 < b.len; q++ { if b[q] == '=' { continue; } if b[q] == '/' { t.push(','); } else { t.push(b[q]); } }
            o.append("&" + t + "-");
        }
        return o;
    }
}
