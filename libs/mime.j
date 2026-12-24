// mime 0.1.0 -- e-mail messages (RFC 5322 / 2045 / 2047 / 2231): read a message into its headers and parts (multipart, base64, quoted-printable, charsets), write one, words of other alphabets in headers, address lists, dates.   #import <mime>   (license: MPL-2.0)
//   using Mime;   // the short form: then write the calls without Mime::   (the full form Mime::name(...) always works)
//   MimeMsg m = Mime::parse(raw);                         // raw: the bytes of the message; it never fails: a broken message gives what could be read (m.problems says what was wrong)
//   m.header("subject")   m.header("from")                // the value, unfolded and with the encoded words (=?utf-8?B?...?=) decoded; the name in any case; "" when missing
//   for i = 0 < m.parts(); i++ { m.ctype(i) ("text/plain")  m.filename(i)  m.charset(i)  m.is_attachment(i)  m.text(i) (the body as UTF-8)  m.bytes(i) (the body decoded, any bytes)  m.parent(i) }     // part 0 is the whole message; a multipart has children
//   m.first_text("text/plain")  m.first_text("text/html")  // the text of the first part of that type, or ""
//   MimeBuild b = MimeBuild::make();   b.header("From", "Ann <ann@example.org>");   b.header("To", "bob@example.org");   b.header("Subject", "สวัสดี");   b.text("hello");   b.attach("a.txt", "text/plain", bytes);
//   String raw = b.render(1700000000000);                  // the message as bytes (CRLF lines, UTF-8 text sent as base64, a Date and a Message-ID when you gave none); the non-ASCII header values become encoded words
//   Mime::decode_words(s)   Mime::encode_word(s)   Mime::qp_decode(s)   Mime::qp_encode(s)   Mime::base64_decode(s)   Mime::address_list("Ann <a@b>, \"C, D\" <c@d>")   Mime::date(ms)
// Charsets: us-ascii, utf-8, iso-8859-1 and windows-1252 become UTF-8; another charset is left as it is (m.problems says so). Limits: a line of 64 KB is not cut but a message of more than 1000 parts or 16 levels of multipart is read only so far.
// Not here: RFC 2231 continued parameters (filename*0*=), message/rfc822 parts are kept as bytes (not parsed), S/MIME and PGP. Safe by default: nothing is run or opened; a boundary that is not found, a base64 with bad letters, an unfinished encoded word never stop the read.
#import <stdlib>
#import <utf8>

