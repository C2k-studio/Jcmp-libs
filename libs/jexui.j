// jexui 0.3.0 -- the widget toolkit (the library part: the owner named it 2026-12-23, plan: orders/simu-plans/plan-simugui.md): a tree of widgets as data, a layout of rows and columns with fixed sizes and weights, focus with a tab order, the mouse and the keys routed to the widgets, a theme, and drawing on any Canvas2d (SoftCanvas, GlCanvas, TermCanvas ...). It runs with no display: tests and pictures use a SoftCanvas.   #import <jexui>   (license: MPL-2.0)
//   using Jexui;   // the short form: then write the calls without Jexui::   (the full form Jexui::name(...) always works)
//   Jexui u = Jexui::make();                                   // the root (node 0) is a column
//   i64 bar = u.row(0, "bar", 4, 8);                           // a row inside node 0: id, padding, gap between its children
//   i64 ok = u.button(bar, "ok", "OK");   u.label(bar, "msg", "ready");   u.spacer(bar, 1);   u.check(bar, "dark", "dark", false);     // children: (parent, id, text ...); spacer(parent, weight) takes the room that is left
//   u.textbox(0, "name", "Ann");   u.progress(0, "p", 40);   u.set_weight(u.find("name"), 1);   u.set_size(ok, 80, 0);                     // set_weight: share of the free room; set_size: a fixed width / height (0: from the content)
//   u.layout(320, 200);                                         // fills the place of every node: u.x(i) u.y(i) u.w(i) u.h(i)   (whole numbers, dots of the surface)
//   String ev = u.mouse(1, 30, 10);   ev = u.mouse(3, 30, 10);   // 1 down, 2 move, 3 up: "click:ok", "check:dark:1", "focus:name" or ""
//   ev = u.key(Jextui::TAB()) ...  u.key(97)                    // keys go to the widget that has the focus: Tab moves it (a text box takes letters, Backspace, Left, Right, Home, End)
//   u.draw(@canvas);                                            // the whole picture on any Canvas2d^;  u.text("name")  u.checked("dark")  u.focused()  u.set_text(id, s)  u.set_progress(id, p)
// The layout rules (so that a test can compute them by hand): a box has padding p and gap g; its children are placed one after the other along its main axis (a row: left to right, a column: top to bottom), each at its fixed size
// or its natural size; the room that is left (the size of the box minus 2p, the gaps and the sizes) is shared among the children with a weight, in proportion to the weights (the last one takes what is left of the division); a child is
// as wide (in a column) or as high (in a row) as the inside of the box unless it has a fixed size there. Natural sizes: a letter is 8 x 16 dots; a label is its text; a button its text + 16 wide and 24 high; a check box 24 + its text;
// a text box 120 x 24; a progress bar 100 x 12; a spacer 0 x 0; a box is the sum of its children along its axis and the biggest across, plus 2p. A node outside its parent is cut to the room that is left (never a negative size).
// Keys: this library uses its own numbers for the special keys: the ones of <jextui> (Jextui::TAB() ...), copied here as Jexui::TAB() ... so that no other library is needed.
#import <stdlib>
#import <utf8>
#import <canvas2d>

struct Jexui {
    String[] kind;             // "col" "row" "label" "button" "check" "textbox" "progress" "spacer"
    String[] id;
    String[] txt;
    i64[] parent;
    i64[] fw;                  // fixed width, 0: from the content
    i64[] fh;
    i64[] weight;
    i64[] pad;                 // boxes: padding and gap
    i64[] gap;
    i64[] val;                 // check: 0 / 1; textbox: the place of the cursor; progress: percent
    i64[] hid;                 // 1: hidden (not laid out, not drawn, no input)
    i64[] top;                 // textview / list: the first line shown
    i64[] px;                  // the place after layout()
    i64[] py;
    i64[] pw;
    i64[] ph;
    i64 focus;
    i64 pressed;               // the button or check box under the finger, -1 none
    i64 cw;                    // the size of a letter
    i64 ch;
    // the theme: colours 0xAARRGGBB
    i64 c_bg;
    i64 c_panel;
    i64 c_text;
    i64 c_accent;
    i64 c_focus;
    bool made;

