// semver 0.1.1 -- version numbers like 1.2.3 and 1.2.3-beta.1 (semantic versioning 2.0.0).   #import <semver>   (license: MPL-2.0)
//   using Semver;   // the short form: then write the calls without Semver::   (the full form Semver::name(...) always works)
//   needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
//   Semver v = Semver::parse("v1.2.3-beta.1");     // a leading v is allowed
//   if !v.ok { }                                    // a bad text: ok is false
//   Semver::compare(a, b)                           // -1, 0 or 1
//   Semver::text(v)                                 // 1.2.3-beta.1
//   Build metadata (+...) is checked and then dropped: it has no part in the order. Each number may have at most 18 digits.
#import <stdlib>

// all digits, and not empty
bool semver_digits(String s) {
    if s.len == 0 { return false; }
    for i in 0..s.len { if s[i] < '0' || s[i] > '9' { return false; } }
    return true;
}
// the dot-separated identifiers of a pre-release or of build metadata
bool semver_idents(String s, bool no_leading_zero) {
    String[] p = s.split(".");
    if s.len == 0 { return false; }
    for i in 0..p.len {
        String w = p[i] + "";
        if w.len == 0 { return false; }
        for j in 0..w.len {
            char c = w[j];
            bool good = (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '-';
            if !good { return false; }
        }
        if no_leading_zero && w.len > 1 && w[0] == '0' && semver_digits(w) { return false; }
    }
    return true;
}
// a version number: digits, no leading zero; -1 if bad
i64 semver_number(String s) {
    if !semver_digits(s) || s.len > 18 { return 0 - 1; }
    if s.len > 1 && s[0] == '0' { return 0 - 1; }
    i64 n = 0;
    for i in 0..s.len { n = n * 10 + (s[i] - '0'); }
    return n;
}
i64 semver_order(i64 a, i64 b) {
    if a < b { return 0 - 1; }
    if a > b { return 1; }
    return 0;
}
// byte by byte
i64 semver_ascii(String a, String b) {
    i64 i = 0;
    while i < a.len && i < b.len {
        if a[i] != b[i] { return semver_order(a[i], b[i]); }
        i += 1;
    }
    return semver_order(a.len, b.len);
}

struct Semver {
    i64 major;
    i64 minor;
    i64 patch;
    String pre;
    bool ok;

    static Semver parse(String text) {
        Semver v;
        v.major = 0;
        v.minor = 0;
        v.patch = 0;
        v.pre = "";
        v.ok = false;
        i64 from = 0;
        if text.len > 0 && text[0] == 'v' { from = 1; }
        i64 plus = text.len;
        for i in from..text.len { if text[i] == '+' && plus == text.len { plus = i; } }
        if plus < text.len {
            String build = text.slice(plus + 1, text.len) + "";
            if !semver_idents(build, false) { return v; }
        }
        i64 dash = plus;
        for i in from..plus { if text[i] == '-' && dash == plus { dash = i; } }
        String core = text.slice(from, dash) + "";
        String[] n = core.split(".");
        if n.len != 3 { return v; }
        String a = n[0] + "";
        String b = n[1] + "";
        String c = n[2] + "";
        i64 major = semver_number(a);
        i64 minor = semver_number(b);
        i64 patch = semver_number(c);
        if major < 0 || minor < 0 || patch < 0 { return v; }
        if dash < plus {
            String pre = text.slice(dash + 1, plus) + "";
            if !semver_idents(pre, true) { return v; }
            v.pre = pre + "";
        }
        v.major = major;
        v.minor = minor;
        v.patch = patch;
        v.ok = true;
        return v;
    }
    static i64 compare(Semver a, Semver b) {
        i64 r = semver_order(a.major, b.major);
        if r != 0 { return r; }
        r = semver_order(a.minor, b.minor);
        if r != 0 { return r; }
        r = semver_order(a.patch, b.patch);
        if r != 0 { return r; }
        if a.pre.len == 0 && b.pre.len == 0 { return 0; }
        if a.pre.len == 0 { return 1; }
        if b.pre.len == 0 { return 0 - 1; }
        String[] x = a.pre.split(".");
        String[] y = b.pre.split(".");
        i64 i = 0;
        while i < x.len && i < y.len {
            String p = x[i] + "";
            String q = y[i] + "";
            bool pn = semver_digits(p);
            bool qn = semver_digits(q);
            if pn && qn {
                // no leading zeros, so the longer number is the bigger one
                r = semver_order(p.len, q.len);
                if r == 0 { r = semver_ascii(p, q); }
            } else if pn { r = 0 - 1; }
            else if qn { r = 1; }
            else { r = semver_ascii(p, q); }
            if r != 0 { return r; }
            i += 1;
        }
        return semver_order(x.len, y.len);
    }
    static String text(Semver v) {
        String out = stg(v.major) + "." + stg(v.minor) + "." + stg(v.patch);
        if v.pre.len > 0 { out += "-" + v.pre; }
        return out;
    }
}
