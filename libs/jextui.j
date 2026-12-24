// jextui 0.1.0 -- a terminal user interface: labels, buttons, check boxes, input lines, lists and progress bars in windows, with a focus that moves by the keys; drawn on a cell screen (<cli> CliScreen), so a program, a test and a picture all see the same text.   #import <jextui>   (license: MPL-2.0)
//   using Jextui;   // the short form: then write the calls without Jextui::   (the full form Jextui::name(...) always works)
//   Jextui t = Jextui::make(50, 12);
//   t.window(0, 0, 50, 12, "Settings");                                  // a frame with a title behind the widgets
//   t.label("l1", 2, 2, "Name");   t.input("name", 8, 2, 20, "Ann");      // id, place, ... ; an id is how you find the widget again
//   t.check("dark", 2, 4, "dark theme", false);   t.list("files", 2, 6, 20, 4, "a.txt\nb.txt\nc.txt");   t.progress("p", 26, 6, 20, 40);
//   t.button("ok", 30, 10, "OK");
//   String ev = t.key(Jextui::TAB());                                     // a key goes in; what happened comes out: "" nothing, "button:ok", "check:dark:1", "input:name:Anna", "list:files:1" (the line chosen with Enter is "pick:files:1")
//   jout << t.render();                                                  // the screen as text with colour codes: the widget that has the focus is shown reversed
//   t.text("name")   t.checked("dark")   t.selected("files")   t.set_progress("p", 80)   t.focus_on("ok")       // read and change a widget by its id
// Keys are numbers: a letter is its code, Jextui::TAB() 9, ENTER() 13, ESC() 27, BACKSPACE() 127, UP() 1114112 (0x110000) and the next numbers: DOWN, PGUP, PGDN, HOME, END, LEFT, RIGHT, SHIFT_TAB, DELETE: above the last letter of Unicode, so no key of a letter is mistaken for them.
// Jextui::decode("\x1b[A") turns the bytes that a terminal sends into one key number; Jextui::read(ms) reads one key from the real terminal (Term::raw_on first; -1 when none came). The library keeps no loop: you call key() for each key.
// Tab and Shift-Tab move the focus over the widgets that can have it (button, check box, input, list); Space or Enter presses a button or turns a check box; an input takes letters, Backspace, Delete, Left, Right, Home and End; a list moves with Up, Down, PgUp, PgDn, Home, End and Enter picks.
#import <stdlib>
#import <cli>

struct Jextui {
    CliScreen scr;
    i64 w;
    i64 h;
    String[] kind;             // "window" "label" "button" "check" "input" "list" "progress"
    String[] id;
    i64[] x;
    i64[] y;
    i64[] ww;
    i64[] hh;
    String[] txt;              // the label, the caption, the text of an input, the items of a list ("\n" between), the title of a window
    i64[] val;                 // check: 0 / 1; input: the place of the cursor; list: the line that is selected; progress: percent
    i64[] top;                 // list: the first line shown
    i64 focus;                 // the number of the widget that has the focus, -1 none
    bool made;

    static i64 TAB() { return 9; }
    static i64 ENTER() { return 13; }
    static i64 ESC() { return 27; }
    static i64 BACKSPACE() { return 127; }
    static i64 UP() { return 1114112; }
    static i64 DOWN() { return 1114113; }
    static i64 PGUP() { return 1114114; }
    static i64 PGDN() { return 1114115; }
    static i64 HOME() { return 1114116; }
    static i64 END() { return 1114117; }
    static i64 LEFT() { return 1114118; }
    static i64 RIGHT() { return 1114119; }
    static i64 SHIFT_TAB() { return 1114120; }
    static i64 DELETE() { return 1114121; }

    static Jextui make(i64 w, i64 h) {
        Jextui t;
        t.scr = CliScreen::make(w, h);
        t.w = w; t.h = h;
        t.kind = arr(8); t.id = arr(8); t.x = arr(8); t.y = arr(8); t.ww = arr(8); t.hh = arr(8); t.txt = arr(8); t.val = arr(8); t.top = arr(8);
        t.focus = 0 - 1;
        t.made = true;
        return t;
    }
    void free(self) {
        if !self.made { return; }
        self.made = false;
        self.scr.free();
        for i = 0 < self.kind.len; i++ { self.kind[i].free(); self.id[i].free(); self.txt[i].free(); }
        self.kind.free(); self.id.free(); self.x.free(); self.y.free(); self.ww.free(); self.hh.free(); self.txt.free(); self.val.free(); self.top.free();
    }
    i64 add(self, String kind, String id, i64 x, i64 y, i64 w, i64 h, String text, i64 val) {
        self.kind.push(kind + ""); self.id.push(id + ""); self.x.push(x); self.y.push(y); self.ww.push(w); self.hh.push(h); self.txt.push(text + ""); self.val.push(val); self.top.push(0);
        i64 n = self.kind.len - 1;
        if self.focus < 0 && self.can_focus(n) { self.focus = n; }
        return n;
    }
    void window(self, i64 x, i64 y, i64 w, i64 h, String title) { self.add("window", "", x, y, w, h, title, 0); }
    void label(self, String id, i64 x, i64 y, String text) { self.add("label", id, x, y, Cli::width(text), 1, text, 0); }
    void button(self, String id, i64 x, i64 y, String text) { self.add("button", id, x, y, Cli::width(text) + 4, 1, text, 0); }
    void check(self, String id, i64 x, i64 y, String text, bool on) { i64 v = 0; if on { v = 1; } self.add("check", id, x, y, Cli::width(text) + 4, 1, text, v); }
    void input(self, String id, i64 x, i64 y, i64 w, String text) { self.add("input", id, x, y, w, 1, text, Utf8::count(text)); }
    void list(self, String id, i64 x, i64 y, i64 w, i64 h, String items) { self.add("list", id, x, y, w, h, items, 0); }
    void progress(self, String id, i64 x, i64 y, i64 w, i64 percent) { self.add("progress", id, x, y, w, 1, "", percent); }

