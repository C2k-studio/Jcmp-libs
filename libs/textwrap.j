// textwrap 0.1.0 -- cut a text into lines of a width, add or remove an indent, shorten a text to a width.   #import <textwrap>   (license: MPL-2.0)
//   using Textwrap;   // the short form: then write the calls without Textwrap::   (the full form Textwrap::name(...) always works)
//   String[] lines = Textwrap::wrap("the quick brown fox", 10);     // "the quick" | "brown fox"
//   String s = Textwrap::fill("the quick brown fox", 10);          // the lines joined by \n
//   String t = Textwrap::indent("a\nb\n\nc", "> ");                // "> a\n> b\n\n> c"   (a line of only blanks gets no prefix)
//   String u = Textwrap::dedent("   a\n    b\n");                  // "a\n b\n"          (the blanks that every line starts with are taken away)
//   String v = Textwrap::shorten("Hello  world, this is long", 20);   // "Hello world, [...]"   (blanks become one space; whole words only; the end " [...]")
// The rules are those of Python textwrap with: expand_tabs False, replace_whitespace True (a tab, CR, LF, VT, FF is one space), drop_whitespace True,
// break_long_words True (a word longer than the width is cut at the width), break_on_hyphens False (a hyphen is not a place to break), fix_sentence_endings False.
// The width counts bytes (right for ASCII; a UTF-8 letter of several bytes counts as several). A width below 1 is taken as 1. `shorten` of a width smaller than "[...]" gives "".
#import <stdlib>

struct Textwrap {
    static bool is_ws(char c) { return c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == 11 || c == 12; }

    // the lines of the text, none longer than width
    static String[] wrap(String text, i64 width) {
        if width < 1 { width = 1; }
        // chunks: runs of blanks (each blank is one space) and words
        String[] chunks = arr(16);
        String cur = "";
        bool in_ws = false;
        for i = 0 < text.len; i++ {
            char c = text[i];
            bool w = Textwrap::is_ws(c);
            if i > 0 && w != in_ws { chunks.push(cur + ""); cur.clear(); }
            in_ws = w;
            if w { cur.push(' '); } else { cur.push(c); }
        }
        if cur.len > 0 { chunks.push(cur + ""); }
        String[] lines = arr(8);
        i64 at = 0;
        while at < chunks.len {
            String line = "";
            // blanks at the start of a line (not the first line) are dropped
            if lines.len > 0 && chunks[at][0] == ' ' { at += 1; }
            while at < chunks.len {
                String ch = chunks[at];
                if line.len + ch.len <= width { line.append(ch); at += 1; } else { break; }
            }
            // a word longer than the width: cut it at what is left of the line
            if at < chunks.len && chunks[at].len > width {
                i64 left = width - line.len;
                String ch2 = chunks[at];
                line.append(ch2.slice(0, left));
                chunks[at] = ch2.slice(left, ch2.len) + "";
                if chunks[at].len == 0 { at += 1; }
            }
            // blanks at the end of a line are dropped
            while line.len > 0 && line[line.len - 1] == ' ' { line.pop(); }
            if line.len == 0 { continue; }
            lines.push(line + "");
            if at >= chunks.len { break; }
        }
        return lines;
    }

    static String fill(String text, i64 width) {
        String[] l = Textwrap::wrap(text, width);
        String r = "";
        for i = 0 < l.len; i++ { if i > 0 { r.push('\n'); } r.append(l[i]); }
        return r;
    }

    // the prefix goes in front of every line that has a character other than a blank; the line ends are kept
    static String indent(String text, String prefix) {
        String r = "";
        i64 i = 0;
        while i < text.len {
            i64 e = i;
            bool any = false;
            while e < text.len && text[e] != '\n' { if !Textwrap::is_ws(text[e]) { any = true; } e += 1; }
            if any { r.append(prefix); }
            for k = i < e; k++ { r.push(text[k]); }
            if e < text.len { r.push('\n'); }
            i = e + 1;
        }
        return r;
    }

    // the longest run of spaces and tabs that every line with a visible character starts with is taken away; a line of only spaces and tabs becomes empty
    static String dedent(String text) {
        String margin = "";
        bool have = false;
        i64 i = 0;
        while i < text.len {
            i64 s = i;
            while s < text.len && (text[s] == ' ' || text[s] == '\t') { s += 1; }
            i64 e = s;
            while e < text.len && text[e] != '\n' { e += 1; }
            if s < e {                                              // a visible character follows the blanks
                String ind = text.slice(i, s) + "";
                if !have { margin = ind; have = true; }
                else {
                    i64 k = 0;
                    while k < margin.len && k < ind.len && margin[k] == ind[k] { k += 1; }
                    margin = margin.slice(0, k) + "";
                }
            }
            i = e + 1;
        }
        String r = "";
        i = 0;
        while i < text.len {
            i64 s = i;
            while s < text.len && (text[s] == ' ' || text[s] == '\t') { s += 1; }
            i64 e = s;
            while e < text.len && text[e] != '\n' { e += 1; }
            if s < e {
                i64 skip = margin.len;
                if skip > s - i { skip = s - i; }
                for k = (i + skip) < e; k++ { r.push(text[k]); }
            }
            if e < text.len { r.push('\n'); }
            i = e + 1;
        }
        return r;
    }

    // blanks become one space; when the text is longer than width, whole words are kept and " [...]" is added; no word fits: "[...]"
    static String shorten(String text, i64 width) {
        String ph = " [...]";
        String[] words = arr(8);
        String cur = "";
        for i = 0 < text.len + 1; i++ {
            if i == text.len || Textwrap::is_ws(text[i]) {
                if cur.len > 0 { words.push(cur + ""); cur.clear(); }
            } else { cur.push(text[i]); }
        }
        String all = "";
        for i = 0 < words.len; i++ { if i > 0 { all.push(' '); } all.append(words[i]); }
        if all.len <= width { return all; }
        if width < 5 { return ""; }
        String r = "";
        String best = "";
        for i = 0 < words.len; i++ {
            if i > 0 { r.push(' '); }
            r.append(words[i]);
            if r.len + ph.len <= width { best = r + ph; } else { break; }
        }
        if best.len == 0 { return "[...]"; }
        return best;
    }
}
