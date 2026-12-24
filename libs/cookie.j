// cookie 0.1.0 -- HTTP cookies (RFC 6265): read a Cookie header and a Set-Cookie header, write them, and a jar that keeps the cookies of many sites and picks the ones to send.   #import <cookie>   (license: MPL-2.0)
//   using Cookie;   // the short form: then write the calls without Cookie::   (the full form Cookie::name(...) always works)
//   CookieList l = Cookie::parse_request("a=1; b=two");   l.get("b")   l.count()   l.name(i)   l.value(i)       // what a server reads from the Cookie header
//   SetCookie c = Cookie::parse_set("id=abc; Path=/; Domain=example.org; Max-Age=3600; Secure; HttpOnly; SameSite=Lax");        // c.ok  c.name  c.value  c.domain  c.path  c.max_age (-1: none)  c.expires_ms (-1: none)  c.secure  c.http_only  c.same_site ("" "Lax" "Strict" "None")
//   String header = Cookie::set_header("id", "abc", "/", "example.org", 3600, true, true, "Lax");      // a Set-Cookie value; refused (""): a name or value with a space, ';' or a control character
//   CookieJar j = Cookie::jar();   j.store("example.org", "/app/x", true, "id=abc; Path=/; Max-Age=3600", now_ms);       // from a response: the host and the path of the request, is it https, the header, the time
//   String send = j.header_for("www.example.org", "/app/y", true, now_ms);                                                // "id=abc; other=1" for a request, or ""
//   Cookie::date_ms("Wed, 21 Oct 2015 07:28:00 GMT")   Cookie::domain_match(host, domain)   Cookie::path_match(request_path, cookie_path)   Cookie::default_path(request_path)
// The rules (RFC 6265 section 5): a cookie with no Domain belongs to that host only; with a Domain it goes to that domain and its subdomains (a leading dot is ignored); a Domain that does not cover the request host, or is a bare
// top-level word (no dot), is refused; Path matches a path or a "/" boundary under it; Max-Age wins over Expires; a time in the past (or Max-Age <= 0) removes the cookie; Secure cookies go only over https, and a Secure cookie is not stored
// from a plain http response; the longer Path is sent first, then the older one. Not here: the public suffix list (so `Domain=co.uk` is not refused), SameSite checks between sites, cookie prefixes (__Host-), size limits of the browsers.
#import <stdlib>

struct CookieList {
    String[] names;
    String[] values;
    bool made;
    void free(self) { if !self.made { return; } self.made = false; for i = 0 < self.names.len; i++ { self.names[i].free(); self.values[i].free(); } self.names.free(); self.values.free(); }
    i64 count(self) { return self.names.len; }
    String name(self, i64 i) { return self.names[i] + ""; }
    String value(self, i64 i) { return self.values[i] + ""; }
    String get(self, String name) { for i = 0 < self.names.len; i++ { if self.names[i] == name { return self.values[i] + ""; } } return ""; }
    bool has(self, String name) { for i = 0 < self.names.len; i++ { if self.names[i] == name { return true; } } return false; }
}

struct SetCookie {
    bool ok;
    String name;
    String value;
    String domain;
    String path;
    i64 max_age;
    i64 expires_ms;
    bool secure;
    bool http_only;
    String same_site;
    bool made;
    void free(self) { if !self.made { return; } self.made = false; self.name.free(); self.value.free(); self.domain.free(); self.path.free(); self.same_site.free(); }
}

