// multipart 0.1.0 -- multipart/form-data (RFC 7578): read the fields and files of a posted form, and build a body to upload files.   #import <multipart>   (license: MPL-2.0)
//   using Multipart;   // the short form: then write the calls without Multipart::   (the full form Multipart::name(...) always works)
//   MultipartForm f = Multipart::parse(content_type, body);       // content_type: the value of the Content-Type header ("multipart/form-data; boundary=...")
//   if !f.ok { jerr << f.error << "\n"; return; }
//   for i = 0 < f.count(); i++ { f.name(i)  f.filename(i) ("" for a plain field; f.is_file(i))  f.ctype(i) ("text/plain" when the part gave none)  f.data(i) (the bytes) }       // in the order sent
//   f.get("title")   f.find("photo")                              // the text of the first field of that name, or ""; the number of the first part of that name, or -1
//   MultipartBuild b = Multipart::builder();   b.field("title", "hello");   b.file("photo", "a.png", "image/png", bytes);   String body = b.body();   String ct = b.content_type();    // send both
// A part header may be folded; names and file names may be in quotes (with \" and \\) or as filename*=UTF-8''%E0%B8%81 (RFC 5987). The data are exact bytes: the line break before a boundary is not part of them. Limits: 1000 parts, a header of 8 KB for a part;
// the size of the whole body is the caller's to limit (read at most that much from the socket). Not here: nested multipart/mixed inside a field (it comes as one part with its own type), streaming to a file.
#import <stdlib>

struct MultipartForm {
    bool ok;
    String error;
    String[] names;
    String[] files;
    String[] types;
    String[] datas;
    bool made;
    void free(self) {
        if !self.made { return; }
        self.made = false;
        self.error.free();
        for i = 0 < self.names.len; i++ { self.names[i].free(); self.files[i].free(); self.types[i].free(); self.datas[i].free(); }
        self.names.free(); self.files.free(); self.types.free(); self.datas.free();
    }
    i64 count(self) { return self.names.len; }
    String name(self, i64 i) { return self.names[i] + ""; }
    String filename(self, i64 i) { return self.files[i] + ""; }
    String ctype(self, i64 i) { return self.types[i] + ""; }
    String data(self, i64 i) { return self.datas[i] + ""; }
    bool is_file(self, i64 i) { return self.files[i].len > 0; }
    i64 find(self, String name) { for i = 0 < self.names.len; i++ { if self.names[i] == name { return i; } } return 0 - 1; }
    String get(self, String name) { i64 i = self.find(name); if i < 0 { return ""; } return self.datas[i] + ""; }
}

struct MultipartText {
    static i64 hexv(char c) {
        if c >= '0' && c <= '9' { return c - '0'; }
        if c >= 'a' && c <= 'f' { return c - 'a' + 10; }
        if c >= 'A' && c <= 'F' { return c - 'A' + 10; }
        return 0 - 1;
    }
    // the value of a parameter (name=value or name="quoted") in a header value, "" when absent; the name is matched in any case
    static String param(String header, String name) {
        String low = header.lower();
        String want = name.lower();
        i64 from = 0;
        while from < low.len {
            i64 k = low.slice(from, low.len).find(want);
            if k < 0 { return ""; }
            i64 at = from + k;
            i64 e = at + want.len;
            bool start_ok = at == 0 || low[at - 1] == ';' || low[at - 1] == ' ' || low[at - 1] == '\t';
            i64 q = e;
            while q < low.len && (low[q] == ' ' || low[q] == '\t') { q += 1; }
            if start_ok && q < header.len && header[q] == '=' {
                q += 1;
                while q < header.len && (header[q] == ' ' || header[q] == '\t') { q += 1; }
                String v = "";
                if q < header.len && header[q] == '"' {
                    q += 1;
                    while q < header.len && header[q] != '"' { if header[q] == '\\' && q + 1 < header.len { q += 1; } v.push(header[q]); q += 1; }
                } else {
                    while q < header.len && header[q] != ';' && header[q] != ' ' && header[q] != '\t' { v.push(header[q]); q += 1; }
                }
                return v;
            }
            from = at + 1;
        }
        return "";
    }
    // %XX of RFC 5987: the part after the second quote of UTF-8''...
    static String pct_decode(String s) {
        String o = "";
        i64 i = 0;
        while i < s.len {
            if s[i] == '%' && i + 2 < s.len + 0 && MultipartText::hexv(s[i + 1]) >= 0 && MultipartText::hexv(s[i + 2]) >= 0 { o.push((char)(MultipartText::hexv(s[i + 1]) * 16 + MultipartText::hexv(s[i + 2]))); i += 3; }
            else { o.push(s[i]); i += 1; }
        }
        return o;
    }
    static String filename_of(String disposition) {
        String star = MultipartText::param(disposition, "filename*");
        if star.len > 0 {
            i64 q1 = star.find("'");
            if q1 >= 0 {
                String rest = star.slice(q1 + 1, star.len);
                i64 q2 = rest.find("'");
                if q2 >= 0 { return MultipartText::pct_decode(rest.slice(q2 + 1, rest.len)); }
            }
        }
        return MultipartText::param(disposition, "filename");
    }
    static String rand_boundary() {
        char rnd[24];
        Sys::random((void^)@rnd, 24);
        String abc = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";
        String o = "----jexform";
        for i = 0 < 24; i++ { o.push(abc[(rnd[i] & 255) % 62]); }
        return o;
    }
    // the offset of `needle` in `hay` from `from`, or -1
    static i64 find_at(String hay, String needle, i64 from) {
        i64 n = needle.len;
        i64 last = hay.len - n;
        i64 i = from;
        char c0 = needle[0];
        while i <= last {
            if hay[i] == c0 {
                i64 k = 1;
                while k < n && hay[i + k] == needle[k] { k += 1; }
                if k == n { return i; }
            }
            i += 1;
        }
        return 0 - 1;
    }
}