    static i64 TAB() { return 9; }
    static i64 ENTER() { return 13; }
    static i64 BACKSPACE() { return 127; }
    static i64 UP() { return 1114112; }
    static i64 DOWN() { return 1114113; }
    static i64 LEFT() { return 1114118; }
    static i64 RIGHT() { return 1114119; }
    static i64 HOME() { return 1114116; }
    static i64 END() { return 1114117; }
    static i64 SHIFT_TAB() { return 1114120; }

    static Jexui make() {
        Jexui u;
        u.kind = arr(16); u.id = arr(16); u.txt = arr(16); u.parent = arr(16); u.fw = arr(16); u.fh = arr(16); u.weight = arr(16); u.pad = arr(16); u.gap = arr(16); u.val = arr(16);
        u.hid = arr(16); u.top = arr(16); u.px = arr(16); u.py = arr(16); u.pw = arr(16); u.ph = arr(16);
        u.focus = 0 - 1; u.pressed = 0 - 1; u.cw = 8; u.ch = 16;
        u.c_bg = 0xFF202830; u.c_panel = 0xFF38444E; u.c_text = 0xFFE8EEF2; u.c_accent = 0xFF3C8CDC; u.c_focus = 0xFFFFC83C;
        u.made = true;
        u.add("col", 0 - 1, "root", "", 0);
        return u;
    }
    void free(self) {
        if !self.made { return; }
        self.made = false;
        for i = 0 < self.kind.len; i++ { self.kind[i].free(); self.id[i].free(); self.txt[i].free(); }
        self.kind.free(); self.id.free(); self.txt.free(); self.parent.free(); self.fw.free(); self.fh.free(); self.weight.free(); self.pad.free(); self.gap.free(); self.val.free(); self.hid.free(); self.top.free(); self.px.free(); self.py.free(); self.pw.free(); self.ph.free();
    }
    i64 add(self, String kind, i64 parent, String id, String text, i64 val) {
        self.kind.push(kind + ""); self.id.push(id + ""); self.txt.push(text + ""); self.parent.push(parent); self.fw.push(0); self.fh.push(0); self.weight.push(0); self.pad.push(0); self.gap.push(0); self.val.push(val); self.hid.push(0); self.top.push(0);
        self.px.push(0); self.py.push(0); self.pw.push(0); self.ph.push(0);
        i64 n = self.kind.len - 1;
        if self.focus < 0 && self.can_focus(n) { self.focus = n; }
        return n;
    }
    i64 col(self, i64 parent, String id, i64 pad, i64 gap) { i64 n = self.add("col", parent, id, "", 0); self.pad[n] = pad; self.gap[n] = gap; return n; }
    i64 row(self, i64 parent, String id, i64 pad, i64 gap) { i64 n = self.add("row", parent, id, "", 0); self.pad[n] = pad; self.gap[n] = gap; return n; }
    i64 label(self, i64 parent, String id, String text) { return self.add("label", parent, id, text, 0); }
    i64 button(self, i64 parent, String id, String text) { return self.add("button", parent, id, text, 0); }
    i64 check(self, i64 parent, String id, String text, bool on) { i64 v = 0; if on { v = 1; } return self.add("check", parent, id, text, v); }
    i64 textbox(self, i64 parent, String id, String text) { return self.add("textbox", parent, id, text, Utf8::count(text)); }
    i64 progress(self, i64 parent, String id, i64 percent) { return self.add("progress", parent, id, "", percent); }
    i64 spacer(self, i64 parent, i64 weight) { i64 n = self.add("spacer", parent, "", "", 0); self.weight[n] = weight; return n; }
    void set_weight(self, i64 n, i64 weight) { if n >= 0 && n < self.kind.len { self.weight[n] = weight; } }
    void set_size(self, i64 n, i64 w, i64 h) { if n >= 0 && n < self.kind.len { self.fw[n] = w; self.fh[n] = h; } }
    i64 find(self, String id) { if id.len == 0 { return 0 - 1; } for i = 0 < self.id.len; i++ { if self.id[i] == id { return i; } } return 0 - 1; }
    bool can_focus(self, i64 n) { String k = self.kind[n] + ""; if self.hid[n] == 1 { return false; } return k == "button" || k == "check" || k == "textbox" || k == "textview" || k == "list" || k == "table" || k == "tabs"; }
    bool kid(self, i64 c, i64 n) { return self.parent[c] == n && self.hid[c] == 0; }
    void set_hidden(self, String id, bool hidden) { i64 n = self.find(id); if n >= 0 { self.hid[n] = 0; if hidden { self.hid[n] = 1; } if hidden && self.focus == n { self.move_focus(1); } } }
    i64 textview(self, i64 parent, String id, String text) { return self.add("textview", parent, id, text, 0); }
    i64 list(self, i64 parent, String id, String items) { return self.add("list", parent, id, items, 0); }
    // a table: the first line is the header; cells are separated by |; the selected data row is val
    i64 table(self, i64 parent, String id, String rows) { return self.add("table", parent, id, rows, 0); }
    // the width of each column: the widest cell of the column + 16
    i64[] col_widths(self, i64 n) {
        String[] ls = self.txt[n].split("\n");
        i64[] ws = arr(8);
        for r = 0 < ls.len; r++ {
            String[] cs = ls[r].split("|");
            for c = 0 < cs.len; c++ {
                i64 w = self.text_w(cs[c]) + 16;
                if c >= ws.len { ws.push(w); } else if w > ws[c] { ws[c] = w; }
            }
        }
        return ws;
    }
    i64 tabs(self, i64 parent, String id, String names) { return self.add("tabs", parent, id, names, 0); }
    i64 lines(self, i64 n) { i64 c = self.txt[n].split("\n").len; if self.kind[n] == "table" { c -= 1; } return c; }
    i64 selected(self, String id) { i64 n = self.find(id); if n < 0 { return 0 - 1; } return self.val[n]; }
    i64 rows_shown(self, i64 n) { i64 r = (self.ph[n] - 4) / self.ch; if self.kind[n] == "table" { r -= 1; } if r < 1 { r = 1; } return r; }
    bool is_box(self, i64 n) { String k = self.kind[n] + ""; return k == "col" || k == "row"; }
    i64 x(self, i64 n) { return self.px[n]; }
    i64 y(self, i64 n) { return self.py[n]; }
    i64 w(self, i64 n) { return self.pw[n]; }
    i64 h(self, i64 n) { return self.ph[n]; }
    String text(self, String id) { i64 n = self.find(id); if n < 0 { return ""; } return self.txt[n] + ""; }
    bool checked(self, String id) { i64 n = self.find(id); if n < 0 { return false; } return self.val[n] == 1; }
    String focused(self) { if self.focus < 0 { return ""; } return self.id[self.focus] + ""; }
    void set_text(self, String id, String s) { i64 n = self.find(id); if n >= 0 { self.txt[n] = s + ""; if self.kind[n] == "textbox" { self.val[n] = Utf8::count(s); } } }
    void set_progress(self, String id, i64 p) { i64 n = self.find(id); if n >= 0 { if p < 0 { p = 0; } if p > 100 { p = 100; } self.val[n] = p; } }
    void focus_on(self, String id) { i64 n = self.find(id); if n >= 0 && self.can_focus(n) { self.focus = n; } }