struct CookieText {
    static bool token_ok(String s) {
        for i = 0 < s.len; i++ { i64 c = s[i] & 255; if c <= 32 || c == 127 || c == 59 || c == 44 || c == 34 || c == 92 || c == 61 { return false; } }
        return true;
    }
    static bool value_ok(String s) {
        for i = 0 < s.len; i++ { i64 c = s[i] & 255; if c < 32 || c == 127 || c == 59 || c == 32 || c == 44 || c == 92 { return false; } }
        return true;
    }
    static i64 month(String m) {
        String names = "janfebmaraprmayjunjulaugsepoctnovdec";
        String l = m.lower();
        if l.len < 3 { return 0 - 1; }
        String t = l.slice(0, 3);
        for i = 0 < 12; i++ { if names.slice(i * 3, i * 3 + 3) == t { return i + 1; } }
        return 0 - 1;
    }
    // days from 1970-01-01 of a civil date (Howard Hinnant's algorithm)
    static i64 days(i64 y, i64 m, i64 d) {
        if m <= 2 { y -= 1; }
        i64 era = y / 400;
        if y < 0 { era = (y - 399) / 400; }
        i64 yoe = y - era * 400;
        i64 mp = (m + 9) % 12;
        i64 doy = (153 * mp + 2) / 5 + d - 1;
        i64 doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
        return era * 146097 + doe - 719468;
    }
}

struct CookieRules {
    // "Wed, 21 Oct 2015 07:28:00 GMT" (and the lenient forms of RFC 6265 5.1.1: any delimiters, 2-digit years) as ms since 1970, or -1
    static i64 date_ms(String s) {
        i64 day = 0 - 1; i64 mon = 0 - 1; i64 year = 0 - 1; i64 hh = 0 - 1; i64 mm = 0; i64 ss = 0;
        String tok = "";
        String all = s + " ";
        for i = 0 < all.len; i++ {
            char c = all[i];
            bool delim = c == ' ' || c == '\t' || c == ',' || c == ';' || c == '-' || c == '/';
            if !delim { tok.push(c); continue; }
            if tok.len == 0 { continue; }
            if hh < 0 && tok.find(":") > 0 {
                String[] t = tok.split(":");
                if t.len == 3 { hh = t[0].to_int(); mm = t[1].to_int(); ss = t[2].to_int(); }
                t.free();
            } else if mon < 0 && CookieText::month(tok) > 0 && tok.len >= 3 && tok[0] > '9' { mon = CookieText::month(tok); }
            else if day < 0 && tok.len <= 2 && tok[0] >= '0' && tok[0] <= '9' { day = tok.to_int(); }
            else if year < 0 && tok.len >= 2 && tok[0] >= '0' && tok[0] <= '9' { year = tok.to_int(); if tok.len == 2 { if year <= 69 { year += 2000; } else { year += 1900; } } }
            tok = "";
        }
        if day < 1 || day > 31 || mon < 1 || year < 1601 || hh < 0 || hh > 23 || mm > 59 || ss > 59 { return 0 - 1; }
        return (CookieText::days(year, mon, day) * 86400 + hh * 3600 + mm * 60 + ss) * 1000;
    }
    static bool domain_match(String host, String domain) {
        String h = host.lower();
        String d = domain.lower();
        if d.starts_with(".") { d = d.slice(1, d.len); }
        if h == d { return true; }
        String dd = "." + d;
        return h.len > d.len && h.ends_with(dd);
    }
    static bool path_match(String request_path, String cookie_path) {
        String rp = request_path + "";
        if rp.len == 0 { rp = "/"; }
        if rp == cookie_path { return true; }
        if rp.starts_with(cookie_path) {
            if cookie_path.ends_with("/") { return true; }
            if rp[cookie_path.len] == '/' { return true; }
        }
        return false;
    }
    static String default_path(String request_path) {
        if request_path.len == 0 || request_path[0] != '/' { return "/"; }
        i64 last = 0;
        for i = 0 < request_path.len; i++ { if request_path[i] == '/' { last = i; } }
        if last == 0 { return "/"; }
        return request_path.slice(0, last);
    }
    static SetCookie blank() { SetCookie c; c.ok = false; c.name = ""; c.value = ""; c.domain = ""; c.path = ""; c.max_age = 0 - 1; c.expires_ms = 0 - 1; c.secure = false; c.http_only = false; c.same_site = ""; c.made = true; return c; }
    static SetCookie parse_set(String header) {
        SetCookie c = CookieRules::blank();
        String[] parts = header.split(";");
        if parts.len == 0 { parts.free(); return c; }
        String first = parts[0].trim();
        i64 eq = first.find("=");
        if eq <= 0 { parts.free(); return c; }
        c.name = first.slice(0, eq).trim() + "";
        String v = first.slice(eq + 1, first.len).trim();
        if v.len >= 2 && v[0] == '"' && v[v.len - 1] == '"' { v = v.slice(1, v.len - 1); }
        c.value = v + "";
        for i = 1 < parts.len; i++ {
            String p = parts[i].trim();
            i64 e = p.find("=");
            String an = p.lower();
            String av = "";
            if e >= 0 { an = p.slice(0, e).trim().lower(); av = p.slice(e + 1, p.len).trim(); }
            if an == "domain" { c.domain = av.lower() + ""; }
            else if an == "path" { c.path = av + ""; }
            else if an == "secure" { c.secure = true; }
            else if an == "httponly" { c.http_only = true; }
            else if an == "max-age" {
                bool digits = av.len > 0;
                i64 st = 0;
                if av.len > 0 && av[0] == '-' { st = 1; if av.len == 1 { digits = false; } }
                for k = st < av.len; k++ { if av[k] < '0' || av[k] > '9' { digits = false; } }
                if digits { c.max_age = av.to_int(); }
            }
            else if an == "expires" { i64 t = CookieRules::date_ms(av); if t >= 0 { c.expires_ms = t; } }
            else if an == "samesite" { String l = av.lower(); if l == "lax" { c.same_site = "Lax"; } else if l == "strict" { c.same_site = "Strict"; } else if l == "none" { c.same_site = "None"; } }
        }
        parts.free();
        c.ok = true;
        return c;
    }
    // a Set-Cookie value; "" when the name or the value is not allowed. max_age < 0: no Max-Age; domain / path / same_site "": left out
}

