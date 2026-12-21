// glob 0.2.1 -- does a name fit a pattern with * (any text), ? (one character) and [abc] / [a-z] (one of)?   #import <glob>   (license: MPL-2.0)
//   using Glob;   // the short form: then write the calls without Glob::   (the full form Glob::name(...) always works)
//   Glob::matches("*.jex", "main.jex")      // true
//   Glob::matches("img_??.png", "img_07.png")   // true
//   Glob::matches("[a-c]*", "beta")         // true
// The whole name must fit (like the shell). Capitals count.
#import <stdlib>

struct Glob {
    // one pass over the name; after a * that did not work out, the * takes one character more (no recursion: the time grows with
    // pattern length times name length at most)
    static bool matches(String pat, String name) {
        i64 pi = 0;
        i64 ti = 0;
        i64 star = 0 - 1;
        i64 mark = 0;
        while ti < name.len {
            if pi < pat.len && pat[pi] == '*' { star = pi; mark = ti; pi += 1; continue; }
            i64 next = 0 - 1;
            if pi < pat.len { next = Glob::one(pat, pi, name[ti]); }
            if next >= 0 { pi = next; ti += 1; }
            else if star >= 0 { pi = star + 1; mark += 1; ti = mark; }
            else { return false; }
        }
        while pi < pat.len && pat[pi] == '*' { pi += 1; }
        return pi == pat.len;
    }

    // does the piece of the pattern at pi (a character, ? or [..]) take c? the place after the piece, or -1
    static i64 one(String p, i64 pi, char c) {
        char k = p[pi];
        if k == '?' { return pi + 1; }
        if k == '[' {
            i64 close = pi + 1;
            while close < p.len && p[close] != ']' { close += 1; }
            if close < p.len {
                bool hit = false;
                bool neg = false;
                i64 q = pi + 1;
                if q < close && (p[q] == '!' || p[q] == '^') { neg = true; q += 1; }
                while q < close {
                    if q + 2 < close && p[q + 1] == '-' {
                        if c >= p[q] && c <= p[q + 2] { hit = true; }
                        q += 3;
                    } else {
                        if c == p[q] { hit = true; }
                        q += 1;
                    }
                }
                if hit == neg { return 0 - 1; }
                return close + 1;
            }
        }
        if k != c { return 0 - 1; }
        return pi + 1;
    }
}