    // ---- layout
    i64 text_w(self, String s) { return Utf8::text_width(s) * self.cw; }
    // the natural width (axis 0) or height (axis 1) of a node, boxes from their children
    i64 natural(self, i64 n, i64 axis) {
        String k = self.kind[n] + "";
        if axis == 0 && self.fw[n] > 0 { return self.fw[n]; }
        if axis == 1 && self.fh[n] > 0 { return self.fh[n]; }
        if k == "label" { if axis == 0 { return self.text_w(self.txt[n] + ""); } return self.ch; }
        if k == "button" { if axis == 0 { return self.text_w(self.txt[n] + "") + 16; } return self.ch + 8; }
        if k == "check" { if axis == 0 { return 24 + self.text_w(self.txt[n] + ""); } return self.ch + 8; }
        if k == "textbox" { if axis == 0 { return 120; } return 24; }
        if k == "progress" { if axis == 0 { return 100; } return 12; }
        if k == "textview" || k == "list" || k == "table" { if axis == 0 { return 200; } return 100; }
        if k == "tabs" { if axis == 0 { return 200; } return 24; }
        if k == "spacer" { return 0; }
        // a box
        bool horizontal = k == "row";
        i64 main = 0;
        i64 cross = 0;
        i64 count = 0;
        for c = 0 < self.kind.len; c++ {
            if !self.kid(c, n) { continue; }
            i64 cw0 = self.natural(c, 0);
            i64 ch0 = self.natural(c, 1);
            if horizontal { main += cw0; if ch0 > cross { cross = ch0; } } else { main += ch0; if cw0 > cross { cross = cw0; } }
            count += 1;
        }
        if count > 1 { main += (count - 1) * self.gap[n]; }
        i64 total = 2 * self.pad[n];
        if (axis == 0) == horizontal { return main + total; }
        return cross + total;
    }
    void place(self, i64 n, i64 x, i64 y, i64 w, i64 h) {
        if w < 0 { w = 0; }
        if h < 0 { h = 0; }
        self.px[n] = x; self.py[n] = y; self.pw[n] = w; self.ph[n] = h;
        if !self.is_box(n) { return; }
        bool horizontal = self.kind[n] == "row";
        i64 p = self.pad[n];
        i64 ix = x + p;
        i64 iy = y + p;
        i64 iw = w - 2 * p;
        i64 ih = h - 2 * p;
        if iw < 0 { iw = 0; }
        if ih < 0 { ih = 0; }
        i64 main_room = ih;
        i64 cross_room = iw;
        if horizontal { main_room = iw; cross_room = ih; }
        i64 count = 0;
        i64 used = 0;
        i64 wsum = 0;
        for c = 0 < self.kind.len; c++ {
            if !self.kid(c, n) { continue; }
            count += 1;
            if self.weight[c] > 0 { wsum += self.weight[c]; }
            else { if horizontal { used += self.natural(c, 0); } else { used += self.natural(c, 1); } }
        }
        i64 left = main_room - used - (count - 1) * self.gap[n];
        if count == 0 { left = 0; }
        if left < 0 { left = 0; }
        i64 pos = 0;
        i64 shared = 0;
        i64 seen_weight = 0;
        for c = 0 < self.kind.len; c++ {
            if !self.kid(c, n) { continue; }
            i64 size = 0;
            if self.weight[c] > 0 {
                seen_weight += self.weight[c];
                if seen_weight == wsum { size = left - shared; } else { size = left * self.weight[c] / wsum; shared += size; }
            } else {
                if horizontal { size = self.natural(c, 0); } else { size = self.natural(c, 1); }
            }
            i64 cross = cross_room;
            if horizontal { if self.fh[c] > 0 { cross = self.fh[c]; } } else { if self.fw[c] > 0 { cross = self.fw[c]; } }
            if size > main_room - pos { size = main_room - pos; }
            if cross > cross_room { cross = cross_room; }
            if horizontal { self.place(c, ix + pos, iy, size, cross); } else { self.place(c, ix, iy + pos, cross, size); }
            pos += size + self.gap[n];
        }
    }
    void layout(self, i64 w, i64 h) { self.place(0, 0, 0, w, h); }

