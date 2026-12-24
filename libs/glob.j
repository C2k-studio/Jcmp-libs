// glob 0.3.0 -- does a name fit a pattern with * (any text), ? (one character) and [abc] / [a-z] (one of)?   #import <glob>   (license: MPL-2.0)
//   using Glob;   // the short form: then write the calls without Glob::   (the full form Glob::name(...) always works)
//   Glob::matches("*.jex", "main.jex")      // true
//   Glob::matches("img_??.png", "img_07.png")   // true
//   Glob::matches("[a-c]*", "beta")         // true
//   Glob::path_matches("src/**/*.jex", "src/a/b/x.jex")   // true: ** is any number of folders, * stays inside one;  Glob::filter("*.jex", names)  Glob::expand("a{b,c}d")  // abd acd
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

    // ---- 0.3.0: paths, braces, lists ----
    // a pattern for paths: * ? [..] never match a / ; a piece that is exactly ** matches any number of whole folders (also none), so **/a.txt fits a.txt and x/y/a.txt ; a trailing /** fits what is below
    static bool path_matches(String pat, String path) {
        String[] p = pat.split("/");
        String[] s = path.split("/");
        return Glob::seg(p, 0, s, 0);
    }
    static bool seg(String[] p, i64 pi, String[] s, i64 si) {
        while pi < p.len {
            if p[pi] == "**" {
                if pi == p.len - 1 { return si < s.len; }
                for k = si < s.len + 1; k++ { if Glob::seg(p, pi + 1, s, k) { return true; } }
                return false;
            }
            if si >= s.len { return false; }
            if !Glob::matches(p[pi], s[si]) { return false; }
            pi += 1;
            si += 1;
        }
        return si == s.len;
    }
    // the names of a list that fit the pattern (a * may cross a /: the rule of matches), in their order
    static String[] filter(String pat, String[] names) {
        String[] out = arr(names.len + 1);
        for i = 0 < names.len; i++ { if Glob::matches(pat, names[i]) { out.push(names[i] + ""); } }
        return out;
    }
    // the shell braces: a{b,c}d is abd and acd; they nest ({a,b{1,2}}); a { with no matching } or no comma stays as it is
    static String[] expand(String pat) {
        String[] out = arr(4);
        i64 open = 0 - 1;
        i64 depth = 0;
        i64 close = 0 - 1;
        for i = 0 < pat.len; i++ {
            if pat[i] == '{' { if depth == 0 && open < 0 { open = i; } depth += 1; }
            else if pat[i] == '}' && depth > 0 { depth -= 1; if depth == 0 && open >= 0 && close < 0 { close = i; } }
            if close >= 0 { break; }
        }
        if open < 0 || close < 0 { out.push(pat + ""); return out; }
        String inner = pat.slice(open + 1, close);
        String[] parts = arr(4);
        i64 d = 0;
        i64 from = 0;
        for i = 0 < inner.len; i++ {
            if inner[i] == '{' { d += 1; }
            else if inner[i] == '}' { d -= 1; }
            else if inner[i] == ',' && d == 0 { parts.push(inner.slice(from, i)); from = i + 1; }
        }
        parts.push(inner.slice(from, inner.len));
        if parts.len < 2 {
            String[] rest = Glob::expand(pat.slice(close + 1, pat.len));
            for r = 0 < rest.len; r++ { out.push(pat.slice(0, close + 1) + rest[r]); }
            return out;
        }
        String head = pat.slice(0, open);
        String[] tails = Glob::expand(pat.slice(close + 1, pat.len));
        for a = 0 < parts.len; a++ {
            String[] mids = Glob::expand(parts[a]);
            for m = 0 < mids.len; m++ { for t = 0 < tails.len; t++ { out.push(head + mids[m] + tails[t]); } }
        }
        return out;
    }
}
