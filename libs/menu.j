// menu 0.1.3 -- interactive menus for the terminal: a list to choose from (arrows, Enter, a number, Esc), a command palette (type to filter, fuzzy), a list of settings   #import <menu>   (license: MPL-2.0)
//   using Menu;   // the short form: then write the calls without Menu::   (the full form Menu::name(...) always works)
// with a mark to turn on and off (Space).   #import <menu>
// Items are a String of lines ("label" or "label<TAB>quiet words"); a question is answered by the number of the line (0 first) or -1 when the person leaves.
//   Menu::choose(title, items)                 the list; draws under the cursor, over itself; the picture is removed when it ends
//   Menu::palette(title, items)                the same with a line to type in: the list is the items that match, the best first
//   Menu::settings(title, items, marks)        marks: "1 0 1"; Space turns the mark of the line; returns the marks ("1 1 1") when Enter, "" when Esc
// Pure (tested without a screen): Menu::score(query, text)  Menu::filter(items, query)  Menu::render(...)  Menu::mark_line(label, on, chosen)
// Limits: needs a terminal in raw mode (Term::raw_on); with no terminal a question answers -1; lists of a few hundred lines (the whole list is drawn from the screen top).
#import <stdlib>
struct Menu {
    static String ascii() { return " !\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~"; }

    // the label of a line (before the tab)
    static String label_of(String line) {
        i64 t = line.find("\t");
        if t < 0 { return line; }
        return line.slice(0, t) + "";
    }

    static String quiet_of(String line) {
        i64 t = line.find("\t");
        if t < 0 { return ""; }
        return line.slice(t + 1, line.len) + "";
    }

    // how well the query fits the text: 0 does not fit; the letters must be in the text in the same order (any gaps); more for a start, for letters that follow each other
    // and for the start of a word; case does not matter
    static i64 score(String query, String text) {
        String q = query.lower() + "";
        String s = text.lower() + "";
        if q.len == 0 { return 1; }
        i64 at = 0;
        i64 total = 1;
        i64 prev = 0 - 2;
        for i in 0..q.len {
            bool found = false;
            while at < s.len {
                if s[at] == q[i] {
                    found = true;
                    if at == prev + 1 { total += 8; } else { total += 1; }
                    if at == 0 { total += 12; }
                    else if s[at - 1] == ' ' || s[at - 1] == '-' || s[at - 1] == '_' || s[at - 1] == '/' { total += 6; }
                    prev = at;
                    at += 1;
                    break;
                }
                at += 1;
            }
            if !found { return 0; }
        }
        return total;
    }

    // the numbers of the lines that fit the query, the best first (the same score keeps the order of the list): "3 0 5"
    static String filter(String items, String query) {
        String[] ls = items.split("\n");
        String out = "";
        i64 n = ls.len;
        i64[] sc = arr(n + 1);
        i64[] used = arr(n + 1);
        for i in 0..n { sc.push(Menu::score(query, Menu::label_of(ls[i] + "") + " " + Menu::quiet_of(ls[i] + ""))); used.push(0); }
        for round in 0..n {
            i64 best = 0 - 1;
            for i in 0..n {
                if used[i] == 0 && sc[i] > 0 {
                    if best < 0 || sc[i] > sc[best] { best = i; }
                }
            }
            if best < 0 { break; }
            used[best] = 1;
            if out.len > 0 { out = out + " "; }
            out = out + stg(best);
        }
        return out;
    }

    // "  [x] label" / "› [ ] label": the chosen line has the arrow
    static String mark_line(String label, bool on, bool chosen) {
        String m = "[ ] ";
        if on { m = "[x] "; }
        if chosen { return "› " + m + label; }
        return "  " + m + label;
    }

    // the lines of a list `h` high: the visible ones from `top`, the chosen one (`sel` is its place in `shown`) with the arrow; the quiet words after the label
    static String render(String items, String shown, i64 sel, i64 top, i64 h, i64 w) {
        String[] ls = items.split("\n");
        String[] ix = shown.trim().split(" ");
        i64 count = 0;
        if shown.trim().len > 0 { count = ix.len; }
        String out = "";
        for r in 0..h {
            i64 p = top + r;
            if p >= count { break; }
            i64 n = Menu::num(ix[p] + "");
            String lab = Menu::label_of(ls[n] + "");
            String q = Menu::quiet_of(ls[n] + "");
            String line = "  " + lab;
            if p == sel { line = "› " + lab; }
            if q.len > 0 { line = line + "   " + q; }
            line = Menu::cut(line, w);
            if out.len > 0 { out = out + "\n"; }
            out = out + line;
        }
        return out;
    }

    // the first `cols` letters of a text (a letter may be more than one byte: it is never cut in the middle)
    static String cut(String s, i64 cols) {
        i64 seen = 0;
        for i in 0..s.len {
            i64 b = s[i] & 255;
            if (b & 192) != 128 {
                if seen == cols { return s.slice(0, i) + ""; }
                seen += 1;
            }
        }
        return s;
    }

    static i64 num(String t) {
        switch Num::parse_int(t) {
            Result::Ok(v): { return v; }
            Result::Err(e): { return 0; }
        }
        return 0;
    }

    // ---- the keys: 1000 up, 1001 down, 1002 page up, 1003 page down, 1004 home, 1005 end, 13 Enter, 127 Backspace, 27 a lone Esc, -1 nothing yet
    static i64 key_wait(i64 ms) {
        char pfd[8];
        i64^ q = (i64^)@pfd;
        q[0] = 0 | (1 << 32);
        char ts[16];
        i64^ t = (i64^)@ts;
        t[0] = ms / 1000;
        t[1] = (ms % 1000) * 1000000;
        i64 r = Sys::ppoll(@pfd, 1, @ts);
        if r <= 0 { return 0 - 1; }
        char b[2];
        i64 n = Sys::read(0, @b, 1);
        if n <= 0 { return 0 - 2; }
        return b[0];
    }