    // ---- events
    // the deepest widget under a point, -1 for none (boxes are not hit, only widgets)
    i64 hit(self, i64 mx, i64 my) {
        i64 best = 0 - 1;
        for i = 0 < self.kind.len; i++ {
            if self.is_box(i) || self.kind[i] == "spacer" || self.hid[i] == 1 { continue; }
            if mx >= self.px[i] && mx < self.px[i] + self.pw[i] && my >= self.py[i] && my < self.py[i] + self.ph[i] { best = i; }
        }
        return best;
    }
    // action 1 down, 2 move, 3 up: "click:id" (a button released over the button it went down on), "check:id:0|1", "focus:id" (a text box), or ""
    String mouse(self, i64 action, i64 mx, i64 my) {
        i64 n = self.hit(mx, my);
        if action == 1 {
            self.pressed = 0 - 1;
            if n >= 0 && self.can_focus(n) && (self.kind[n] == "list" || self.kind[n] == "table") { self.focus = n; i64 hd = 0; if self.kind[n] == "table" { hd = 1; } i64 r = self.top[n] + (my - self.py[n] - 2) / self.ch - hd; if r >= 0 && r < self.lines(n) { self.val[n] = r; return "select:" + self.id[n] + ":" + stg(r); } return ""; }
            if n >= 0 && self.can_focus(n) && self.kind[n] == "tabs" { self.focus = n; i64 t = self.tab_at(n, mx); if t >= 0 { self.val[n] = t; return "tab:" + self.id[n] + ":" + stg(t); } return ""; }
            if n >= 0 && self.can_focus(n) { self.focus = n; self.pressed = n; if self.kind[n] == "textbox" { self.val[n] = self.cursor_at(n, mx); return "focus:" + self.id[n]; } }
            return "";
        }
        if action == 3 {
            i64 p = self.pressed;
            self.pressed = 0 - 1;
            if p >= 0 && p == n {
                if self.kind[p] == "button" { return "click:" + self.id[p]; }
                if self.kind[p] == "check" { if self.val[p] == 1 { self.val[p] = 0; } else { self.val[p] = 1; } return "check:" + self.id[p] + ":" + stg(self.val[p]); }
            }
        }
        return "";
    }
    // the tab under x: each tab is its name + 16 wide, side by side
    i64 tab_at(self, i64 n, i64 mx) {
        String[] names = self.txt[n].split("|");
        i64 x = self.px[n];
        for i = 0 < names.len; i++ { i64 w = self.text_w(names[i]) + 16; if mx >= x && mx < x + w { return i; } x += w; }
        return 0 - 1;
    }
    // the place of the cursor in a text box for a click at mx
    i64 cursor_at(self, i64 n, i64 mx) {
        i64 c = (mx - self.px[n] - 4 + self.cw / 2) / self.cw;
        i64 len = Utf8::count(self.txt[n] + "");
        if c < 0 { c = 0; }
        if c > len { c = len; }
        return c;
    }
    void move_focus(self, i64 dir) {
        i64 n = self.kind.len;
        i64 at = self.focus;
        if at < 0 { at = 0; }
        for step = 0 < n; step++ {
            at = (at + dir + n) % n;
            if self.can_focus(at) { self.focus = at; return; }
        }
    }
    String key(self, i64 k) {
        if k == 9 { self.move_focus(1); return ""; }
        if k == 1114120 { self.move_focus(0 - 1); return ""; }
        if self.focus < 0 { return ""; }
        i64 f = self.focus;
        String kd = self.kind[f] + "";
        if kd == "button" { if k == 13 || k == 32 { return "click:" + self.id[f]; } return ""; }
        if kd == "check" { if k == 13 || k == 32 { if self.val[f] == 1 { self.val[f] = 0; } else { self.val[f] = 1; } return "check:" + self.id[f] + ":" + stg(self.val[f]); } return ""; }
        if kd == "textview" || kd == "list" || kd == "table" {
            i64 total = self.lines(f);
            i64 page = self.rows_shown(f);
            if kd == "list" || kd == "table" {
                i64 sel = self.val[f];
                if k == 1114112 && sel > 0 { sel -= 1; }
                else if k == 1114113 && sel < total - 1 { sel += 1; }
                else if k == 1114116 { sel = 0; }
                else if k == 1114117 { sel = total - 1; }
                else { return ""; }
                self.val[f] = sel;
                if sel < self.top[f] { self.top[f] = sel; }
                if sel >= self.top[f] + page { self.top[f] = sel - page + 1; }
                return "select:" + self.id[f] + ":" + stg(sel);
            }
            i64 t = self.top[f];
            if k == 1114112 { t -= 1; } else if k == 1114113 { t += 1; } else if k == 1114116 { t = 0; } else if k == 1114117 { t = total; }
            if t > total - page { t = total - page; }
            if t < 0 { t = 0; }
            self.top[f] = t;
            return "";
        }
        if kd == "tabs" {
            i64 cnt = self.txt[f].split("|").len;
            i64 t = self.val[f];
            if k == 1114118 && t > 0 { t -= 1; } else if k == 1114119 && t < cnt - 1 { t += 1; } else { return ""; }
            self.val[f] = t;
            return "tab:" + self.id[f] + ":" + stg(t);
        }
        if kd == "textbox" {
            String s = self.txt[f] + "";
            i64 n = Utf8::count(s);
            i64 c = self.val[f];
            bool changed = false;
            if k == 1114118 && c > 0 { c -= 1; }
            else if k == 1114119 && c < n { c += 1; }
            else if k == 1114116 { c = 0; }
            else if k == 1114117 { c = n; }
            else if k == 127 || k == 8 { if c > 0 { s = Utf8::slice(s, 0, c - 1) + Utf8::slice(s, c, n); c -= 1; changed = true; } }
            else if k >= 32 && k < 1114112 && k != 127 { s = Utf8::slice(s, 0, c) + Utf8::encode(k) + Utf8::slice(s, c, n); c += 1; changed = true; }
            self.val[f] = c;
            if changed { self.txt[f] = s; return "text:" + self.id[f] + ":" + s; }
        }
        return "";
    }

