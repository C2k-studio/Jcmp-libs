// lists 0.1.1 -- the things done to a list again and again: add up, find, turn round, no doubles, join.   #import <lists>   (license: MPL-2.0)
//   using Lists;   // the short form: then write the calls without Lists::   (the full form Lists::name(...) always works)
//   i64[] a = Lists::range(1, 6);                 // 1 2 3 4 5
//   Lists::sum(a)  Lists::min(a)  Lists::max(a)  Lists::average(a)      // min / max of an empty list: 0
//   Lists::index_of(a, 3)  Lists::has(a, 3)  Lists::count(a, 3)
//   Lists::reverse(a);  Lists::shuffle(a, 42);    // in place; the same seed gives the same order
//   i64[] u = Lists::unique(a);  i64 at = Lists::search(sorted, 7);      // -1: not there (the list must be in order)
//   String s = Lists::join(words, ", ");  String t = Lists::join_ints(a, " ");  Lists::find_text(words, "x")
#import <stdlib>

struct Lists {
    static i64[] range(i64 from, i64 to) {
        i64[] r = arr(16);
        for i = from < to; i++ { r.push(i); }
        return r;
    }
    static i64 sum(i64[] a) { i64 s = 0; for i = 0 < a.len; i++ { s += a[i]; } return s; }
    static i64 min(i64[] a) {
        if a.len == 0 { return 0; }
        i64 m = a[0];
        for i = 1 < a.len; i++ { if a[i] < m { m = a[i]; } }
        return m;
    }
    static i64 max(i64[] a) {
        if a.len == 0 { return 0; }
        i64 m = a[0];
        for i = 1 < a.len; i++ { if a[i] > m { m = a[i]; } }
        return m;
    }
    static double average(i64[] a) {
        if a.len == 0 { return 0.0; }
        return (double)Lists::sum(a) / (double)a.len;
    }
    static i64 index_of(i64[] a, i64 v) { for i = 0 < a.len; i++ { if a[i] == v { return i; } } return 0 - 1; }
    static bool has(i64[] a, i64 v) { return Lists::index_of(a, v) >= 0; }
    static i64 count(i64[] a, i64 v) { i64 n = 0; for i = 0 < a.len; i++ { if a[i] == v { n += 1; } } return n; }
    static void reverse(i64[] a) {
        i64 i = 0;
        i64 j = a.len - 1;
        while i < j { i64 t = a[i]; a[i] = a[j]; a[j] = t; i += 1; j -= 1; }
    }
    static void shuffle(i64[] a, i64 seed) {
        i64 s = seed;
        i64 i = a.len - 1;
        while i > 0 {
            s = (s * 1103515245 + 12345) & 2147483647;
            i64 j = (s >> 16) % (i + 1);
            i64 t = a[i]; a[i] = a[j]; a[j] = t;
            i -= 1;
        }
    }
    // the first of every value, in the order of the list
    static i64[] unique(i64[] a) {
        i64[] r = arr(a.len + 1);
        Set<i64> seen;
        for i = 0 < a.len; i++ { if seen.add(a[i]) { r.push(a[i]); } }
        return r;
    }
    // in a list that is in order: the place of v, or -1
    static i64 search(i64[] a, i64 v) {
        i64 lo = 0;
        i64 hi = a.len - 1;
        while lo <= hi {
            i64 mid = (lo + hi) / 2;
            if a[mid] == v { return mid; }
            if a[mid] < v { lo = mid + 1; } else { hi = mid - 1; }
        }
        return 0 - 1;
    }
    static String join(String[] a, String sep) {
        String r = "";
        for i = 0 < a.len; i++ { if i > 0 { r += sep; } r += a[i]; }
        return r;
    }
    static String join_ints(i64[] a, String sep) {
        String r = "";
        for i = 0 < a.len; i++ { if i > 0 { r += sep; } r += stg(a[i]); }
        return r;
    }
    static i64 find_text(String[] a, String v) { for i = 0 < a.len; i++ { if a[i] == v { return i; } } return 0 - 1; }
}