struct MimeText {
    static i64 hexv(char c) {
        if c >= '0' && c <= '9' { return c - '0'; }
        if c >= 'a' && c <= 'f' { return c - 'a' + 10; }
        if c >= 'A' && c <= 'F' { return c - 'A' + 10; }
        return 0 - 1;
    }
    // base64 that skips what is not a base64 letter and stops at "="
    static String base64_decode(String b) {
        String r = "";
        i64 acc = 0;
        i64 bits = 0;
        for i = 0 < b.len; i++ {
            char c = b[i];
            if c == '=' { break; }
            i64 v = 0 - 1;
            if c >= 'A' && c <= 'Z' { v = c - 'A'; }
            else if c >= 'a' && c <= 'z' { v = c - 'a' + 26; }
            else if c >= '0' && c <= '9' { v = c - '0' + 52; }
            else if c == '+' || c == '-' { v = 62; }
            else if c == '/' || c == '_' { v = 63; }
            if v < 0 { continue; }
            acc = ((acc << 6) | v) & 16777215;
            bits += 6;
            if bits >= 8 { bits -= 8; r.push((char)((acc >> bits) & 255)); }
        }
        return r;
    }
    static String base64_encode(String s, bool lines) {
        String t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
        String r = "";
        i64 col = 0;
        i64 i = 0;
        while i < s.len {
            i64 b0 = s[i] & 255;
            i64 b1 = 0;
            i64 b2 = 0;
            i64 have = 1;
            if i + 1 < s.len { b1 = s[i + 1] & 255; have = 2; }
            if i + 2 < s.len { b2 = s[i + 2] & 255; have = 3; }
            i64 v = (b0 << 16) | (b1 << 8) | b2;
            r.push(t[(v >> 18) & 63]);
            r.push(t[(v >> 12) & 63]);
            if have >= 2 { r.push(t[(v >> 6) & 63]); } else { r.push('='); }
            if have >= 3 { r.push(t[v & 63]); } else { r.push('='); }
            i += 3;
            col += 4;
            if lines && col >= 76 && i < s.len { r.append("\r\n"); col = 0; }
        }
        return r;
    }
    static String qp_decode(String s) {
        String o = "";
        i64 i = 0;
        while i < s.len {
            char c = s[i];
            if c == '=' {
                if i + 2 < s.len + 0 && MimeText::hexv(s[i + 1]) >= 0 && MimeText::hexv(s[i + 2]) >= 0 {
                    o.push((char)(MimeText::hexv(s[i + 1]) * 16 + MimeText::hexv(s[i + 2])));
                    i += 3;
                    continue;
                }
                if i + 1 < s.len && s[i + 1] == '\n' { i += 2; continue; }                                    // a soft line break
                if i + 2 < s.len && s[i + 1] == '\r' && s[i + 2] == '\n' { i += 3; continue; }
                if i + 1 == s.len { i += 1; continue; }
            }
            o.push(c);
            i += 1;
        }
        return o;
    }
    // quoted-printable with lines of at most 76 characters, CRLF line ends in the output
    static String qp_encode(String s) {
        String hex = "0123456789ABCDEF";
        String o = "";
        i64 col = 0;
        for i = 0 < s.len; i++ {
            i64 v = s[i] & 255;
            if v == 13 && i + 1 < s.len && s[i + 1] == '\n' { continue; }
            if v == 10 { o.append("\r\n"); col = 0; continue; }
            String piece = "";
            bool plain = (v >= 33 && v <= 126 && v != 61) || ((v == 32 || v == 9) && i + 1 < s.len && s[i + 1] != '\n' && s[i + 1] != 13);
            if plain { piece.push((char)v); } else { piece.push('='); piece.push(hex[v >> 4]); piece.push(hex[v & 15]); }
            if col + piece.len > 75 { o.append("=\r\n"); col = 0; }
            o.append(piece);
            col += piece.len;
        }
        return o;
    }
    static String win1252_high(i64 b) {
        // the characters of windows-1252 from 0x80 to 0x9f as code points (0 for the five that are not defined)
        i64[] t = arr(32);
        t.push(0x20AC); t.push(0); t.push(0x201A); t.push(0x0192); t.push(0x201E); t.push(0x2026); t.push(0x2020); t.push(0x2021); t.push(0x02C6); t.push(0x2030); t.push(0x0160); t.push(0x2039); t.push(0x0152); t.push(0); t.push(0x017D); t.push(0);
        t.push(0); t.push(0x2018); t.push(0x2019); t.push(0x201C); t.push(0x201D); t.push(0x2022); t.push(0x2013); t.push(0x2014); t.push(0x02DC); t.push(0x2122); t.push(0x0161); t.push(0x203A); t.push(0x0153); t.push(0); t.push(0x017E); t.push(0x0178);
        i64 cp = t[b - 128];
        t.free();
        if cp == 0 { cp = b; }
        return Utf8::encode(cp);
    }
    // bytes in a charset to UTF-8 (us-ascii, utf-8, iso-8859-1, windows-1252; any other is returned as it is)
    static String to_utf8(String s, String charset) {
        String cs = charset.lower();
        if cs == "iso-8859-1" || cs == "latin1" || cs == "windows-1252" || cs == "cp1252" {
            String o = "";
            for i = 0 < s.len; i++ {
                i64 v = s[i] & 255;
                if v < 128 { o.push((char)v); }
                else if v >= 160 || cs == "iso-8859-1" || cs == "latin1" { o.append(Utf8::encode(v)); }
                else { o.append(MimeText::win1252_high(v)); }
            }
            return o;
        }
        return s + "";
    }
    // RFC 2047: =?charset?B?...?= and =?charset?Q?...?= words in a header value; a space between two words is dropped; a word that is cut or not valid stays as it is
    static String decode_words(String s) {
        String o = "";
        i64 i = 0;
        bool last_word = false;
        String pending_space = "";
        while i < s.len {
            if s[i] == '=' && i + 1 < s.len && s[i + 1] == '?' {
                i64 q1 = i + 2;
                while q1 < s.len && s[q1] != '?' { q1 += 1; }
                i64 q2 = q1 + 1;
                while q2 < s.len && s[q2] != '?' { q2 += 1; }
                i64 te = q2 + 1;
                while te < s.len && s[te] != '?' { te += 1; }
                bool ok = q1 < s.len && q2 < s.len && te + 1 < s.len && s[te + 1] == '=' && q2 == q1 + 2;
                if ok {
                    String cset = s.slice(i + 2, q1);
                    i64 star = cset.find("*");
                    if star > 0 { cset = cset.slice(0, star); }
                    char enc = s[q1 + 1];
                    String text = s.slice(q2 + 1, te);
                    String raw = "";
                    if enc == 'B' || enc == 'b' { raw = MimeText::base64_decode(text); }
                    else if enc == 'Q' || enc == 'q' { String t2 = ""; for k = 0 < text.len; k++ { if text[k] == '_' { t2.push(' '); } else { t2.push(text[k]); } } raw = MimeText::qp_decode(t2); }
                    else { ok = false; }
                    if ok {
                        if !last_word { o.append(pending_space); }
                        pending_space = "";
                        o.append(MimeText::to_utf8(raw, cset));
                        i = te + 2;
                        last_word = true;
                        continue;
                    }
                }
            }
            if s[i] == ' ' || s[i] == '\t' || s[i] == '\r' || s[i] == '\n' {
                String sp = "";
                while i < s.len && (s[i] == ' ' || s[i] == '\t' || s[i] == '\r' || s[i] == '\n') { sp.push(s[i]); i += 1; }
                if last_word { pending_space = sp; } else { o.append(sp); }
                continue;
            }
            if last_word { o.append(pending_space); pending_space = ""; }
            last_word = false;
            o.push(s[i]);
            i += 1;
        }
        if last_word { }
        else { o.append(pending_space); }
        return o;
    }
    // a header value with letters outside ASCII as encoded words of at most 75 characters: =?utf-8?B?...?= (a value that is ASCII is returned as it is)
    static String encode_word(String s) {
        bool ascii = true;
        for i = 0 < s.len; i++ { if (s[i] & 255) >= 128 || s[i] < 32 { ascii = false; } }
        if ascii { return s + ""; }
        String o = "";
        i64 n = Utf8::count(s);
        String chunk = "";
        for k = 0 < n; k++ {
            String ch = Utf8::text_at(s, k);
            if chunk.len + ch.len > 30 {
                if o.len > 0 { o.append("\r\n "); }
                o.append("=?utf-8?B?" + MimeText::base64_encode(chunk, false) + "?=");
                chunk = "";
            }
            chunk.append(ch);
        }
        if chunk.len > 0 {
            if o.len > 0 { o.append("\r\n "); }
            o.append("=?utf-8?B?" + MimeText::base64_encode(chunk, false) + "?=");
        }
        return o;
    }
    // "Name <a@b>, plain@c" -> the pairs in two lists (the name decoded, "" when none)
    static void address_list(String s, String[] names, String[] addrs) {
        i64 i = 0;
        String cur = "";
        bool quote = false;
        bool angle = false;
        i64 depth = 0;
        String[] items = arr(4);
        while i < s.len {
            char c = s[i];
            if c == '"' && !angle { quote = !quote; }
            if c == '\\' && quote && i + 1 < s.len { cur.push(c); cur.push(s[i + 1]); i += 2; continue; }
            if c == '(' && !quote { depth += 1; }
            if c == ')' && !quote && depth > 0 { depth -= 1; }
            if c == '<' && !quote { angle = true; }
            if c == '>' && !quote { angle = false; }
            if c == ',' && !quote && !angle && depth == 0 { items.push(cur + ""); cur = ""; i += 1; continue; }
            cur.push(c);
            i += 1;
        }
        if cur.trim().len > 0 { items.push(cur + ""); }
        for k = 0 < items.len; k++ {
            String it = items[k].trim();
            if it.len == 0 { continue; }
            i64 lt = 0 - 1;
            i64 gt = 0 - 1;
            bool inq = false;
            i64 p = 0;
            while p < it.len {
                if it[p] == '\\' && inq && p + 1 < it.len { p += 2; continue; }
                if it[p] == '"' { inq = !inq; }
                if !inq && it[p] == '<' && lt < 0 { lt = p; }
                if !inq && it[p] == '>' { gt = p; }
                p += 1;
            }
            String name = "";
            String addr = "";
            if lt >= 0 && gt > lt {
                addr = it.slice(lt + 1, gt).trim() + "";
                name = it.slice(0, lt).trim() + "";
            } else {
                addr = it + "";
            }
            if name.len >= 2 && name[0] == '"' && name[name.len - 1] == '"' {
                String inner = name.slice(1, name.len - 1);
                String un = "";
                i64 q = 0;
                while q < inner.len { if inner[q] == '\\' && q + 1 < inner.len { q += 1; } un.push(inner[q]); q += 1; }
                name = un;
            }
            names.push(MimeText::decode_words(name));
            addrs.push(addr + "");
        }
    }
    static String two(i64 n) { if n < 10 { return "0" + stg(n); } return stg(n); }
    // the date of RFC 5322 in UTC: "Tue, 14 Nov 2023 22:13:20 +0000"
    static String date(i64 ms) {
        i64 secs = ms / 1000;
        i64 days = secs / 86400;
        i64 rem = secs % 86400;
        if rem < 0 { rem += 86400; days -= 1; }
        i64 z = days + 719468;
        i64 era = z / 146097;
        if z < 0 { era = (z - 146096) / 146097; }
        i64 doe = z - era * 146097;
        i64 yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;
        i64 y = yoe + era * 400;
        i64 doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
        i64 mp = (5 * doy + 2) / 153;
        i64 d = doy - (153 * mp + 2) / 5 + 1;
        i64 m = mp + 3;
        if m > 12 { m -= 12; }
        if m <= 2 { y += 1; }
        i64 wd = ((days % 7) + 7 + 4) % 7;
        String[] wn = arr(7);
        wn.push("Sun"); wn.push("Mon"); wn.push("Tue"); wn.push("Wed"); wn.push("Thu"); wn.push("Fri"); wn.push("Sat");
        String[] mn = arr(12);
        mn.push("Jan"); mn.push("Feb"); mn.push("Mar"); mn.push("Apr"); mn.push("May"); mn.push("Jun"); mn.push("Jul"); mn.push("Aug"); mn.push("Sep"); mn.push("Oct"); mn.push("Nov"); mn.push("Dec");
        String out = wn[wd] + ", " + stg(d) + " " + mn[m - 1] + " " + stg(y) + " " + MimeText::two(rem / 3600) + ":" + MimeText::two((rem / 60) % 60) + ":" + MimeText::two(rem % 60) + " +0000";
        wn.free();
        mn.free();
        return out;
    }

}