    // ---- drawing (after layout())
    void draw(self, Canvas2d^ c) {
        c^.begin();
        c^.clear(self.c_bg);
        for i = 0 < self.kind.len; i++ {
            String k = self.kind[i] + "";
            double x = (double)self.px[i];
            double y = (double)self.py[i];
            double w = (double)self.pw[i];
            double h = (double)self.ph[i];
            if self.is_box(i) || k == "spacer" || self.hid[i] == 1 { continue; }
            bool focus = i == self.focus;
            if k == "label" { canvas_text(c, x, y + 1.0, self.txt[i] + "", 2.0, self.c_text); }
            if k == "button" {
                i64 fill = self.c_panel;
                if i == self.pressed { fill = self.c_accent; }
                c^.rect(x, y, w, h, fill);
                canvas_text(c, x + 8.0, y + 5.0, self.txt[i] + "", 2.0, self.c_text);
            }
            if k == "check" {
                c^.rect(x, y + 4.0, 16.0, 16.0, self.c_panel);
                if self.val[i] == 1 { c^.rect(x + 4.0, y + 8.0, 8.0, 8.0, self.c_accent); }
                canvas_text(c, x + 24.0, y + 5.0, self.txt[i] + "", 2.0, self.c_text);
            }
            if k == "textbox" {
                c^.rect(x, y, w, h, self.c_panel);
                canvas_text(c, x + 4.0, y + 4.0, self.txt[i] + "", 2.0, self.c_text);
                if focus { c^.rect(x + 4.0 + (double)(self.val[i] * self.cw), y + 3.0, 2.0, h - 6.0, self.c_focus); }
            }
            if k == "textview" || k == "list" {
                c^.rect(x, y, w, h, self.c_panel);
                String[] ls = self.txt[i].split("\n");
                i64 shown = self.rows_shown(i);
                for r = 0 < shown; r++ {
                    i64 li = self.top[i] + r;
                    if li >= ls.len { break; }
                    double ry = y + 2.0 + (double)(r * self.ch);
                    if k == "list" && li == self.val[i] { c^.rect(x, ry, w, (double)self.ch, self.c_accent); }
                    canvas_text(c, x + 4.0, ry, ls[li], 2.0, self.c_text);
                }
            }
            if k == "table" {
                c^.rect(x, y, w, h, self.c_panel);
                String[] tl = self.txt[i].split("\n");
                i64[] cw = self.col_widths(i);
                i64 shown = self.rows_shown(i);
                for r = 0 < shown + 1; r++ {
                    i64 li = r;
                    if r > 0 { li = self.top[i] + r; }
                    if li >= tl.len { break; }
                    double ry = y + 2.0 + (double)(r * self.ch);
                    if r == 0 { c^.rect(x, ry, w, (double)self.ch, self.c_bg); }
                    else if li - 1 == self.val[i] { c^.rect(x, ry, w, (double)self.ch, self.c_accent); }
                    String[] cs = tl[li].split("|");
                    double cx = x + 4.0;
                    for q = 0 < cs.len; q++ { canvas_text(c, cx, ry, cs[q], 2.0, self.c_text); cx += (double)cw[q]; }
                }
                cw.free();
            }
            if k == "tabs" {
                String[] names = self.txt[i].split("|");
                double tx = x;
                for t = 0 < names.len; t++ {
                    double tw = (double)(self.text_w(names[t]) + 16);
                    i64 fill = self.c_panel;
                    if t == self.val[i] { fill = self.c_accent; }
                    c^.rect(tx, y, tw - 2.0, h, fill);
                    canvas_text(c, tx + 8.0, y + 5.0, names[t], 2.0, self.c_text);
                    tx += tw;
                }
            }
            if k == "progress" {
                c^.rect(x, y, w, h, self.c_panel);
                c^.rect(x, y, w * (double)self.val[i] / 100.0, h, self.c_accent);
            }
            if focus && k != "textbox" {
                c^.rect(x - 2.0, y - 2.0, w + 4.0, 2.0, self.c_focus);
                c^.rect(x - 2.0, y + h, w + 4.0, 2.0, self.c_focus);
                c^.rect(x - 2.0, y, 2.0, h, self.c_focus);
                c^.rect(x + w, y, 2.0, h, self.c_focus);
            }
        }
        c^.end();
    }
}
