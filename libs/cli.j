// cli 0.2.1 -- the wrong-word part of the command line standard: which word was meant, and which level is wrong.   #import <cli>   (license: MPL-2.0)
//   using Cli;   // the short form: then write the calls without Cli::   (the full form Cli::name(...) always works)
//   Cli::cost("lsit", "list")              // letters to add, drop, change or swap to get one word from the other (99 when a word has more than 40 letters)
//   Cli::nearest("lsit", "list add login") // the word of the list that was probably meant, "" when none is near (2 letters away; 1 for words up to 3 letters)
//   Cli::wrong("simucli", Cli::SUB(), "simucli distro", "lsit", "list add login", "simucli help distro")   // prints the message to jerr, returns 2
//   Cli::wrap(text, 38)                    // the text with every line cut at a space so that it is at most 38 columns (the indent of a line is kept for its next lines)
// The levels: Cli::COMMAND(), Cli::SUB(), Cli::FLAG(), Cli::VALUE(). The message names the level, marks the word with ^ and lists what is valid there.
#import <stdlib>

struct Cli {
    static i64 COMMAND() { return 0; }
    static i64 SUB() { return 1; }
    static i64 FLAG() { return 2; }
    static i64 VALUE() { return 3; }

    // the columns that a letter takes: 0 for a combining mark (Thai above / below marks), else 1 (a wide letter counts 1: the width of the CJK is not looked at)
    static i64 cols(String s) {
        i64 n = 0;
        i64 i = 0;
        while i < s.len {
            i64 c = s[i] & 255;
            if c >= 128 && c < 192 { i += 1; continue; }              // the follow bytes of a letter
            if c == 224 && i + 2 < s.len {                            // E0 B8/B9 xx: the Thai block
                i64 b1 = s[i + 1] & 255;
                i64 b2 = s[i + 2] & 255;
                bool mark = false;
                if b1 == 184 && (b2 == 177 || (b2 >= 180 && b2 <= 186)) { mark = true; }      // U+0E31, U+0E34 .. U+0E3A
                if b1 == 185 && b2 >= 135 && b2 <= 142 { mark = true; }                       // U+0E47 .. U+0E4E
                if !mark { n += 1; }
                i += 1;
                continue;
            }
            n += 1;
            i += 1;
        }
        return n;
    }

    // the text with each line cut at a space so that no line is longer than width columns (a word longer than width stays whole); the spaces that
    // start a line are kept for the lines that come from it
    static String wrap(String text, i64 width) {
        String out = "";
        String[] lines = text.split("\n");
        for li in 0..lines.len {
            String line = lines[li] + "";
            i64 ind = 0;
            while ind < line.len && line[ind] == ' ' { ind += 1; }
            if Cli::cols(line) <= width || ind >= line.len {
                out = out + line;
                if li + 1 < lines.len { out = out + "\n"; }
                continue;
            }
            String pad = line.slice(0, ind) + "";
            String[] words = line.slice(ind, line.len).split(" ");
            String cur = pad + "";
            bool fresh = true;
            for wi in 0..words.len {
                String w = words[wi] + "";
                if w.len == 0 { continue; }
                if fresh { cur = cur + w; fresh = false; }
                else if Cli::cols(cur) + 1 + Cli::cols(w) <= width { cur = cur + " " + w; }
                else { out = out + cur + "\n"; cur = pad + w; }
            }
            out = out + cur;
            if li + 1 < lines.len { out = out + "\n"; }
        }
        return out;
    }

    static i64 cost(String a, String b) {
        i64 d[1681];
        i64 n = a.len; i64 m = b.len;
        if n > 40 || m > 40 { return 99; }
        for i = 0 < n + 1; i++ { d[i * 41] = i; }
        for j = 0 < m + 1; j++ { d[j] = j; }
        for i = 1 < n + 1; i++ {
            for j = 1 < m + 1; j++ {
                i64 sub = 1; if a[i - 1] == b[j - 1] { sub = 0; }
                i64 v = d[(i - 1) * 41 + j - 1] + sub;
                i64 u = d[(i - 1) * 41 + j] + 1; if u < v { v = u; }
                i64 l = d[i * 41 + j - 1] + 1; if l < v { v = l; }
                if i > 1 && j > 1 {
                    if a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1] { i64 t = d[(i - 2) * 41 + j - 2] + 1; if t < v { v = t; } }
                }
                d[i * 41 + j] = v;
            }
        }
        return d[n * 41 + m];
    }

    // words are separated by one space
    static String nearest(String w, String words) {
        String best = "";
        i64 cost = 99;
        String one = "";
        for i = 0 < words.len + 1; i++ {
            bool end = i == words.len;
            if !end { end = words[i] == ' '; }
            if end {
                if one.len > 0 {
                    i64 c = Cli::cost(w + "", one + "");
                    bool starts = false;
                    if w.len >= 2 { starts = one.starts_with(w + ""); }
                    if starts { c = 1; }
                    if c < cost { cost = c; best = one + ""; }
                }
                one = "";
            } else { one = one + words[i]; }
        }
        i64 most = 2; if w.len <= 3 { most = 1; }
        if cost > most { return ""; }
        return best;
    }

    // tool: the program; level: Cli::COMMAND ...; before: the words before the wrong one ("simucli distro", for a flag the command path);
    // word: the wrong word; words: the valid ones at this level; help: the line "see: ..."
    static i64 wrong(String tool, i64 level, String before, String word, String words, String help) {
        String lead = "";
        if before.len > 0 { lead = before + " "; }
        String ctx = before + "";
        if ctx.starts_with(tool + " ") { ctx = ctx.slice(tool.len + 1, ctx.len); }
        if ctx == tool { ctx = ""; }
        if level == 0 { jerr << tool << ": unknown command \"" << word << "\"\n"; }
        else if level == 1 { jerr << tool << ": \"" << word << "\" is not a subcommand of \"" << ctx << "\"\n"; }
        else if level == 2 { jerr << tool << ": \"" << word << "\" is not a flag of \"" << ctx << "\"\n"; }
        else { jerr << tool << ": " << before << ": \"" << word << "\" is not one of: " << words << "\n"; }
        if level < 3 {
            jerr << "\n  " << lead << word << "\n  ";
            for i = 0 < lead.len; i++ { jerr << " "; }
            for i = 0 < word.len; i++ { jerr << "^"; }
            jerr << "\n";
        }
        String n = Cli::nearest(word + "", words + "");
        if n.len > 0 {
            if level == 2 { jerr << "\ndid you mean:  " << n << "\n"; }
            else if level < 3 { jerr << "\ndid you mean:  " << lead << n << "\n"; }
        }
        if level == 1 { jerr << "subcommands of " << ctx << ": " << words << "\n"; }
        else if level == 2 { jerr << "flags of " << ctx << ": " << words << "\n"; }
        else if level == 0 { jerr << "\ncommands: " << words << "\n"; }
        if help.len > 0 { jerr << "see: " << help << "\n"; }
        return 2;
    }
}
