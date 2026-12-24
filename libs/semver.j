// semver 0.2.0 -- version numbers like 1.2.3 and 1.2.3-beta.1 (semantic versioning 2.0.0).   #import <semver>   (license: MPL-2.0)
//   using Semver;   // the short form: then write the calls without Semver::   (the full form Semver::name(...) always works)
//   needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
//   Semver v = Semver::parse("v1.2.3-beta.1");     // a leading v is allowed
//   if !v.ok { }                                    // a bad text: ok is false
//   Semver::compare(a, b)                           // -1, 0 or 1
//   Semver::text(v)                                 // 1.2.3-beta.1
//   Semver::satisfies(v, "^1.2.3 || >=3.0.0 <4")    // ranges as npm writes them: 1.2.3 >1.2.3 >=  <  <=  ^1.2.3 ~1.2.3 1.2.x 1.x * ; a space is "and", || is "or"; a pre-release fits only a set that names one of the same 1.2.3
//   Semver::bump_major(v)  bump_minor(v)  bump_patch(v)   // the next version (as npm version does)
//   Build metadata (+...) is checked and then dropped: it has no part in the order. Each number may have at most 18 digits.
#import <stdlib>

// all digits, and not empty
bool semver_digits(String s) {
    if s.len == 0 { return false; }
    for i = 0 < s.len; i++ { if s[i] < '0' || s[i] > '9' { return false; } }
    return true;
}
// the dot-separated identifiers of a pre-release or of build metadata
bool semver_idents(String s, bool no_leading_zero) {
    String[] p = s.split(".");
    if s.len == 0 { return false; }
    for i = 0 < p.len; i++ {
        String w = p[i] + "";
        if w.len == 0 { return false; }
        for j = 0 < w.len; j++ {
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
    for i = 0 < s.len; i++ { n = n * 10 + (s[i] - '0'); }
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
        for i = from < text.len; i++ { if text[i] == '+' && plus == text.len { plus = i; } }
        if plus < text.len {
            String build = text.slice(plus + 1, text.len) + "";
            if !semver_idents(build, false) { return v; }
        }
        i64 dash = plus;
        for i = from < plus; i++ { if text[i] == '-' && dash == plus { dash = i; } }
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

    // ---- 0.2.0: the next version, and ranges ----
    // the next version the way `npm version` counts: 1.2.3 -> 2.0.0 (major), 1.3.0 (minor), 1.2.4 (patch); a pre-release goes to its release first: 2.0.0-rc.1 -> 2.0.0 (major), 1.2.3-rc.1 -> 1.2.3 (patch)
    static Semver bump_major(Semver v) {
        Semver r = v;
        r.pre = "";
        if !(v.pre.len > 0 && v.minor == 0 && v.patch == 0) { r.major = v.major + 1; }
        r.minor = 0;
        r.patch = 0;
        if v.pre.len > 0 && v.minor == 0 && v.patch == 0 { r.major = v.major; }
        return r;
    }
    static Semver bump_minor(Semver v) {
        Semver r = v;
        r.pre = "";
        r.patch = 0;
        if !(v.pre.len > 0 && v.patch == 0) { r.minor = v.minor + 1; }
        return r;
    }
    static Semver bump_patch(Semver v) {
        Semver r = v;
        r.pre = "";
        if v.pre.len == 0 { r.patch = v.patch + 1; }
        return r;
    }
    static Semver make(i64 major, i64 minor, i64 patch, String pre) {
        Semver r;
        r.major = major;
        r.minor = minor;
        r.patch = patch;
        r.pre = pre + "";
        r.ok = true;
        return r;
    }
    // does one comparator ("1.2.3", ">=1.2.3", "^1.2.3", "~1.2.3", "1.2.x", "1.x", "*") hold? `lo_hi` gets the pieces; false in ok[0] when the text is not understood
    static bool comparator(Semver v, String c, bool^ ok, bool^ pre_ok) {
        String op = "";
        i64 at = 0;
        while at < c.len && (c[at] == '<' || c[at] == '>' || c[at] == '=' || c[at] == '^' || c[at] == '~') { op.push(c[at]); at += 1; }
        String t = c.slice(at, c.len);
        if t == "*" || t == "x" || t == "X" || t == "" { if op == "" || op == "=" || op == ">=" { return true; } ok[0] = false; return false; }
        String[] dots = t.split(".");
        bool partial = false;
        if dots.len < 3 && dots.len >= 1 { partial = true; }
        for k = 0 < dots.len; k++ { if dots[k] == "x" || dots[k] == "X" || dots[k] == "*" { partial = true; } }
        if partial {
            String a = dots[0];
            if !semver_digits(a) { ok[0] = false; return false; }
            i64 maj = a.to_int();
            if op == ">" || op == ">=" || op == "<" || op == "<=" {
                bool has_min = dots.len >= 2 && semver_digits(dots[1]);
                i64 mn = 0;
                if has_min { mn = dots[1].to_int(); }
                Semver floor = Semver::make(maj, mn, 0, "");
                Semver after = Semver::make(maj + 1, 0, 0, "");
                if has_min { after = Semver::make(maj, mn + 1, 0, ""); }
                if op == ">=" { return Semver::compare(v, floor) >= 0; }
                if op == "<" { return Semver::compare(v, floor) < 0; }
                if op == ">" { return Semver::compare(v, after) >= 0; }
                return Semver::compare(v, after) < 0;
            }
            if !(op == "" || op == "=") { ok[0] = false; return false; }
            if dots.len == 1 || dots[1] == "x" || dots[1] == "X" || dots[1] == "*" { return v.major == maj; }
            if !semver_digits(dots[1]) { ok[0] = false; return false; }
            i64 min = dots[1].to_int();
            return v.major == maj && v.minor == min;
        }
        Semver w = Semver::parse(t);
        if !w.ok { ok[0] = false; return false; }
        if w.pre.len > 0 && w.major == v.major && w.minor == v.minor && w.patch == v.patch { pre_ok[0] = true; }
        i64 cmp = Semver::compare(v, w);
        if op == "" || op == "=" { return cmp == 0; }
        if op == ">" { return cmp > 0; }
        if op == ">=" { return cmp >= 0; }
        if op == "<" { return cmp < 0; }
        if op == "<=" { return cmp <= 0; }
        if cmp < 0 { return false; }
        Semver up = Semver::make(w.major + 1, 0, 0, "0");
        if op == "^" {
            if w.major == 0 { up = Semver::make(0, w.minor + 1, 0, "0"); if w.minor == 0 { up = Semver::make(0, 0, w.patch + 1, "0"); } }
        } else {
            up = Semver::make(w.major, w.minor + 1, 0, "0");
        }
        return Semver::compare(v, up) < 0;
    }
    // does the version fit a range? Pieces joined by a space must all hold; sets joined by || are alternatives. Pieces: 1.2.3 (=1.2.3)  >1.2.3  >=1.2.3  <1.2.3  <=1.2.3  ^1.2.3  ~1.2.3  1.2.x  1.x  *
    // A version with a pre-release only fits a set that has a piece with a pre-release of the same 1.2.3 (as npm does). A range that is not understood is false.
    static bool satisfies(Semver v, String range) {
        if !v.ok { return false; }
        String[] sets = range.split("||");
        for si = 0 < sets.len; si++ {
            String[] raw = sets[si].trim().split(" ");
            String[] pieces = arr(raw.len + 1);
            for k = 0 < raw.len; k++ {
                if raw[k].len == 0 { continue; }
                bool only_op = true;
                for q = 0 < raw[k].len; q++ { char ch = raw[k][q]; if !(ch == '<' || ch == '>' || ch == '=' || ch == '^' || ch == '~') { only_op = false; } }
                if only_op && k + 1 < raw.len { raw[k + 1] = raw[k] + raw[k + 1]; continue; }
                pieces.push(raw[k]);
            }
            if pieces.len == 0 { pieces.push("*"); }
            bool all = true;
            bool ok = true;
            bool pre_ok = false;
            for k = 0 < pieces.len; k++ { if !Semver::comparator(v, pieces[k], @ok, @pre_ok) { all = false; } }
            if ok && all && (v.pre.len == 0 || pre_ok) { return true; }
        }
        return false;
    }
}
