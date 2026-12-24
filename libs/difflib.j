// difflib 0.1.0 -- what changed between two lists of lines: the shortest edit script, and a unified diff that GNU patch reads.   #import <difflib>   (license: MPL-2.0)
//   using Difflib;   // the short form: then write the calls without Difflib::   (the full form Difflib::name(...) always works)
//   String[] a = Difflib::lines("one\ntwo\nthree\n");   String[] b = Difflib::lines("one\n2\nthree\nfour\n");       // a text cut into lines (no new line kept; none left at the end)
//   Edits e = Difflib::edits(a, b);        // e.kind[i]: 0 the line is kept, 1 it is taken out of a, 2 it is put into b;  e.text[i] is the line; kept lines come in both lists, in order
//   i64 n = Difflib::distance(a, b);       // the lines taken out plus the lines put in (the smallest number: a longest common subsequence of the lines is kept)
//   String d = Difflib::unified(a, b, "a/file.txt", "b/file.txt", 3);        // "" when the lists are equal, else  ---  +++  and the hunks  @@ -1,3 +1,4 @@  with 3 lines of context
// The numbers of a hunk follow GNU diff: a count of 1 is written without ",1", an empty side starts at the line before ("-0,0" for an empty file). The tests give the diff to GNU patch.
// Cost: the table of the longest common subsequence is (lines of a + 1) * (lines of b + 1) numbers of 8 bytes; over 4 million cells the program stops with a message (cut the lists first).
#import <stdlib>

struct Edits {
    i64[] kind;                      // 0 kept, 1 taken out of a, 2 put into b
    String[] text;
    void free(self) { self.kind.free(); self.text.free(); }
}

struct Difflib {
    static void stop(String m) { Sys::panic(m.c()); }

    // a text cut at the new lines; a text that ends with a new line has no empty line at the end; "" gives no lines
    static String[] lines(String text) {
        String[] out = arr(8);
        String cur = "";
        for i = 0 < text.len; i++ {
            if text[i] == '\n' { out.push(cur + ""); cur.clear(); } else { cur.push(text[i]); }
        }
        if cur.len > 0 { out.push(cur + ""); }
        return out;
    }

    static Edits edits(String[] a, String[] b) {
        i64 n = a.len;
        i64 m = b.len;
        if (n + 1) * (m + 1) > 4000000 { Difflib::stop("Difflib: the lists are too long for the table (over 4 million cells): cut them first"); }
        // len[i][j] = the length of the longest common subsequence of a[i..] and b[j..]
        i64 w = m + 1;
        i64[] len = arr((n + 1) * w + 1);
        for i = 0 < (n + 1) * w; i++ { len.push(0); }
        i64 i = n - 1;
        while i >= 0 {
            i64 j = m - 1;
            while j >= 0 {
                if a[i] == b[j] { len[i * w + j] = len[(i + 1) * w + j + 1] + 1; }
                else if len[(i + 1) * w + j] >= len[i * w + j + 1] { len[i * w + j] = len[(i + 1) * w + j]; }
                else { len[i * w + j] = len[i * w + j + 1]; }
                j -= 1;
            }
            i -= 1;
        }
        Edits e;
        e.kind = arr(n + m + 1);
        e.text = arr(n + m + 1);
        i64 x = 0;
        i64 y = 0;
        while x < n || y < m {
            if x < n && y < m && a[x] == b[y] { e.kind.push(0); e.text.push(a[x] + ""); x += 1; y += 1; }
            else if x < n && (y >= m || len[(x + 1) * w + y] >= len[x * w + y + 1]) { e.kind.push(1); e.text.push(a[x] + ""); x += 1; }
            else { e.kind.push(2); e.text.push(b[y] + ""); y += 1; }
        }
        len.free();
        return e;
    }

    // the lines taken out plus the lines put in
    static i64 distance(String[] a, String[] b) {
        Edits e = Difflib::edits(a, b);
        i64 d = 0;
        for i = 0 < e.kind.len; i++ { if e.kind[i] != 0 { d += 1; } }
        e.free();
        return d;
    }

    // "start,count" of a hunk side as GNU diff writes it: first is the number of the first line of the side in its list (1 based; the number of the next line when the side is empty)
    static String range(i64 first, i64 count) {
        if count == 0 { return stg(first - 1) + ",0"; }
        if count == 1 { return stg(first); }
        return stg(first) + "," + stg(count);
    }

    // a unified diff (--- name_a, +++ name_b, hunks with `context` lines round the changes); "" when nothing changed
    static String unified(String[] a, String[] b, String name_a, String name_b, i64 context) {
        if context < 0 { context = 0; }
        Edits e = Difflib::edits(a, b);
        i64 total = e.kind.len;
        // the positions of the changes
        i64[] ch = arr(16);
        for i = 0 < total; i++ { if e.kind[i] != 0 { ch.push(i); } }
        if ch.len == 0 { e.free(); ch.free(); return ""; }
        // the line numbers of a and of b at each position of the script (1 based, of the next line)
        i64[] na = arr(total + 2);
        i64[] nb = arr(total + 2);
        i64 pa = 1;
        i64 pb = 1;
        for i = 0 < total; i++ {
            na.push(pa);
            nb.push(pb);
            if e.kind[i] != 2 { pa += 1; }
            if e.kind[i] != 1 { pb += 1; }
        }
        String out = "--- " + name_a + "\n+++ " + name_b + "\n";
        i64 k = 0;
        while k < ch.len {
            // a hunk: from the first change minus the context to the last change of the group plus the context; changes closer than 2 * context + 1 lines share a hunk
            i64 g0 = k;
            while k + 1 < ch.len && ch[k + 1] - ch[k] - 1 <= 2 * context { k += 1; }
            i64 first = ch[g0] - context;
            if first < 0 { first = 0; }
            i64 last = ch[k] + context;
            if last > total - 1 { last = total - 1; }
            i64 ca = 0;
            i64 cb = 0;
            for i = first < last + 1; i++ { if e.kind[i] != 2 { ca += 1; } if e.kind[i] != 1 { cb += 1; } }
            out = out + "@@ -" + Difflib::range(na[first], ca) + " +" + Difflib::range(nb[first], cb) + " @@\n";
            for i = first < last + 1; i++ {
                String sign = " ";
                if e.kind[i] == 1 { sign = "-"; }
                if e.kind[i] == 2 { sign = "+"; }
                out = out + sign + e.text[i] + "\n";
            }
            k += 1;
        }
        e.free();
        ch.free();
        na.free();
        nb.free();
        return out;
    }
}
