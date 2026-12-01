// glob 0.1.0 -- does a name fit a pattern with * (any text), ? (one character) and [abc] / [a-z] (one of)?   #import <glob>   (license: MPL-2.0)
//   Glob::matches("*.jex", "main.jex")      // true
//   Glob::matches("img_??.png", "img_07.png")   // true
//   Glob::matches("[a-c]*", "beta")         // true
// The whole name must fit (like the shell). Capitals count.
#import <stdlib>

struct Glob {
    static bool matches(String pat, String name) { return Glob::m(pat, 0, name, 0); }

    static bool m(String p, i64 pi, String t, i64 ti) {
        while pi < p.len {
            char c = p[pi];
            if c == '*' {
                while pi < p.len && p[pi] == '*' { pi += 1; }
                if pi == p.len { return true; }
                i64 k = ti;
                while k <= t.len {
                    if Glob::m(p, pi, t, k) { return true; }
                    k += 1;
                }
                return false;
            }
            if ti >= t.len { return false; }
            if c == '?' { pi += 1; ti += 1; continue; }
            if c == '[' {
                i64 close = pi + 1;
                while close < p.len && p[close] != ']' { close += 1; }
                if close >= p.len { if t[ti] != '[' { return false; } pi += 1; ti += 1; continue; }
                bool hit = false;
                bool neg = false;
                i64 q = pi + 1;
                if q < close && (p[q] == '!' || p[q] == '^') { neg = true; q += 1; }
                while q < close {
                    if q + 2 < close && p[q + 1] == '-' {
                        if t[ti] >= p[q] && t[ti] <= p[q + 2] { hit = true; }
                        q += 3;
                    } else {
                        if t[ti] == p[q] { hit = true; }
                        q += 1;
                    }
                }
                if hit == neg { return false; }
                pi = close + 1;
                ti += 1;
                continue;
            }
            if t[ti] != c { return false; }
            pi += 1;
            ti += 1;
        }
        return ti == t.len;
    }
}