    static i64 key(i64 ms) {
        i64 k = Menu::key_wait(ms);
        if k == 10 { return 13; }
        if k != 27 { return k; }
        i64 k2 = Menu::key_wait(40);
        if k2 < 0 { return 27; }
        if k2 != '[' && k2 != 'O' { return 27; }
        i64 k3 = Menu::key_wait(40);
        if k3 == 'A' { return 1000; }
        if k3 == 'B' { return 1001; }
        if k3 == 'H' { return 1004; }
        if k3 == 'F' { return 1005; }
        if k3 >= '0' && k3 <= '9' {
            i64 k4 = Menu::key_wait(40);
            if k3 == '5' && k4 == '~' { return 1002; }
            if k3 == '6' && k4 == '~' { return 1003; }
        }
        return 0 - 1;
    }

    // one run of any of the three menus. kind: 0 list, 1 palette, 2 settings. Returns the answer (see the head of the file); `marks` is changed for settings
    static i64 run(String title, String items, i64 kind, i64[] marks) {
        String[] ls = items.split("\n");
        i64 rows = Term::rows();
        i64 cols = Term::cols();
        i64 h = rows - 4;
        if h > 12 { h = 12; }
        if h < 3 { h = 3; }
        String query = "";
        i64 sel = 0;
        i64 top = 0;
        i64 drawn = 0;
        i64 answer = 0 - 1;
        if !Term::raw_on() { return 0 - 1; }
        jout << "\x1b[?25l";
        while true {
            String shown = Menu::filter(items, query);
            String[] ix = shown.trim().split(" ");
            i64 count = 0;
            if shown.trim().len > 0 { count = ix.len; }
            if sel >= count { sel = count - 1; }
            if sel < 0 { sel = 0; }
            if sel < top { top = sel; }
            if sel >= top + h { top = sel - h + 1; }
            if drawn > 0 { jout << "\x1b[" << stg(drawn) << "A\r\x1b[J"; }
            jout << Menu::cut(title, cols - 1) << "\n";
            i64 lines = 1;
            if kind == 1 { jout << Menu::cut("> " + query, cols - 1) << "\n"; lines += 1; }
            String body = "";
            if kind == 2 {
                for r in 0..h {
                    i64 p = top + r;
                    if p >= count { break; }
                    i64 n = Menu::num(ix[p] + "");
                    body = body + Menu::mark_line(Menu::label_of(ls[n] + ""), marks[n] == 1, p == sel) + "\n";
                    lines += 1;
                }
                jout << body;
            } else {
                String r = Menu::render(items, shown, sel, top, h, cols);
                if r.len > 0 { jout << r << "\n"; lines += r.split("\n").len; }
                else { jout << "  (nothing fits)\n"; lines += 1; }
            }
            String help = "Up/Down  Enter choose  Esc leave";
            if kind == 1 { help = "type to find  Up/Down  Enter choose  Esc leave"; }
            if kind == 2 { help = "Up/Down  Space turns on/off  Enter keep  Esc leave"; }
            jout << Menu::cut(help, cols - 1) << "\n";
            lines += 1;
            drawn = lines;
            i64 k = Menu::key(60000);
            if k == 27 { answer = 0 - 1; break; }
            if k == 1000 { sel -= 1; }
            else if k == 1001 { sel += 1; }
            else if k == 1002 { sel -= h; if sel < 0 { sel = 0; } }
            else if k == 1003 { sel += h; }
            else if k == 1004 { sel = 0; }
            else if k == 1005 { sel = count - 1; }
            else if k == 13 {
                if count > 0 { answer = Menu::num(ix[sel] + ""); } else { answer = 0 - 1; }
                if kind == 2 { answer = 0; }
                break;
            }
            else if kind == 2 && k == ' ' {
                if count > 0 { i64 n = Menu::num(ix[sel] + ""); if marks[n] == 1 { marks[n] = 0; } else { marks[n] = 1; } }
            }
            else if kind == 1 {
                if k == 127 || k == 8 { if query.len > 0 { query = query.slice(0, query.len - 1) + ""; sel = 0; top = 0; } }
                else if k >= 32 && k < 127 { query = query + Menu::ascii().slice(k - 32, k - 31); sel = 0; top = 0; }
            }
            else if kind == 0 && k >= '1' && k <= '9' && (k - '1') < count { answer = Menu::num(ix[k - '1'] + ""); break; }
            else if kind == 0 && k == 'q' { answer = 0 - 1; break; }
        }
        if drawn > 0 { jout << "\x1b[" << stg(drawn) << "A\r\x1b[J"; }
        jout << "\x1b[?25h";
        Term::raw_off();
        return answer;
    }

    static i64 choose(String title, String items) { i64[] m = arr(1); return Menu::run(title, items, 0, m); }
    static i64 palette(String title, String items) { i64[] m = arr(1); return Menu::run(title, items, 1, m); }

    static String settings(String title, String items, String marks) {
        i64 n = items.split("\n").len;
        i64[] m = arr(n + 1);
        String[] w = marks.trim().split(" ");
        for i in 0..n {
            String one = "0";
            if i < w.len { one = w[i] + ""; }
            if one == "1" { m.push(1); } else { m.push(0); }
        }
        i64 r = Menu::run(title, items, 2, m);
        if r < 0 { return ""; }
        String out = "";
        for i in 0..n { if i > 0 { out = out + " "; } out = out + stg(m[i]); }
        return out;
    }
}
