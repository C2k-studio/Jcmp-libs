// cli 0.3.0 -- the wrong-word part of the command line standard: which word was meant, and which level is wrong.   #import <cli>   (license: MPL-2.0)
//   using Cli;   // the short form: then write the calls without Cli::   (the full form Cli::name(...) always works)
//   Cli::cost("lsit", "list")              // letters to add, drop, change or swap to get one word from the other (99 when a word has more than 40 letters)
//   Cli::nearest("lsit", "list add login") // the word of the list that was probably meant, "" when none is near (2 letters away; 1 for words up to 3 letters)
//   Cli::wrong("simucli", Cli::SUB(), "simucli distro", "lsit", "list add login", "simucli help distro")   // prints the message to jerr, returns 2
//   Cli::wrap(text, 38)                    // the text with every line cut at a space so that it is at most 38 columns (the indent of a line is kept for its next lines)
//   Cli::window("Title", "body text", 30, "round")   // a box with a title and a body that is wrapped to fit: styles single double round heavy ascii; Cli::beside(a, b, 2) puts two blocks side by side;
//   Cli::pad(s, n)  Cli::centre(s, n)  Cli::clip(s, n)  Cli::width(s)   // by the columns a text takes on a terminal (Thai, CJK, emoji), not by bytes
// The levels: Cli::COMMAND(), Cli::SUB(), Cli::FLAG(), Cli::VALUE(). The message names the level, marks the word with ^ and lists what is valid there.
#import <stdlib>
#import <utf8>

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
        for li = 0 < lines.len; li++ {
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
            for wi = 0 < words.len; wi++ {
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

    // ---- 0.3.0: windows (boxes with a title), panels side by side, a screen of cells ----
    // the box characters of a style: "single", "double", "round", "heavy" or "ascii" (another name is single): six characters top-left, top-right, bottom-left, bottom-right, horizontal, vertical
    static String[] box_chars(String style) {
        String[] c = arr(6);
        if style == "double" { c.push("╔"); c.push("╗"); c.push("╚"); c.push("╝"); c.push("═"); c.push("║"); }
        else if style == "round" { c.push("╭"); c.push("╮"); c.push("╰"); c.push("╯"); c.push("─"); c.push("│"); }
        else if style == "heavy" { c.push("┏"); c.push("┓"); c.push("┗"); c.push("┛"); c.push("━"); c.push("┃"); }
        else if style == "ascii" { c.push("+"); c.push("+"); c.push("+"); c.push("+"); c.push("-"); c.push("|"); }
        else { c.push("┌"); c.push("┐"); c.push("└"); c.push("┘"); c.push("─"); c.push("│"); }
        return c;
    }
    // the columns a text takes on a terminal (Thai marks 0, Chinese / Japanese / Korean letters and emoji 2)
    static i64 width(String s) { return Utf8::text_width(s); }
    // the text cut so that it takes at most `cols` columns; a cut text ends in "…" (one column)
    static String clip(String s, i64 cols) {
        if cols <= 0 { return ""; }
        if Utf8::text_width(s) <= cols { return s + ""; }
        String o = "";
        i64 used = 0;
        i64 n = Utf8::count(s);
        for k = 0 < n; k++ {
            String ch = Utf8::text_at(s, k);
            i64 w = Utf8::text_width(ch);
            if used + w > cols - 1 { break; }
            o.append(ch);
            used += w;
        }
        return o + "…";
    }
    // the text with spaces after it up to `cols` columns (a longer text is cut with clip)
    static String pad(String s, i64 cols) {
        String t = Cli::clip(s, cols);
        i64 w = Utf8::text_width(t);
        String o = t + "";
        for i = w < cols; i++ { o.push(' '); }
        return o;
    }
    static String centre(String s, i64 cols) {
        String t = Cli::clip(s, cols);
        i64 w = Utf8::text_width(t);
        i64 left = (cols - w) / 2;
        String o = "";
        for i = 0 < left; i++ { o.push(' '); }
        o.append(t);
        for i = left + w < cols; i++ { o.push(' '); }
        return o;
    }
    // a window: `width` columns wide (6 or more: a smaller number is 6), the title in the top line, the body cut into lines that fit (a new line in the body is kept), a bottom line. Every line has the same width.
    //   ┌─ Title ─────┐
    //   │ the body    │
    //   └─────────────┘
    static String window(String title, String body, i64 width, String style) {
        if width < 6 { width = 6; }
        String[] c = Cli::box_chars(style);
        i64 inner = width - 2;
        String o = c[0];
        String t = "";
        if title.len > 0 { t = " " + Cli::clip(title, inner - 3) + " "; }
        o.append(c[4]);
        if title.len > 0 { o.append(t); }
        i64 used = 1 + Utf8::text_width(t);
        for i = used < inner; i++ { o.append(c[4]); }
        o.append(c[1]);
        o.append("\n");
        String[] paras = body.split("\n");
        for p = 0 < paras.len; p++ {
            String[] ls = Cli::wrap(paras[p], inner - 2).split("\n");
            for l = 0 < ls.len; l++ {
                o.append(c[5]);
                o.append(" ");
                o.append(Cli::pad(ls[l], inner - 2));
                o.append(" ");
                o.append(c[5]);
                o.append("\n");
            }
        }
        o.append(c[2]);
        for i = 0 < inner; i++ { o.append(c[4]); }
        o.append(c[3]);
        return o;
    }
    // two blocks of lines side by side with `gap` spaces between (the shorter one is filled with blanks; the left one is padded to its widest line)
    static String beside(String a, String b, i64 gap) {
        String[] la = a.split("\n");
        String[] lb = b.split("\n");
        i64 wa = 0;
        for i = 0 < la.len; i++ { i64 w = Utf8::text_width(la[i]); if w > wa { wa = w; } }
        i64 wb = 0;
        for i = 0 < lb.len; i++ { i64 w = Utf8::text_width(lb[i]); if w > wb { wb = w; } }
        i64 n = la.len;
        if lb.len > n { n = lb.len; }
        String o = "";
        for i = 0 < n; i++ {
            String x = "";
            String y = "";
            if i < la.len { x = la[i] + ""; }
            if i < lb.len { y = lb[i] + ""; }
            if i > 0 { o.push('\n'); }
            o.append(Cli::pad(x, wa));
            for g = 0 < gap; g++ { o.push(' '); }
            o.append(Cli::pad(y, wb));
        }
        return o;
    }
}

// a screen of cells for text windows: draw text, fill, windows (that may overlap: the later one is on top), then render() gives the lines to write to a terminal, with colour codes only where the colour changes
//   CliScreen sc = CliScreen::make(60, 12);
//   sc.look("round", "36");   sc.window(0, 0, 30, 8, "Files", "a.txt\nb.txt");          // x, y, width, height, title, body; look(): style and colour (a number list for ESC[...m, "" none) of the windows after it
//   sc.look("double", "33");  sc.window(20, 4, 36, 7, "Log", "started\nready");
//   sc.text(2, 10, "q: quit", "1");   jout << sc.render() << "\n";   sc.free();
// A wide letter takes two cells, a combining mark joins the cell before it; what falls outside the screen is cut. The body of a window is wrapped to its width and cut to its height (the last line ends in an ellipsis).
struct CliScreen {
    i64 w;
    i64 h;
    String[] ch;               // w * h cells: the letter of a cell (with its marks), " " for blank, "" for the second half of a wide letter
    String[] sgr;              // w * h: the colour number list of a cell, "" none
    String look_style;         // the style and the colour that window() uses (set with look())
    String look_colour;
    bool made;

    static CliScreen make(i64 w, i64 h) {
        CliScreen s;
        if w < 1 { w = 1; }
        if h < 1 { h = 1; }
        s.w = w;
        s.h = h;
        s.ch = arr(w * h + 1);
        s.sgr = arr(w * h + 1);
        for i = 0 < w * h; i++ { s.ch.push(" "); s.sgr.push(""); }
        s.look_style = "single";
        s.look_colour = "";
        s.made = true;
        return s;
    }
    // the style ("single", "double", "round", "heavy", "ascii") and the colour (a number list for ESC [ n m, such as "36" or "1;33", "" none) of the next windows
    void look(self, String style, String colour) { self.look_style = style + ""; self.look_colour = colour + ""; }
    void free(self) {
        if !self.made { return; }
        self.made = false;
        self.look_style.free(); self.look_colour.free();
        for i = 0 < self.ch.len; i++ { self.ch[i].free(); self.sgr[i].free(); }
        self.ch.free();
        self.sgr.free();
    }
    void put(self, i64 x, i64 y, String letter, String colour) {
        if x < 0 || y < 0 || x >= self.w || y >= self.h { return; }
        i64 at = y * self.w + x;
        // a wide letter is never left in half: when this cell is the second half of one, its first half becomes a blank; when it is the first half of one, its second half becomes a blank
        if self.ch[at].len == 0 && x > 0 { self.ch[at - 1] = " "; }
        if x + 1 < self.w && self.ch[at].len > 0 && Utf8::text_width(self.ch[at]) == 2 && self.ch[at + 1].len == 0 { self.ch[at + 1] = " "; }
        self.ch[at] = letter + "";
        self.sgr[at] = colour + "";
    }
    // text from (x, y) to the right; returns the column after it
    i64 text(self, i64 x, i64 y, String s, String colour) {
        i64 n = Utf8::count(s);
        i64 cx = x;
        i64 last = 0 - 1;
        for k = 0 < n; k++ {
            String c = Utf8::text_at(s, k);
            i64 cw = Utf8::text_width(c);
            if cw == 0 {
                if last >= 0 && last < self.w * self.h { self.ch[last] = self.ch[last] + c; }
                continue;
            }
            if cx >= 0 && cx < self.w && y >= 0 && y < self.h { last = y * self.w + cx; }
            else { last = 0 - 1; }
            if cw == 2 && (cx < 0 || cx + 1 >= self.w) { self.put(cx, y, " ", colour); self.put(cx + 1, y, " ", colour); }       // half of it would be off the screen: blanks
            else {
                self.put(cx, y, c, colour);
                if cw == 2 { self.put(cx + 1, y, "", colour); }
            }
            cx += cw;
        }
        return cx;
    }
    void fill(self, i64 x, i64 y, i64 bw, i64 bh, String letter, String colour) {
        for yy = y < y + bh; yy++ { for xx = x < x + bw; xx++ { self.put(xx, yy, letter, colour); } }
    }
    // a window of exactly bw x bh cells at (x, y) (bw 6 or more, bh 3 or more), drawn over what is there
    void window(self, i64 x, i64 y, i64 bw, i64 bh, String title, String body) {
        String style = self.look_style + "";
        String colour = self.look_colour + "";
        if bw < 6 { bw = 6; }
        if bh < 3 { bh = 3; }
        String[] c = Cli::box_chars(style);
        self.fill(x, y, bw, bh, " ", "");
        self.put(x, y, c[0], colour);
        self.put(x + bw - 1, y, c[1], colour);
        self.put(x, y + bh - 1, c[2], colour);
        self.put(x + bw - 1, y + bh - 1, c[3], colour);
        for i = 1 < bw - 1; i++ { self.put(x + i, y, c[4], colour); self.put(x + i, y + bh - 1, c[4], colour); }
        for j = 1 < bh - 1; j++ { self.put(x, y + j, c[5], colour); self.put(x + bw - 1, y + j, c[5], colour); }
        if title.len > 0 { self.text(x + 2, y, " " + Cli::clip(title, bw - 7) + " ", colour); }
        String[] lines = arr(8);
        String[] paras = body.split("\n");
        for p = 0 < paras.len; p++ {
            String[] ls = Cli::wrap(paras[p], bw - 4).split("\n");
            for l = 0 < ls.len; l++ { lines.push(ls[l] + ""); }
        }
        i64 room = bh - 2;
        for j = 0 < room; j++ {
            if j >= lines.len { break; }
            String t = lines[j] + "";
            if j == room - 1 && lines.len > room { t = lines[j] + " …"; }
            self.text(x + 2, y + 1 + j, Cli::clip(t, bw - 4), "");
        }
    }
    // the screen as text: a line for each row, colour codes (ESC [ n m) where the colour changes and a reset at the end of each line
    String render(self) {
        String o = "";
        String esc = "";
        esc.push((char)27);
        for y = 0 < self.h; y++ {
            String cur = "";
            for x = 0 < self.w; x++ {
                i64 at = y * self.w + x;
                if self.sgr[at] != cur {
                    if self.sgr[at].len == 0 { o.append(esc + "[0m"); } else { o.append(esc + "[0;" + self.sgr[at] + "m"); }
                    cur = self.sgr[at] + "";
                }
                o.append(self.ch[at]);
            }
            if cur.len > 0 { o.append(esc + "[0m"); }
            if y + 1 < self.h { o.push('\n'); }
        }
        return o;
    }
}
