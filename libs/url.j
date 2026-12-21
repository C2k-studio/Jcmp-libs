// url 0.1.2 -- take an address apart (https://host:8080/path?x=1#top), and the %20 escapes.   #import <url>   (license: MPL-2.0)
//   using Url;   // the short form: then write the calls without Url::   (the full form Url::name(...) always works)
//   Url u = Url::parse("https://example.com:8080/a/b?x=1&y=two#top");
//   u.scheme  u.host  u.port (-1 when not written)  u.path  u.query  u.fragment      // the parts as text ("" when missing)
//   String v = u.param("y");                    // "two": a value of the query ("" when missing)
//   String e = Url::encode("a b&c");  String d = Url::decode("a%20b");      // percent escapes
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
        for i in 0..s.len {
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
        for i in 0..parts.len {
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
        for i in 0..s.len {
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
}
