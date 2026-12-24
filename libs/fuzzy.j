// fuzzy 0.1.0 -- how much two texts look alike: edit distance, Jaro-Winkler, "did you mean", counted in characters (not bytes).   #import <fuzzy>   (license: MPL-2.0)
//   using Fuzzy;   // the short form: then write the calls without Fuzzy::   (the full form Fuzzy::name(...) always works)
//   i64 d = Fuzzy::distance("kitten", "sitting");           // 3: the fewest insertions, deletions and changes of one character that turn one text into the other (Levenshtein)
//   i64 o = Fuzzy::osa("ca", "ac");                         // 1: the same, and swapping two neighbours counts as one step (optimal string alignment)
//   double r = Fuzzy::ratio("kitten", "sitting");           // 0.571..: 1 - distance / the length of the longer text (1.0 is equal, 0.0 is nothing in common)
//   double j = Fuzzy::jaro_winkler("martha", "marhta");     // 0.961..: 0 .. 1, a good match for names (the same start counts more)
//   i64 h = Fuzzy::hamming("karolin", "kathrin");           // 3: the places that differ; -1 when the lengths are not the same
//   String[] words = ...;  i64 k = Fuzzy::closest("sart", words, 2);     // the index of the nearest word within 2 steps ("did you mean"), the first one on a tie, -1 when none is near
// Characters are UTF-8 code points (a Thai letter is one character, so one step); a text that is not valid UTF-8 is read byte by byte (see <utf8>). Case counts: lower the texts first if you do not want that.
// Cost: distance and osa take (length a) x (length b) steps and 2 rows of memory; keep texts under a few thousand characters.
#import <stdlib>
#import <utf8>

struct Fuzzy {
    static i64 min3(i64 a, i64 b, i64 c) {
        i64 m = a;
        if b < m { m = b; }
        if c < m { m = c; }
        return m;
    }
    static i64 distance(String a, String b) {
        int[] x = Utf8::chars(a);
        int[] y = Utf8::chars(b);
        i64 n = x.len;
        i64 m = y.len;
        i64[] prev = arr(m + 1);
        i64[] cur = arr(m + 1);
        for j = 0 < m + 1; j++ { prev.push(j); cur.push(0); }
        for i = 1 < n + 1; i++ {
            cur[0] = i;
            for j = 1 < m + 1; j++ {
                i64 cost = 1;
                if x[i - 1] == y[j - 1] { cost = 0; }
                cur[j] = Fuzzy::min3(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost);
            }
            for j = 0 < m + 1; j++ { prev[j] = cur[j]; }
        }
        i64 r = prev[m];
        prev.free();
        cur.free();
        x.free();
        y.free();
        return r;
    }
    // the same with a swap of two neighbours as one step (the restricted Damerau distance)
    static i64 osa(String a, String b) {
        int[] x = Utf8::chars(a);
        int[] y = Utf8::chars(b);
        i64 n = x.len;
        i64 m = y.len;
        i64[] d = arr((n + 1) * (m + 1) + 1);
        for k = 0 < (n + 1) * (m + 1); k++ { d.push(0); }
        for i = 0 < n + 1; i++ { d[i * (m + 1)] = i; }
        for j = 0 < m + 1; j++ { d[j] = j; }
        for i = 1 < n + 1; i++ {
            for j = 1 < m + 1; j++ {
                i64 cost = 1;
                if x[i - 1] == y[j - 1] { cost = 0; }
                i64 v = Fuzzy::min3(d[(i - 1) * (m + 1) + j] + 1, d[i * (m + 1) + j - 1] + 1, d[(i - 1) * (m + 1) + j - 1] + cost);
                if i > 1 && j > 1 && x[i - 1] == y[j - 2] && x[i - 2] == y[j - 1] {
                    i64 t = d[(i - 2) * (m + 1) + j - 2] + 1;
                    if t < v { v = t; }
                }
                d[i * (m + 1) + j] = v;
            }
        }
        i64 r = d[n * (m + 1) + m];
        d.free();
        x.free();
        y.free();
        return r;
    }
    static double ratio(String a, String b) {
        i64 n = Utf8::len(a);
        i64 m = Utf8::len(b);
        i64 longer = n;
        if m > longer { longer = m; }
        if longer == 0 { return 1.0; }
        return 1.0 - (double)Fuzzy::distance(a, b) / (double)longer;
    }
    static i64 hamming(String a, String b) {
        int[] x = Utf8::chars(a);
        int[] y = Utf8::chars(b);
        i64 r = 0 - 1;
        if x.len == y.len {
            r = 0;
            for i = 0 < x.len; i++ { if x[i] != y[i] { r += 1; } }
        }
        x.free();
        y.free();
        return r;
    }
    static double jaro(String a, String b) {
        int[] x = Utf8::chars(a);
        int[] y = Utf8::chars(b);
        i64 n = x.len;
        i64 m = y.len;
        double res = 0.0;
        if n == 0 && m == 0 { res = 1.0; }
        else if n > 0 && m > 0 {
            i64 longer = n;
            if m > longer { longer = m; }
            i64 range = longer / 2 - 1;
            if range < 0 { range = 0; }
            i64[] ax = arr(n + 1);
            i64[] ay = arr(m + 1);
            for i = 0 < n; i++ { ax.push(0); }
            for j = 0 < m; j++ { ay.push(0); }
            i64 matches = 0;
            for i = 0 < n; i++ {
                i64 lo = i - range;
                if lo < 0 { lo = 0; }
                i64 hi = i + range + 1;
                if hi > m { hi = m; }
                for j = lo < hi; j++ {
                    if ay[j] == 0 && x[i] == y[j] { ax[i] = 1; ay[j] = 1; matches += 1; break; }
                }
            }
            if matches > 0 {
                i64 half = 0;
                i64 k = 0;
                for i = 0 < n; i++ {
                    if ax[i] == 1 {
                        while ay[k] == 0 { k += 1; }
                        if x[i] != y[k] { half += 1; }
                        k += 1;
                    }
                }
                double mm = (double)matches;
                res = (mm / (double)n + mm / (double)m + (mm - (double)(half / 2)) / mm) / 3.0;
            }
            ax.free();
            ay.free();
        }
        x.free();
        y.free();
        return res;
    }
    // the weight of a shared start is 0.1 for each of up to 4 characters; the start only counts when the Jaro value is over 0.7
    static double jaro_winkler(String a, String b) {
        double j = Fuzzy::jaro(a, b);
        if j <= 0.7 { return j; }
        int[] x = Utf8::chars(a);
        int[] y = Utf8::chars(b);
        i64 p = 0;
        while p < 4 && p < x.len && p < y.len && x[p] == y[p] { p += 1; }
        x.free();
        y.free();
        return j + (double)p * 0.1 * (1.0 - j);
    }
    // the index of the nearest word within max_dist steps (the first on a tie), or -1
    static i64 closest(String q, String[] words, i64 max_dist) {
        i64 best = 0 - 1;
        i64 bd = max_dist + 1;
        for i = 0 < words.len; i++ {
            i64 d = Fuzzy::distance(q, words[i]);
            if d < bd { bd = d; best = i; }
        }
        return best;
    }
}
