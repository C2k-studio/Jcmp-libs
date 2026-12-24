// popupcanvas 0.1.5 -- the screen window of cmf as a canvas: draw with any code written for <canvas2d> / <draw2d>, then present().   #import <popupcanvas>
//   using Popupcanvas;   // the short form: then write the calls without Popupcanvas::   (the full form Popupcanvas::name(...) always works)
// (needs jexcmp 1.2.41.0 or newer and the libraries canvas2d and softcanvas; license: MPL-2.0)
//
//   PopupCanvas win = PopupCanvas::open(480, 270);          // the window of the app; win.ok is false when this is not cmf (win.why says it)
//   Canvas2d^ c = @win.sc;                                  // what you draw into: the same calls as every Canvas2d (rect line circle image ...)
//   while win.alive {
//       c^.clear(Color::rgb(10, 20, 40));
//       c^.rect(20.0, 20.0, 100.0, 60.0, Color::rgb(255, 200, 60));
//       canvas_text(c, 24.0, 30.0, "HELLO", 4.0, Color::rgb(0, 0, 0));
//       win.present();                                      // the picture goes to the window
//       PopupEvent e = win.poll(30);                        // a touch or a key, waiting at most 30 ms (-1: until something comes)
//       if e.is_down() { ... e.x, e.y (dots of the picture), e.id (the finger: 0 or 1) ... }      // also is_move() is_up() is_key() is_closed() is_quit()
//   }
//   win.close();
//
// Events (e.kind):  0 nothing came   7 another message of the app (e.msg: the words after 7777;)   1 a finger went down   2 a finger moved   3 a finger was lifted   4 a key (e.key: the letter, or
// 1001 up, 1002 down, 1003 right, 1004 left)   8 the window was closed with its cross   9 the person asked to end (Esc, q, Ctrl-C, Ctrl-D):
// win.alive turns false for 8 and 9, so  while win.alive  ends by itself.
// The window is at most 1920 x 1080 dots. The terminal is put in raw mode while the window is open and given back by close().
// The same text works for the program in the screen window and for a program in a pseudo terminal that plays the part of the app (see tools/popupcanvas_test.py).
#import <canvas2d>
#import <softcanvas>

// a logical right shift (>> keeps the sign)
i64 popupcanvas_shr(i64 x, i64 n) {
    if n <= 0 { return x; }
    if n >= 64 { return 0; }
    return (x >> n) & ((1 << (64 - n)) - 1);
}

char popupcanvas_tio[64];                    // the terminal as it was, to give it back

struct PopupEvent {
    i64 kind;
    i64 x;
    i64 y;
    i64 id;
    i64 key;
    String msg;                       // kind 7: another message of the app, the words after 7777; (for example  pos;1200;1;180000)
    bool is_down(self) { return self.kind == 1; }
    bool is_move(self) { return self.kind == 2; }
    bool is_up(self) { return self.kind == 3; }
    bool is_key(self) { return self.kind == 4; }
    bool is_closed(self) { return self.kind == 8; }
    bool is_quit(self) { return self.kind == 9; }
    bool is_message(self) { return self.kind == 7; }
    bool is_back(self) { return self.kind == 7 && self.msg == "back"; }          // the back key of the phone (see set_back)
}

PopupEvent popupcanvas_event(i64 kind) {
    PopupEvent e;
    e.kind = kind; e.x = 0; e.y = 0; e.id = 0; e.key = 0; e.msg = "";
    return e;
}

// the next byte within ms (ms < 0: wait): -1 none came, -2 the input ended
i64 popupcanvas_byte(i64 ms) {
    if ms >= 0 && !Input::ready(ms) { return 0 - 1; }
    char b[2];
    i64 n = Sys::read(0, @b, 1);
    if n == 0 - 4 { return 0 - 1; }
    if n <= 0 { return 0 - 2; }
    return b[0] & 255;
}

i64 popupcanvas_number(String s) {
    i64 i = 0;
    i64 v = 0;
    bool neg = false;
    if s.len > 0 && s[0] == '-' { neg = true; i = 1; }
    while i < s.len && s[i] >= '0' && s[i] <= '9' && v < 1000000000 { v = v * 10 + (s[i] - '0'); i += 1; }
    if neg { return 0 - v; }
    return v;
}

struct PopupCanvas {
    SoftCanvas sc;                           // draw into this (Canvas2d^ c = @win.sc;)
    i64 w;
    i64 h;
    bool ok;                                 // the window is open
    bool alive;                              // false once the window was closed or the person asked to end
    bool gone;                               // the app told that the window is closed (so there is nothing left to close)
    String why;                              // when ok is false: what is missing
    String path;
    i64 fd;
    char^ buf;
    bool raw;

    // true inside the terminal of cmf (the app answers the messages of the window there)
    static bool available() {
        Option<String> e = Env::get("CMF");
        if e.is_none() { return false; }
        return Sys::isatty(0) == 0;
    }