struct CookieJar {
    String[] names;
    String[] values;
    String[] domains;
    String[] paths;
    i64[] host_only;           // 1: matched by equality with the host that set it
    i64[] expires;             // ms, -1 for a session cookie
    i64[] secure;
    i64[] created;
    bool made;
    void free(self) {
        if !self.made { return; }
        self.made = false;
        for i = 0 < self.names.len; i++ { self.names[i].free(); self.values[i].free(); self.domains[i].free(); self.paths[i].free(); }
        self.names.free(); self.values.free(); self.domains.free(); self.paths.free(); self.host_only.free(); self.expires.free(); self.secure.free(); self.created.free();
    }
    i64 count(self) { return self.names.len; }
    void remove_at(self, i64 i) {
        self.names[i].free(); self.values[i].free(); self.domains[i].free(); self.paths[i].free();
        i64 last = self.names.len - 1;
        for k = i < last; k++ { self.names[k] = self.names[k + 1]; self.values[k] = self.values[k + 1]; self.domains[k] = self.domains[k + 1]; self.paths[k] = self.paths[k + 1]; self.host_only[k] = self.host_only[k + 1]; self.expires[k] = self.expires[k + 1]; self.secure[k] = self.secure[k + 1]; self.created[k] = self.created[k + 1]; }
        self.names.pop(); self.values.pop(); self.domains.pop(); self.paths.pop(); self.host_only.pop(); self.expires.pop(); self.secure.pop(); self.created.pop();
    }
    // the Set-Cookie header of a response to a request for host + path (https: the request was); false when the cookie was refused
    bool store(self, String host, String path, bool https, String header, i64 now_ms) {
        SetCookie c = CookieRules::parse_set(header);
        if !c.ok { c.free(); return false; }
        String h = host.lower();
        String domain = c.domain.lower();
        if domain.starts_with(".") { domain = domain.slice(1, domain.len); }
        i64 ho = 0;
        if domain.len == 0 { ho = 1; }
        if ho == 0 {
            if domain.find(".") < 0 || !CookieRules::domain_match(h, domain) { c.free(); return false; }
        } else { domain = h + ""; }
        if c.secure && !https { c.free(); return false; }
        String cpath = c.path + "";
        if cpath.len == 0 || cpath[0] != '/' { cpath = CookieRules::default_path(path); }
        i64 exp = 0 - 1;
        if c.max_age != 0 - 1 { exp = now_ms + c.max_age * 1000; if c.max_age <= 0 { exp = 0; } }
        else if c.expires_ms != 0 - 1 { exp = c.expires_ms; }
        i64 created = now_ms;
        for i = 0 < self.names.len; i++ {
            if self.names[i] == c.name && self.domains[i] == domain && self.paths[i] == cpath && self.host_only[i] == ho { created = self.created[i]; self.remove_at(i); break; }
        }
        if exp != 0 - 1 && exp <= now_ms { c.free(); return true; }
        self.names.push(c.name + ""); self.values.push(c.value + ""); self.domains.push(domain + ""); self.paths.push(cpath + "");
        self.host_only.push(ho); self.expires.push(exp);
        if c.secure { self.secure.push(1); } else { self.secure.push(0); }
        self.created.push(created);
        c.free();
        return true;
    }
    // the value of the Cookie header for a request: the cookies that match, longer paths first, then the older
    String header_for(self, String host, String path, bool https, i64 now_ms) {
        String h = host.lower();
        i64[] pick = arr(8);
        for i = 0 < self.names.len; i++ {
            if self.expires[i] != 0 - 1 && self.expires[i] <= now_ms { continue; }
            if self.secure[i] == 1 && !https { continue; }
            bool dom = false;
            if self.host_only[i] == 1 { dom = h == self.domains[i]; } else { dom = CookieRules::domain_match(h, self.domains[i]); }
            if !dom || !CookieRules::path_match(path, self.paths[i]) { continue; }
            pick.push(i);
        }
        for a = 1 < pick.len; a++ {
            i64 j = a;
            while j > 0 {
                i64 x = pick[j];
                i64 y = pick[j - 1];
                bool before = self.paths[x].len > self.paths[y].len || (self.paths[x].len == self.paths[y].len && self.created[x] < self.created[y]);
                if !before { break; }
                i64 t = pick[j]; pick[j] = pick[j - 1]; pick[j - 1] = t;
                j -= 1;
            }
        }
        String o = "";
        for k = 0 < pick.len; k++ { if k > 0 { o.append("; "); } o.append(self.names[pick[k]]); o.append("="); o.append(self.values[pick[k]]); }
        pick.free();
        return o;
    }
}