    bool can_focus(self, i64 n) { String k = self.kind[n] + ""; return k == "button" || k == "check" || k == "input" || k == "list"; }
    i64 find(self, String id) { for i = 0 < self.id.len; i++ { if self.id[i] == id && self.id[i].len > 0 { return i; } } return 0 - 1; }
    String text(self, String id) { i64 i = self.find(id); if i < 0 { return ""; } return self.txt[i] + ""; }
    bool checked(self, String id) { i64 i = self.find(id); if i < 0 { return false; } return self.val[i] == 1; }
    i64 selected(self, String id) { i64 i = self.find(id); if i < 0 { return 0 - 1; } return self.val[i]; }
    void set_progress(self, String id, i64 percent) { i64 i = self.find(id); if i >= 0 { if percent < 0 { percent = 0; } if percent > 100 { percent = 100; } self.val[i] = percent; } }
    void set_text(self, String id, String text) { i64 i = self.find(id); if i >= 0 { self.txt[i] = text + ""; if self.kind[i] == "input" { self.val[i] = Utf8::count(text); } } }
    void focus_on(self, String id) { i64 i = self.find(id); if i >= 0 && self.can_focus(i) { self.focus = i; } }
    String focused(self) { if self.focus < 0 { return ""; } return self.id[self.focus] + ""; }

    void move_focus(self, i64 dir) {
        i64 n = self.kind.len;
        if n == 0 { return; }
        i64 at = self.focus;
        for step = 0 < n; step++ {
            at = (at + dir + n) % n;
            if self.can_focus(at) { self.focus = at; return; }
        }
    }
    i64 line_count(self, i64 i) { return self.txt[i].split("\n").len; }

    // one key; the event it makes (or "")
    String key(self, i64 k) {
        if k == 9 { self.move_focus(1); return ""; }
        if k == 1114120 { self.move_focus(0 - 1); return ""; }
        if self.focus < 0 { return ""; }
        i64 f = self.focus;
        String kd = self.kind[f] + "";
        String name = self.id[f] + "";
        if kd == "button" {
            if k == 13 || k == 10 || k == 32 { return "button:" + name; }
            return "";
        }
        if kd == "check" {
            if k == 13 || k == 10 || k == 32 {
                if self.val[f] == 1 { self.val[f] = 0; } else { self.val[f] = 1; }
                return "check:" + name + ":" + stg(self.val[f]);
            }
            return "";
        }
        if kd == "list" {
            i64 n = self.line_count(f);
            i64 old = self.val[f];
            if k == 1114112 && self.val[f] > 0 { self.val[f] -= 1; }
            if k == 1114113 && self.val[f] < n - 1 { self.val[f] += 1; }
            if k == 1114114 { self.val[f] -= self.hh[f]; if self.val[f] < 0 { self.val[f] = 0; } }
            if k == 1114115 { self.val[f] += self.hh[f]; if self.val[f] > n - 1 { self.val[f] = n - 1; } }
            if k == 1114116 { self.val[f] = 0; }
            if k == 1114117 { self.val[f] = n - 1; }
            if self.val[f] < self.top[f] { self.top[f] = self.val[f]; }
            if self.val[f] >= self.top[f] + self.hh[f] { self.top[f] = self.val[f] - self.hh[f] + 1; }
            if k == 13 || k == 10 { return "pick:" + name + ":" + stg(self.val[f]); }
            if self.val[f] != old { return "list:" + name + ":" + stg(self.val[f]); }
            return "";
        }
        if kd == "input" {
            String s = self.txt[f] + "";
            i64 n = Utf8::count(s);
            i64 c = self.val[f];
            bool changed = false;
            if k == 1114118 && c > 0 { c -= 1; }
            else if k == 1114119 && c < n { c += 1; }
            else if k == 1114116 { c = 0; }
            else if k == 1114117 { c = n; }
            else if k == 127 || k == 8 {
                if c > 0 { s = Utf8::slice(s, 0, c - 1) + Utf8::slice(s, c, n); c -= 1; changed = true; }
            }
            else if k == 1114121 {
                if c < n { s = Utf8::slice(s, 0, c) + Utf8::slice(s, c + 1, n); changed = true; }
            }
            else if k >= 32 && k != 127 && k < 1114112 {
                s = Utf8::slice(s, 0, c) + Utf8::encode(k) + Utf8::slice(s, c, n);
                c += 1;
                changed = true;
            }
            self.val[f] = c;
            if changed { self.txt[f] = s; return "input:" + name + ":" + s; }
            return "";
        }
        return "";
    }