struct MultipartBuild {
    String boundary;
    String out;
    bool made;
    void free(self) { if !self.made { return; } self.made = false; self.boundary.free(); self.out.free(); }
    String q(self, String s) {
        String o = "\"";
        for i = 0 < s.len; i++ { char c = s[i]; if c == '"' { o.append("%22"); } else if c == '\r' { o.append("%0D"); } else if c == '\n' { o.append("%0A"); } else { o.push(c); } }
        o.push('"');
        return o;
    }
    void field(self, String name, String value) {
        self.out.append("--"); self.out.append(self.boundary); self.out.append("\r\nContent-Disposition: form-data; name="); self.out.append(self.q(name)); self.out.append("\r\n\r\n");
        self.out.append(value); self.out.append("\r\n");
    }
    void file(self, String name, String filename, String ctype, String data) {
        self.out.append("--"); self.out.append(self.boundary); self.out.append("\r\nContent-Disposition: form-data; name="); self.out.append(self.q(name)); self.out.append("; filename="); self.out.append(self.q(filename));
        self.out.append("\r\nContent-Type: "); self.out.append(ctype); self.out.append("\r\n\r\n");
        self.out.append(data); self.out.append("\r\n");
    }
    String content_type(self) { return "multipart/form-data; boundary=" + self.boundary; }
    // the body with its closing line
    String body(self) { return self.out + "--" + self.boundary + "--\r\n"; }
}

struct Multipart {
    static MultipartBuild builder() { MultipartBuild b; b.boundary = MultipartText::rand_boundary(); b.out = ""; b.made = true; return b; }
    static String boundary(String content_type) { return MultipartText::param(content_type, "boundary"); }
    static MultipartForm blank() { MultipartForm f; f.ok = true; f.error = ""; f.names = arr(8); f.files = arr(8); f.types = arr(8); f.datas = arr(8); f.made = true; return f; }
    static MultipartForm bad(MultipartForm f, String why) { f.ok = false; f.error = why + ""; return f; }
    static MultipartForm parse(String content_type, String body) {
        MultipartForm f = Multipart::blank();
        String ct = content_type.lower();
        if ct.find("multipart/") < 0 { return Multipart::bad(f, "the content type is not multipart"); }
        String b = Multipart::boundary(content_type);
        if b.len == 0 || b.len > 200 { return Multipart::bad(f, "no boundary in the content type"); }
        String dash = "--" + b;
        String sep = "\r\n--" + b;
        // the first delimiter is at the start or after a line break (a preamble before it is ignored)
        i64 p = 0 - 1;
        if body.starts_with(dash) { p = 0; } else { i64 k = MultipartText::find_at(body, sep, 0); if k >= 0 { p = k + 2; } }
        if p < 0 { return Multipart::bad(f, "the first boundary was not found"); }
        p += dash.len;
        while true {
            if p + 2 <= body.len && body[p] == '-' && body[p + 1] == '-' { return f; }
            while p < body.len && (body[p] == ' ' || body[p] == '\t') { p += 1; }
            if p + 2 > body.len || body[p] != '\r' || body[p + 1] != '\n' { return Multipart::bad(f, "a boundary line is not followed by a line break"); }
            p += 2;
            if f.names.len >= 1000 { return Multipart::bad(f, "more than 1000 parts"); }
            // the part header: up to the empty line (a part without a header starts with the line break)
            i64 hend = 0 - 1;
            i64 hlen = 0;
            if p + 2 <= body.len && body[p] == '\r' && body[p + 1] == '\n' { hend = p; hlen = 0; }
            else { i64 e = MultipartText::find_at(body, "\r\n\r\n", p); if e >= 0 { hend = e + 2; hlen = e - p; } }
            if hend < 0 { return Multipart::bad(f, "the data ends inside a part header"); }
            if hlen > 8192 { return Multipart::bad(f, "a part header over 8 KB"); }
            String head = body.slice(p, p + hlen);
            i64 dstart = hend + 2;
            i64 dend = MultipartText::find_at(body, sep, dstart - 2);
            if dend < dstart { if dend >= 0 && dend == dstart - 2 { dend = dstart - 2; } else { return Multipart::bad(f, "the closing boundary is missing"); } }
            // the header lines, unfolded
            String disp = "";
            String ctype = "";
            String[] lines = head.replace("\r\n ", " ").replace("\r\n\t", " ").split("\r\n");
            for i = 0 < lines.len; i++ {
                i64 c = lines[i].find(":");
                if c < 0 { continue; }
                String hn = lines[i].slice(0, c).trim().lower();
                String hv = lines[i].slice(c + 1, lines[i].len).trim();
                if hn == "content-disposition" { disp = hv; }
                if hn == "content-type" { ctype = hv; }
            }
            if ctype.len == 0 { ctype = "text/plain"; }
            i64 data_from = dstart;
            i64 data_to = dend;
            if dend == dstart - 2 { data_to = dstart; data_from = dstart; }
            f.names.push(MultipartText::param(disp, "name")); f.files.push(MultipartText::filename_of(disp)); f.types.push(ctype + "");
            if data_to < data_from { f.datas.push(""); } else { f.datas.push(body.slice(data_from, data_to)); }
            p = dend + sep.len;
            if dend == dstart - 2 { p = dend + sep.len; }
        }
        return f;
    }
}
