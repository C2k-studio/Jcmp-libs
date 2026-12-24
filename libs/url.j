// url 0.2.0 -- take an address apart (https://host:8080/path?x=1#top), and the %20 escapes.   #import <url>   (license: MPL-2.0)
//   using Url;   // the short form: then write the calls without Url::   (the full form Url::name(...) always works)
//   Url u = Url::parse("https://example.com:8080/a/b?x=1&y=two#top");
//   u.scheme  u.host  u.port (-1 when not written)  u.path  u.query  u.fragment      // the parts as text ("" when missing)
//   String v = u.param("y");                    // "two": a value of the query ("" when missing)
//   String e = Url::encode("a b&c");  String d = Url::decode("a%20b");      // percent escapes
//   String full = Url::join("http://a/b/c/d;p?q", "../g");     // http://a/b/g  (a link read on a page: RFC 3986 5.2, all the examples of 5.4 pass)   Url::remove_dots("/a/b/../c")  // /a/c
//   if !u.ok { }                                // a bad port: ok is false and port is -1 (the other parts are still filled in)
//   A port is digits only, 0 to 65535 ("host:" with nothing after it is allowed: port -1). Addresses with [ipv6] hosts are not supported.
//   A Url frees its memory at the end of its block; so it is moved, not copied (pass a Url^ to a function that only reads it).
#import <stdlib>

struct Url {
    String scheme;
    String host;
    i64 port;
    String path;
    String query;
    String fragment;
    bool ok;

    void free(self) { self.scheme.free(); self.host.free(); self.path.free(); self.query.free(); self.fragment.free(); }

    // the port number, or -1 when the text is not digits only or is above 65535
    static i64 port_number(String s) {
        i64 n = 0;
        for i = 0 < s.len; i++ {
            if s[i] < '0' || s[i] > '9' { return 0 - 1; }
            n = n * 10 + (s[i] - '0');
            if n > 65535 { return 0 - 1; }
        }
        return n;
    }

    static Url parse(String s) {
        Url u;
        u.scheme = "";
        u.host = "";
        u.port = 0 - 1;
        u.path = "";
        u.query = "";
        u.fragment = "";
        u.ok = true;
        String rest = s + "";
        i64 h = rest.find("#");
        if h >= 0 { u.fragment = rest.slice(h + 1, rest.len) + ""; rest = rest.slice(0, h) + ""; }
        i64 q = rest.find("?");
        if q >= 0 { u.query = rest.slice(q + 1, rest.len) + ""; rest = rest.slice(0, q) + ""; }
        i64 sc = rest.find("://");
        if sc >= 0 {
            u.scheme = rest.slice(0, sc) + "";
            rest = rest.slice(sc + 3, rest.len) + "";
            i64 sl = rest.find("/");
            String auth = rest + "";
            if sl >= 0 { auth = rest.slice(0, sl) + ""; u.path = rest.slice(sl, rest.len) + ""; }
            i64 at = auth.find("@");
            if at >= 0 { auth = auth.slice(at + 1, auth.len) + ""; }
            i64 co = auth.find(":");
            if co >= 0 {
                String ps = auth.slice(co + 1, auth.len) + "";
                if ps.len > 0 {
                    u.port = Url::port_number(ps);
                    if u.port < 0 { u.ok = false; }
                }
                auth = auth.slice(0, co) + "";
            }
            u.host = auth;
        } else { u.path = rest; }
        return u;
    }

    String param(self, String name) {
        String[] parts = self.query.split("&");
        for i = 0 < parts.len; i++ {
            String p = parts[i] + "";
            i64 eq = p.find("=");
            String k = p + "";
            String v = "";
            if eq >= 0 { k = p.slice(0, eq) + ""; v = p.slice(eq + 1, p.len) + ""; }
            if Url::decode(k) == name { return Url::decode(v); }
        }
        return "";
    }

    static String encode(String s) {
        String hex = "0123456789ABCDEF";
        String out = "";
        for i = 0 < s.len; i++ {
            char c = s[i];
            bool plain = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '-' || c == '_' || c == '.' || c == '~';
            if plain { out.push(c); }
            else { out.push('%'); out.push(hex[((i64)c >> 4) & 15]); out.push(hex[(i64)c & 15]); }
        }
        return out;
    }

    static i64 hexval(char c) {
        if c >= '0' && c <= '9' { return c - '0'; }
        if c >= 'a' && c <= 'f' { return c - 'a' + 10; }
        if c >= 'A' && c <= 'F' { return c - 'A' + 10; }
        return 0 - 1;
    }

    static String decode(String s) {
        String out = "";
        i64 i = 0;
        while i < s.len {
            char c = s[i];
            if c == '+' { out.push(' '); i += 1; }
            else if c == '%' && i + 2 < s.len + 0 && Url::hexval(s[i + 1]) >= 0 && Url::hexval(s[i + 2]) >= 0 {
                out.push((char)(Url::hexval(s[i + 1]) * 16 + Url::hexval(s[i + 2])));
                i += 3;
            } else { out.push(c); i += 1; }
        }
        return out;
    }