struct Cookie {
    static CookieJar jar() { CookieJar j; j.names = arr(8); j.values = arr(8); j.domains = arr(8); j.paths = arr(8); j.host_only = arr(8); j.expires = arr(8); j.secure = arr(8); j.created = arr(8); j.made = true; return j; }
    static CookieList parse_request(String header) {
        CookieList l;
        l.names = arr(8); l.values = arr(8); l.made = true;
        String[] parts = header.split(";");
        for i = 0 < parts.len; i++ {
            String p = parts[i].trim();
            i64 eq = p.find("=");
            if eq <= 0 { continue; }
            String v = p.slice(eq + 1, p.len).trim();
            if v.len >= 2 && v[0] == '"' && v[v.len - 1] == '"' { v = v.slice(1, v.len - 1); }
            l.names.push(p.slice(0, eq).trim()); l.values.push(v + "");
        }
        parts.free();
        return l;
    }
    static String set_header(String name, String value, String path, String domain, i64 max_age, bool secure, bool http_only, String same_site) {
        if name.len == 0 || !CookieText::token_ok(name) || !CookieText::value_ok(value) { return ""; }
        String o = name + "=" + value;
        if path.len > 0 { o.append("; Path="); o.append(path); }
        if domain.len > 0 { o.append("; Domain="); o.append(domain); }
        if max_age >= 0 { o.append("; Max-Age="); o.append(stg(max_age)); }
        if secure { o.append("; Secure"); }
        if http_only { o.append("; HttpOnly"); }
        if same_site.len > 0 { o.append("; SameSite="); o.append(same_site); }
        return o;
    }

    static i64 date_ms(String s) { return CookieRules::date_ms(s); }
    static bool domain_match(String host, String domain) { return CookieRules::domain_match(host, domain); }
    static bool path_match(String request_path, String cookie_path) { return CookieRules::path_match(request_path, cookie_path); }
    static String default_path(String request_path) { return CookieRules::default_path(request_path); }
    static SetCookie parse_set(String header) { return CookieRules::parse_set(header); }
}