    static PopupCanvas open(i64 width, i64 height) {
        PopupCanvas p;
        p.w = width; p.h = height;
        p.ok = false; p.alive = false; p.gone = false; p.why = ""; p.path = ""; p.fd = 0 - 1; p.raw = false;
        if width < 1 || height < 1 || width > 1920 || height > 1080 { p.why = "the window is from 1 x 1 to 1920 x 1080 dots"; return p; }
        if !PopupCanvas::available() { p.why = "this is not the terminal of cmf (there is no screen window here)"; return p; }
        String tmp = "/data/local/tmp";
        Option<String> t = Env::get("TMPDIR");
        if t.is_some() { tmp = t.unwrap(); }
        p.path = tmp + "/popupcanvas-fb-" + stg(Sys::getpid());
        p.fd = Sys::open_write(p.path.c());
        if p.fd < 0 { p.why = "cannot write " + p.path; return p; }
        p.buf = (char^)Mem::alloc(width * height * 4 + 16);
        for i = 0 < width * height * 4; i++ { p.buf[i] = 0; }
        Sys::write(p.fd, p.buf, width * height * 4);
        p.sc.init();                                                       // a struct with virtual methods needs its init once (the table of its methods)
        p.sc.make(width, height);
        Sys::tty_get(0, @popupcanvas_tio);          // the keys come one by one: no echo, no line editing, no signals
        char r[64];
        for i = 0 < 64; i++ { r[i] = popupcanvas_tio[i]; }
        r[12] = r[12] & 244;
        Sys::tty_set(0, @r);
        p.raw = true;
        jout << "\e]7777;gfx;open;" << width << ";" << height << ";" << p.path << "\a";
        __flush();
        p.ok = true;
        p.alive = true;
        return p;
    }

    // how many steps back the program can take in its own menu: while it is more than 0 the back key of the phone does not fold the window, it
    // comes as an event (is_back()); take one step back in your menu and call set_back(the new number) again. 0 (the start): the key folds the window.
    void set_back(self, i64 n) {
        if !self.ok { return; }
        jout << "\e]7777;gfx;back;" << n << "\a";
        __flush();
    }

    // the picture of sc goes to the window
    void present(self) {
        if !self.ok { return; }
        i64 n = self.w * self.h;
        for i = 0 < n; i++ {
            i64 c = self.sc.px[i];
            self.buf[i * 4] = (char)(c & 255);                       // blue
            self.buf[i * 4 + 1] = (char)((c >> 8) & 255);            // green
            self.buf[i * 4 + 2] = (char)((c >> 16) & 255);           // red
            self.buf[i * 4 + 3] = (char)255;
        }
        Sys::lseek(self.fd, 0, SEEK_START);                       // lseek to the start
        Sys::write(self.fd, self.buf, n * 4);
        jout << "\e]7777;gfx;present\a";
        __flush();
    }

    // the next thing the person did, waiting at most ms (ms < 0: until it happens); kind 0: nothing came
    PopupEvent poll(self, i64 ms) {
        if !self.ok { return popupcanvas_event(9); }
        i64 c = popupcanvas_byte(ms);
        if c == 0 - 1 { return popupcanvas_event(0); }
        if c == 0 - 2 || c == 3 || c == 4 || c == 'q' { self.alive = false; return popupcanvas_event(9); }
        if c != 27 {
            PopupEvent k = popupcanvas_event(4);
            k.key = c;
            return k;
        }
        i64 d = popupcanvas_byte(80);
        if d < 0 { self.alive = false; return popupcanvas_event(9); }                 // Esc alone
        if d == '[' {
            i64 e = popupcanvas_byte(80);
            while e >= 0 && (e < 64 || e > 126) { e = popupcanvas_byte(80); }
            PopupEvent k = popupcanvas_event(4);
            if e == 'A' { k.key = 1001; } else if e == 'B' { k.key = 1002; } else if e == 'C' { k.key = 1003; } else if e == 'D' { k.key = 1004; } else { return popupcanvas_event(0); }
            return k;
        }
        if d != ']' { return popupcanvas_event(0); }
        String m = "";
        while m.len < 512 {
            i64 x = popupcanvas_byte(500);
            if x < 0 || x == 7 { break; }
            m.push((char)x);
        }
        String[] p = m.split(";");
        if p.len < 2 { return popupcanvas_event(0); }
        String who = p[0] + "";
        if who != "7777" { return popupcanvas_event(0); }
        String what = p[1] + "";
        if what == "gfx-closed" { self.alive = false; self.gone = true; return popupcanvas_event(8); }
        if what == "gfx-error" { self.alive = false; self.gone = true; return popupcanvas_event(8); }
        if what == "touch" && p.len >= 5 {
            String st = p[2] + "";
            PopupEvent t = popupcanvas_event(2);
            if st == "D" { t.kind = 1; } else if st == "U" { t.kind = 3; }
            t.x = popupcanvas_number(p[3] + "");
            t.y = popupcanvas_number(p[4] + "");
            if p.len >= 6 { t.id = popupcanvas_number(p[5] + ""); }
            return t;
        }
        PopupEvent other = popupcanvas_event(7);                      // any other message of the app (a reply to something the program asked)
        other.msg = m.slice(5, m.len) + "";
        return other;
    }

    // the window is closed and the terminal is as it was
    void close(self) {
        if self.ok {
            if !self.gone { jout << "\e]7777;gfx;close\a"; __flush(); }
            Sys::close(self.fd);
            Fs::remove(self.path);
        }
        if self.raw { Sys::tty_set(0, @popupcanvas_tio); self.raw = false; }
        self.ok = false;
        self.alive = false;
    }
}