    // the bytes of one key press as a terminal sends them to a key number: a letter is itself, "\x1b[A" is UP() ..., -1 when they are not understood
    static i64 decode(String bytes) {
        if bytes.len == 0 { return 0 - 1; }
        i64 b0 = bytes[0] & 255;
        if b0 != 27 { if bytes.len == 1 { return b0; } return Utf8::at(bytes, 0); }
        if bytes.len == 1 { return 27; }
        if bytes.len == 3 && (bytes[1] == '[' || bytes[1] == 'O') {
            i64 c = bytes[2] & 255;
            if c == 'A' { return 1114112; }
            if c == 'B' { return 1114113; }
            if c == 'C' { return 1114119; }
            if c == 'D' { return 1114118; }
            if c == 'H' { return 1114116; }
            if c == 'F' { return 1114117; }
            if c == 'Z' { return 1114120; }
        }
        if bytes.len == 4 && bytes[1] == '[' && bytes[3] == '~' {
            i64 c = bytes[2] & 255;
            if c == '5' { return 1114114; }
            if c == '6' { return 1114115; }
            if c == '1' || c == '7' { return 1114116; }
            if c == '4' || c == '8' { return 1114117; }
            if c == '3' { return 1114121; }
        }
        return 0 - 1;
    }
    // one key from the real terminal (call Term::raw_on() first); waits at most `ms`; -1 when none came or it is not understood
    static i64 read(i64 ms) {
        i64 k = Term::key(ms);
        if k < 0 { return 0 - 1; }
        if k != 27 { return k; }
        String s = "";
        s.push((char)27);
        for i = 0 < 5; i++ {
            i64 n = Term::key(30);
            if n < 0 { break; }
            s.push((char)n);
            if n != '[' && n != 'O' && !(n >= '0' && n <= '9') && n != ';' { break; }
        }
        return Jextui::decode(s);
    }

    // the screen as text: windows, then the widgets; the widget with the focus is reversed (ESC [ 7 m)
    String render(self) {
        self.scr.fill(0, 0, self.w, self.h, " ", "");
        for i = 0 < self.kind.len; i++ {
            String k = self.kind[i] + "";
            String look = "";
            if i == self.focus { look = "7"; }
            if k == "window" { self.scr.look("round", ""); self.scr.window(self.x[i], self.y[i], self.ww[i], self.hh[i], self.txt[i] + "", ""); }
            if k == "label" { self.scr.text(self.x[i], self.y[i], self.txt[i] + "", ""); }
            if k == "button" { self.scr.text(self.x[i], self.y[i], "[ " + self.txt[i] + " ]", look); }
            if k == "check" {
                String mark = "[ ] ";
                if self.val[i] == 1 { mark = "[x] "; }
                self.scr.text(self.x[i], self.y[i], mark + self.txt[i], look);
            }
            if k == "input" {
                String s = Cli::pad(self.txt[i] + "", self.ww[i]);
                self.scr.text(self.x[i], self.y[i], s, look);
                if i == self.focus { String under = Utf8::text_at(s, self.val[i]); if self.val[i] < Utf8::count(s) { self.scr.text(self.x[i] + Cli::width(Utf8::slice(s, 0, self.val[i])), self.y[i], under, "4;7"); } }
                else { self.scr.text(self.x[i], self.y[i], s, "4"); }
            }
            if k == "list" {
                String[] items = self.txt[i].split("\n");
                for r = 0 < self.hh[i]; r++ {
                    i64 at = self.top[i] + r;
                    if at >= items.len { break; }
                    String mark = "  ";
                    String lk = "";
                    if at == self.val[i] { mark = "> "; if i == self.focus { lk = "7"; } }
                    self.scr.text(self.x[i], self.y[i] + r, Cli::pad(mark + items[at], self.ww[i]), lk);
                }
            }
            if k == "progress" {
                i64 inner = self.ww[i] - 2;
                if inner < 1 { inner = 1; }
                i64 fillw = inner * self.val[i] / 100;
                String bar = "[";
                for q = 0 < inner; q++ { if q < fillw { bar.append("#"); } else { bar.append("."); } }
                bar.append("]");
                self.scr.text(self.x[i], self.y[i], bar, "");
            }
        }
        return self.scr.render();
    }
}