struct MimeMsg {
    String[] h_name;           // the headers of the whole message, in order: the name as written
    String[] h_val;            // the value unfolded, not decoded
    i64[] p_parent;            // the parts: -1 for part 0
    String[] p_type;
    String[] p_charset;
    String[] p_file;
    String[] p_disp;           // "attachment", "inline" or ""
    String[] p_cid;
    String[] p_body;           // decoded bytes
    String problems;
    bool made;

    void free(self) {
        if !self.made { return; }
        self.made = false;
        for i = 0 < self.h_name.len; i++ { self.h_name[i].free(); self.h_val[i].free(); }
        for i = 0 < self.p_type.len; i++ { self.p_type[i].free(); self.p_charset[i].free(); self.p_file[i].free(); self.p_disp[i].free(); self.p_cid[i].free(); self.p_body[i].free(); }
        self.h_name.free(); self.h_val.free(); self.p_parent.free(); self.p_type.free(); self.p_charset.free(); self.p_file.free(); self.p_disp.free(); self.p_cid.free(); self.p_body.free(); self.problems.free();
    }
    i64 parts(self) { return self.p_type.len; }
    String ctype(self, i64 i) { if i < 0 || i >= self.p_type.len { return ""; } return self.p_type[i] + ""; }
    String charset(self, i64 i) { if i < 0 || i >= self.p_type.len { return ""; } return self.p_charset[i] + ""; }
    String filename(self, i64 i) { if i < 0 || i >= self.p_type.len { return ""; } return self.p_file[i] + ""; }
    i64 parent(self, i64 i) { if i < 0 || i >= self.p_type.len { return 0 - 1; } return self.p_parent[i]; }
    String disposition(self, i64 i) { if i < 0 || i >= self.p_type.len { return ""; } return self.p_disp[i] + ""; }
    String cid(self, i64 i) { if i < 0 || i >= self.p_type.len { return ""; } return self.p_cid[i] + ""; }
    bool is_attachment(self, i64 i) {
        if i < 0 || i >= self.p_type.len { return false; }
        if self.p_type[i].starts_with("multipart/") { return false; }
        if self.p_disp[i] == "attachment" { return true; }
        if self.p_file[i].len > 0 && !self.p_type[i].starts_with("text/") { return true; }
        return false;
    }
    String bytes(self, i64 i) { if i < 0 || i >= self.p_type.len { return ""; } return self.p_body[i] + ""; }
    // the body of a text part as UTF-8 (a charset that is not known is left as it is)
    String text(self, i64 i) {
        if i < 0 || i >= self.p_type.len { return ""; }
        return MimeText::to_utf8(self.p_body[i] + "", self.p_charset[i] + "");
    }
    String header(self, String name) {
        String want = name.lower();
        for i = 0 < self.h_name.len; i++ {
            String n = self.h_name[i].lower();
            if n == want {
                String v = self.h_val[i] + "";
                if !Utf8::valid(v) { v = MimeText::to_utf8(v, "windows-1252"); }      // 8-bit letters in a header with no charset: windows-1252 is what such mail means
                return MimeText::decode_words(v);
            }
        }
        return "";
    }
    String raw_header(self, String name) {
        String want = name.lower();
        for i = 0 < self.h_name.len; i++ { String n = self.h_name[i].lower(); if n == want { return self.h_val[i] + ""; } }
        return "";
    }
    String first_text(self, String type) {
        for i = 0 < self.p_type.len; i++ { if self.p_type[i] == type && !self.is_attachment(i) { return self.text(i); } }
        return "";
    }
}