    // ---- 0.2.0: joining addresses, RFC 3986 section 5 ----
    // the dots of a path taken out: /a/b/../c/./d becomes /a/c/d (a .. above the root is dropped)
    static String remove_dots(String path) {
        String[] parts = path.split("/");
        String[] keep = arr(parts.len + 1);
        bool dir_end = false;
        for i = 0 < parts.len; i++ {
            String p = parts[i];
            dir_end = false;
            if p == "." { dir_end = true; continue; }
            if p == ".." { if keep.len > 0 { keep.pop(); } dir_end = true; continue; }
            if i == 0 && p.len == 0 { continue; }
            keep.push(p);
        }
        String out = "";
        if path.len > 0 && path[0] == '/' { out = "/"; }
        for i = 0 < keep.len; i++ { if i > 0 { out.push('/'); } out.append(keep[i]); }
        if dir_end && keep.len > 0 { out.push('/'); }
        if dir_end && keep.len == 0 && out.len == 0 { out = ""; }
        return out;
    }
    // [scheme, has_authority "1"/"0", authority, path, has_query, query, has_fragment, fragment] of an address or a reference
    static String[] split_parts(String s) {
        String[] r = arr(8);
        String rest = s;
        String scheme = "";
        i64 colon = rest.find(":");
        if colon > 0 {
            bool ok = (rest[0] >= 'A' && rest[0] <= 'Z') || (rest[0] >= 'a' && rest[0] <= 'z');
            for k = 1 < colon; k++ {
                char c = rest[k];
                if !((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '+' || c == '-' || c == '.') { ok = false; }
            }
            if ok { scheme = rest.slice(0, colon); rest = rest.slice(colon + 1, rest.len); }
        }
        String frag = "";
        String hasf = "0";
        i64 h = rest.find("#");
        if h >= 0 { frag = rest.slice(h + 1, rest.len); hasf = "1"; rest = rest.slice(0, h); }
        String query = "";
        String hasq = "0";
        i64 q = rest.find("?");
        if q >= 0 { query = rest.slice(q + 1, rest.len); hasq = "1"; rest = rest.slice(0, q); }
        String auth = "";
        String hasa = "0";
        if rest.starts_with("//") {
            hasa = "1";
            String after = rest.slice(2, rest.len);
            i64 sl = after.find("/");
            if sl >= 0 { auth = after.slice(0, sl); rest = after.slice(sl, after.len); } else { auth = after; rest = ""; }
        }
        r.push(scheme); r.push(hasa); r.push(auth); r.push(rest); r.push(hasq); r.push(query); r.push(hasf); r.push(frag);
        return r;
    }
    static String build_parts(String scheme, String hasa, String auth, String path, String hasq, String query, String hasf, String frag) {
        String o = "";
        if scheme.len > 0 { o = scheme + ":"; }
        if hasa == "1" { o = o + "//" + auth; }
        o = o + path;
        if hasq == "1" { o = o + "?" + query; }
        if hasf == "1" { o = o + "#" + frag; }
        return o;
    }
    // the address that a reference (maybe relative) means when it is read from the page `base` (RFC 3986 5.2, strict): join("http://a/b/c/d;p?q", "../g") is "http://a/b/g"
    static String join(String base, String ref) {
        String[] b = Url::split_parts(base);
        String[] r = Url::split_parts(ref);
        if r[0].len > 0 { return Url::build_parts(r[0], r[1], r[2], Url::remove_dots(r[3]), r[4], r[5], r[6], r[7]); }
        String auth = b[2]; String hasa = b[1]; String path = ""; String hasq = ""; String query = "";
        if r[1] == "1" {
            auth = r[2]; hasa = "1"; path = Url::remove_dots(r[3]); hasq = r[4]; query = r[5];
        } else {
            if r[3].len == 0 {
                path = b[3]; hasq = b[4]; query = b[5];
                if r[4] == "1" { hasq = "1"; query = r[5]; }
            } else {
                if r[3][0] == '/' { path = Url::remove_dots(r[3]); }
                else {
                    String merged = "";
                    if b[1] == "1" && b[3].len == 0 { merged = "/" + r[3]; }
                    else {
                        i64 last = 0 - 1;
                        for k = 0 < b[3].len; k++ { if b[3][k] == '/' { last = k; } }
                        if last >= 0 { merged = b[3].slice(0, last + 1) + r[3]; } else { merged = r[3]; }
                    }
                    path = Url::remove_dots(merged);
                }
                hasq = r[4]; query = r[5];
            }
        }
        return Url::build_parts(b[0], hasa, auth, path, hasq, query, r[6], r[7]);
    }
}