struct Mime {
    static i64 hexv(char c) { return MimeText::hexv(c); }
    static String base64_decode(String b) { return MimeText::base64_decode(b); }
    static String base64_encode(String s, bool lines) { return MimeText::base64_encode(s, lines); }
    static String qp_decode(String s) { return MimeText::qp_decode(s); }
    static String qp_encode(String s) { return MimeText::qp_encode(s); }
    static String win1252_high(i64 b) { return MimeText::win1252_high(b); }
    static String to_utf8(String s, String charset) { return MimeText::to_utf8(s, charset); }
    static String decode_words(String s) { return MimeText::decode_words(s); }
    static String encode_word(String s) { return MimeText::encode_word(s); }
    static void address_list(String s, String[] names, String[] addrs) {  MimeText::address_list(s, names, addrs); }
    static String two(i64 n) { return MimeText::two(n); }
    static String date(i64 ms) { return MimeText::date(ms); }

    static MimeMsg blank() {
        MimeMsg m;
        m.h_name = arr(8); m.h_val = arr(8); m.p_parent = arr(4);
        m.p_type = arr(4); m.p_charset = arr(4); m.p_file = arr(4); m.p_disp = arr(4); m.p_cid = arr(4); m.p_body = arr(4);
        m.problems = "";
        m.made = true;
        return m;
    }
    // where the header ends: the index of the empty line, and in bodyat the first byte of the body; a text with no empty line is all header
    static i64 split_at(String raw, i64^ bodyat) {
        i64 i = 0;
        while i < raw.len {
            if raw[i] == '\n' {
                if i + 1 < raw.len && raw[i + 1] == '\n' { bodyat[0] = i + 2; return i; }
                if i + 2 < raw.len && raw[i + 1] == '\r' && raw[i + 2] == '\n' { bodyat[0] = i + 3; return i; }
            }
            i += 1;
        }
        bodyat[0] = raw.len;
        return raw.len;
    }
    static void parse_headers(String h, String[] names, String[] vals) {
        String[] lines = h.split("\n");
        String name = "";
        String val = "";
        bool open = false;
        for li = 0 < lines.len; li++ {
            String l = lines[li] + "";
            if l.len > 0 && l[l.len - 1] == '\r' { l = l.slice(0, l.len - 1); }
            if l.len > 0 && (l[0] == ' ' || l[0] == '\t') && open { val = val + l; continue; }
            if open { names.push(name + ""); vals.push(val.trim() + ""); open = false; }
            i64 c = l.find(":");
            if c > 0 { name = l.slice(0, c).trim() + ""; val = l.slice(c + 1, l.len); open = true; }
        }
        if open { names.push(name + ""); vals.push(val.trim() + ""); }
    }
    // the value of a parameter of a header such as Content-Type ("charset", "boundary", "name", "filename"); quotes and RFC 2231 name*=charset''%xx are understood; "" when missing
    static String param(String value, String name) {
        String want = name.lower();
        i64 i = 0;
        bool quote = false;
        i64 start = 0;
        String[] segs = arr(4);
        while i <= value.len {
            if i == value.len || (value[i] == ';' && !quote) { segs.push(value.slice(start, i) + ""); start = i + 1; }
            else if value[i] == '"' { quote = !quote; }
            i += 1;
        }
        String result = "";
        for k = 1 < segs.len; k++ {
            String seg = segs[k].trim();
            i64 eq = seg.find("=");
            if eq <= 0 { continue; }
            String key = seg.slice(0, eq).trim().lower();
            String v = seg.slice(eq + 1, seg.len).trim();
            bool star = false;
            if key.len > 0 && key[key.len - 1] == '*' { star = true; key = key.slice(0, key.len - 1); }
            if key != want { continue; }
            if v.len >= 2 && v[0] == '"' && v[v.len - 1] == '"' {
                String inner = v.slice(1, v.len - 1);
                String un = "";
                i64 q = 0;
                while q < inner.len { if inner[q] == '\\' && q + 1 < inner.len { q += 1; } un.push(inner[q]); q += 1; }
                v = un;
            }
            if star {
                i64 a = v.find("'");
                if a >= 0 {
                    i64 b = a + 1;
                    while b < v.len && v[b] != '\'' { b += 1; }
                    String cs = v.slice(0, a);
                    String pct = v.slice(b + 1, v.len);
                    String raw = "";
                    i64 p = 0;
                    while p < pct.len {
                        if pct[p] == '%' && p + 2 < pct.len + 0 && Mime::hexv(pct[p + 1]) >= 0 && Mime::hexv(pct[p + 2]) >= 0 { raw.push((char)(Mime::hexv(pct[p + 1]) * 16 + Mime::hexv(pct[p + 2]))); p += 3; }
                        else { raw.push(pct[p]); p += 1; }
                    }
                    result = Mime::to_utf8(raw, cs);
                    segs.free();
                    return result;
                }
            }
            result = Mime::decode_words(v);
        }
        segs.free();
        return result;
    }
    static String decode_body(String body, String cte) {
        String e = cte.lower();
        if e == "base64" { return Mime::base64_decode(body); }
        if e == "quoted-printable" { return Mime::qp_decode(body); }
        return body + "";
    }
    // the pieces between the delimiters of a multipart body
    static String[] split_multipart(String body, String boundary) {
        String[] out = arr(4);
        String d1 = "--" + boundary;
        String d2 = d1 + "--";
        i64 pos = 0;
        i64 part_start = 0 - 1;
        i64 prev_end = 0;
        while pos <= body.len {
            i64 nl = pos;
            while nl < body.len && body[nl] != '\n' { nl += 1; }
            String line = body.slice(pos, nl);
            if line.len > 0 && line[line.len - 1] == '\r' { line = line.slice(0, line.len - 1); }
            bool is_end = line == d2;
            bool is_start = line == d1;
            if is_start || is_end {
                if part_start >= 0 {
                    i64 e = pos;
                    if e > part_start && body[e - 1] == '\n' { e -= 1; }
                    if e > part_start && body[e - 1] == '\r' { e -= 1; }
                    if e < part_start { e = part_start; }
                    out.push(body.slice(part_start, e) + "");
                }
                if is_end { return out; }
                part_start = nl + 1;
            }
            if nl >= body.len { break; }
            pos = nl + 1;
        }
        if part_start >= 0 && part_start <= body.len { out.push(body.slice(part_start, body.len) + ""); }
        return out;
    }
    static void add_part(MimeMsg^ m, String raw, i64 parent, i64 depth, bool top) {
        if m^.p_type.len >= 1000 { m^.problems = m^.problems + "more than 1000 parts: the rest is not read; "; return; }
        i64 bodyat = 0;
        i64 he = Mime::split_at(raw, @bodyat);
        String head = raw.slice(0, he);
        String body = raw.slice(bodyat, raw.len);
        String[] names = arr(8);
        String[] vals = arr(8);
        Mime::parse_headers(head, names, vals);
        if top { for i = 0 < names.len; i++ { m^.h_name.push(names[i] + ""); m^.h_val.push(vals[i] + ""); } }
        String ctype = "text/plain";
        String cvalue = "";
        String cte = "";
        String disp = "";
        String dvalue = "";
        String cid = "";
        for i = 0 < names.len; i++ {
            String n = names[i].lower();
            if n == "content-type" && cvalue.len == 0 { cvalue = vals[i] + ""; }
            if n == "content-transfer-encoding" { cte = vals[i].trim().lower(); }
            if n == "content-disposition" { dvalue = vals[i] + ""; }
            if n == "content-id" { cid = vals[i].trim() + ""; }
        }
        if cvalue.len > 0 {
            i64 semi = cvalue.find(";");
            String t = cvalue;
            if semi >= 0 { t = cvalue.slice(0, semi); }
            t = t.trim().lower();
            if t.find("/") > 0 { ctype = t; }
        }
        if dvalue.len > 0 { i64 semi = dvalue.find(";"); String d = dvalue; if semi >= 0 { d = dvalue.slice(0, semi); } disp = d.trim().lower(); }
        String charset = Mime::param(cvalue, "charset").lower();
        if charset.len == 0 && ctype.starts_with("text/") { charset = "us-ascii"; }
        String file = Mime::param(dvalue, "filename");
        if file.len == 0 { file = Mime::param(cvalue, "name"); }
        i64 me = m^.p_type.len;
        m^.p_parent.push(parent);
        m^.p_type.push(ctype + ""); m^.p_charset.push(charset + ""); m^.p_file.push(file + ""); m^.p_disp.push(disp + ""); m^.p_cid.push(cid + "");
        if ctype.starts_with("multipart/") {
            String bnd = Mime::param(cvalue, "boundary");
            m^.p_body.push("");
            if bnd.len == 0 { m^.problems = m^.problems + "multipart without a boundary; "; }
            else if depth >= 16 { m^.problems = m^.problems + "multipart nested deeper than 16: not read; "; }
            else {
                String[] kids = Mime::split_multipart(body, bnd);
                for k = 0 < kids.len; k++ { Mime::add_part(m, kids[k] + "", me, depth + 1, false); }
                kids.free();
            }
        } else {
            m^.p_body.push(Mime::decode_body(body, cte));
            if charset.len > 0 && charset != "us-ascii" && charset != "utf-8" && charset != "iso-8859-1" && charset != "latin1" && charset != "windows-1252" && charset != "cp1252" {
                m^.problems = m^.problems + "charset " + charset + " is not converted; ";
            }
        }
        for i = 0 < names.len; i++ { names[i].free(); vals[i].free(); }
        names.free();
        vals.free();
    }
    // reads a message: never fails; what could not be read is told in m.problems
    static MimeMsg parse(String raw) {
        MimeMsg m = Mime::blank();
        Mime::add_part(@m, raw, 0 - 1, 0, true);
        return m;
    }
}

// builds a message: headers, a text body and attachments; render() gives the bytes
struct MimeBuild {
    String[] hk;
    String[] hv;
    String body;
    String[] a_name;
    String[] a_type;
    String[] a_data;
    bool made;

    static MimeBuild make() {
        MimeBuild b;
        b.hk = arr(8); b.hv = arr(8); b.body = ""; b.a_name = arr(2); b.a_type = arr(2); b.a_data = arr(2); b.made = true;
        return b;
    }
    void free(self) {
        if !self.made { return; }
        self.made = false;
        for i = 0 < self.hk.len; i++ { self.hk[i].free(); self.hv[i].free(); }
        for i = 0 < self.a_name.len; i++ { self.a_name[i].free(); self.a_type[i].free(); self.a_data[i].free(); }
        self.hk.free(); self.hv.free(); self.body.free(); self.a_name.free(); self.a_type.free(); self.a_data.free();
    }
    void header(self, String name, String value) { self.hk.push(name + ""); self.hv.push(value + ""); }
    void text(self, String body) { self.body = body + ""; }
    void attach(self, String filename, String type, String data) { self.a_name.push(filename + ""); self.a_type.push(type + ""); self.a_data.push(data + ""); }
    bool has(self, String name) { String w = name.lower(); for i = 0 < self.hk.len; i++ { String k = self.hk[i].lower(); if k == w { return true; } } return false; }
    static String hex(i64 v) {
        String h = "0123456789abcdef";
        String o = "";
        i64 x = v;
        if x < 0 { x = 0 - x; }
        if x == 0 { return "0"; }
        while x > 0 { String c = ""; c.push(h[x & 15]); o = c + o; x = x >> 4; }
        return o;
    }
    // the message as bytes (CRLF): the headers you gave (letters outside ASCII become encoded words), MIME-Version, a Date and a Message-ID from `now_ms` when you gave none, the text (UTF-8 as base64 when it is not ASCII), the attachments as base64
    String render(self, i64 now_ms) {
        String o = "";
        for i = 0 < self.hk.len; i++ { o.append(self.hk[i] + ": " + Mime::encode_word(self.hv[i] + "") + "\r\n"); }
        if !self.has("date") { o.append("Date: " + Mime::date(now_ms) + "\r\n"); }
        if !self.has("message-id") { o.append("Message-ID: <" + MimeBuild::hex(now_ms) + "." + MimeBuild::hex(self.body.len * 31 + self.a_name.len) + "@jex.invalid>\r\n"); }
        o.append("MIME-Version: 1.0\r\n");
        bool ascii = true;
        for i = 0 < self.body.len; i++ { if (self.body[i] & 255) >= 128 { ascii = false; } }
        String bodytext = self.body + "";
        String[] ls = bodytext.split("\n");
        String norm = "";
        for i = 0 < ls.len; i++ { String l = ls[i] + ""; if l.len > 0 && l[l.len - 1] == '\r' { l = l.slice(0, l.len - 1); } if i > 0 { norm.append("\r\n"); } norm.append(l); }
        ls.free();
        String text_headers = "Content-Type: text/plain; charset=utf-8\r\n";
        String text_body = norm;
        if ascii { text_headers = text_headers + "Content-Transfer-Encoding: 7bit\r\n"; }
        else { text_headers = text_headers + "Content-Transfer-Encoding: base64\r\n"; text_body = Mime::base64_encode(norm, true); }
        if self.a_name.len == 0 { o.append(text_headers + "\r\n" + text_body + "\r\n"); return o; }
        String bnd = "=_jex_" + MimeBuild::hex(now_ms) + "_" + MimeBuild::hex(self.body.len);
        o.append("Content-Type: multipart/mixed; boundary=\"" + bnd + "\"\r\n\r\n");
        o.append("This is a MIME message.\r\n--" + bnd + "\r\n" + text_headers + "\r\n" + text_body + "\r\n");
        for i = 0 < self.a_name.len; i++ {
            String nm = self.a_name[i] + "";
            String quoted = "";
            bool ascii_name = true;
            for k = 0 < nm.len; k++ { if (nm[k] & 255) >= 128 || nm[k] == '"' || nm[k] == '\\' { ascii_name = false; } }
            if ascii_name { quoted = "filename=\"" + nm + "\""; }
            else {
                String pct = "";
                String hx = "0123456789ABCDEF";
                for k = 0 < nm.len; k++ { i64 v = nm[k] & 255; if (v >= 48 && v <= 57) || (v >= 65 && v <= 90) || (v >= 97 && v <= 122) || v == 46 || v == 45 || v == 95 { pct.push((char)v); } else { pct.push('%'); pct.push(hx[v >> 4]); pct.push(hx[v & 15]); } }
                quoted = "filename*=utf-8''" + pct;
            }
            o.append("--" + bnd + "\r\nContent-Type: " + self.a_type[i] + "\r\nContent-Transfer-Encoding: base64\r\nContent-Disposition: attachment; " + quoted + "\r\n\r\n" + Mime::base64_encode(self.a_data[i] + "", true) + "\r\n");
        }
        o.append("--" + bnd + "--\r\n");
        return o;
    }
}
