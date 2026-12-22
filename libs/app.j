// app 0.1.0 -- the skeleton of an app that is its own program (no browser inside): screens that stack, a queue of events, timers, settings kept in a folder of the user, a clean start and end.   #import <app>   (license: MPL-2.0)
//   using App;   // the short form: then write the calls without App::   (the full form App::name(...) always works)
//   App a = App::make("notes");                  // the name is also the folder of the settings: ~/.config/notes
//   a.push("home");                              // screens are names; the one on top is a.screen(); push / pop / replace / back move between them
//   a.load();                                    // the settings of the last run (nothing is wrong when there are none)
//   a.every(1000, "clock");                      // a timer: an event "timer" named "clock" every 1000 ms (after(ms, name) once)
//   while a.running() {
//       a.tick(now_ms);                          // tells the app what time it is (a number that only grows: Time::mono_ns() / 1000000); due timers become events
//       while a.next() {                         // the events in the order they happened: a.kind ("start" "tap" "key" "timer" "back" "pause" "resume" "quit"), a.event_name(), a.x, a.y
//           String who = a.event_name();   if a.kind == "tap" && who == "open" { a.push("editor"); }
//           if a.kind == "back" { a.back(); }    // back: the screen below, or the end of the app when there is only one
//       }
//       draw(a.screen());   // with <ui> or <popupcanvas> or the terminal: this library does not draw
//   }
//   a.set("theme", "dark");  a.set_int("font", 14);  String t = a.get("theme", "light");  a.save();
// The library keeps no clock and no thread: everything depends on what you tell it (post, tick), so a test can play a whole session by hand and get the same answer every time. Events are kept at most 1024 at a time (the oldest is
// dropped); at most 64 timers; `every` that was late fires once for each missed period (at most 100). Settings are lines name=value in <data_dir>/settings.txt, written to a temp file first and renamed.
#import <stdlib>
#import <savedata>
#import <host>

struct App {
    String name;
    String[] stack;               // the screens, the last is on top
    String[] ev_kind;             // the queue of events (the first `head` have been read)
    String[] ev_name;
    i64[] ev_x;
    i64[] ev_y;
    i64 head;
    String[] t_name;              // the timers: the name, the next time, the period (0: once), alive
    i64[] t_at;
    i64[] t_period;
    i64[] t_live;
    i64 clock;
    bool alive;
    bool made;                    // true for a real App (a value that was moved away has nothing to free)
    SaveData settings;
    String dir;                   // "" until data_dir() makes it, or set_dir()
    String kind;                  // the event that next() just gave
    String ev_name_now;
    i64 x;
    i64 y;

    static App make(String name) {
        App a;
        a.name = name;
        a.stack = arr(8);
        a.ev_kind = arr(16);
        a.ev_name = arr(16);
        a.ev_x = arr(16);
        a.ev_y = arr(16);
        a.head = 0;
        a.t_name = arr(8);
        a.t_at = arr(8);
        a.t_period = arr(8);
        a.t_live = arr(8);
        a.clock = 0;
        a.alive = true;
        a.made = true;
        a.settings = SaveData::make();
        a.dir = "";
        a.kind = "";
        a.ev_name_now = "";
        a.x = 0;
        a.y = 0;
        a.post("start", "", 0, 0);
        return a;
    }
    void free(self) {
        if !self.made { return; }
        self.made = false;
        for i in 0..self.stack.len { self.stack[i].free(); }
        for i in 0..self.ev_kind.len { self.ev_kind[i].free(); self.ev_name[i].free(); }
        for i in 0..self.t_name.len { self.t_name[i].free(); }
        for i in 0..self.settings.keys.len { self.settings.keys[i].free(); self.settings.vals[i].free(); }
        self.name.free(); self.dir.free(); self.kind.free(); self.ev_name_now.free();
        self.stack.free(); self.ev_kind.free(); self.ev_name.free(); self.ev_x.free(); self.ev_y.free();
        self.t_name.free(); self.t_at.free(); self.t_period.free(); self.t_live.free();
        self.settings.keys.free(); self.settings.vals.free();
    }

    // ---- events
    void post(self, String kind, String name, i64 x, i64 y) {
        if self.ev_kind.len - self.head >= 1024 { self.head += 1; }
        self.ev_kind.push(kind + "");
        self.ev_name.push(name + "");
        self.ev_x.push(x);
        self.ev_y.push(y);
    }
    // the next event is put in kind, name_now (read it with a.event_name()), x and y; false when there is none
    bool next(self) {
        if self.head >= self.ev_kind.len {
            if self.head > 0 { self.ev_kind.clear(); self.ev_name.clear(); self.ev_x.clear(); self.ev_y.clear(); self.head = 0; }
            return false;
        }
        self.kind = self.ev_kind[self.head] + "";
        self.ev_name_now = self.ev_name[self.head] + "";
        self.x = self.ev_x[self.head];
        self.y = self.ev_y[self.head];
        self.head += 1;
        return true;
    }
    String event_name(self) { return self.ev_name_now + ""; }
    i64 waiting(self) { return self.ev_kind.len - self.head; }

    // ---- screens
    void push(self, String screen) { self.stack.push(screen + ""); }
    String screen(self) { if self.stack.len == 0 { return ""; } return self.stack[self.stack.len - 1] + ""; }
    i64 depth(self) { return self.stack.len; }
    void replace(self, String screen) { if self.stack.len == 0 { self.stack.push(screen + ""); } else { self.stack[self.stack.len - 1] = screen + ""; } }
    // the screen below becomes the top; false (and nothing changes) when there is only one or none
    bool pop(self) {
        if self.stack.len <= 1 { return false; }
        self.stack.pop();
        return true;
    }
    // the screen below, or the end of the app when there is only one
    void back(self) {
        if !self.pop() { self.quit(); }
    }

    // ---- life
    bool running(self) { return self.alive; }
    void quit(self) { if self.alive { self.alive = false; self.post("quit", "", 0, 0); } }
    void pause(self) { self.post("pause", "", 0, 0); }
    void resume(self) { self.post("resume", "", 0, 0); }

    // ---- timers (the time is what tick() was told)
    i64 add_timer(self, i64 ms, i64 period, String name) {
        i64 live = 0;
        for i in 0..self.t_live.len { if self.t_live[i] == 1 { live += 1; } }
        if live >= 64 || ms < 0 { return 0 - 1; }
        self.t_name.push(name + "");
        self.t_at.push(self.clock + ms);
        self.t_period.push(period);
        self.t_live.push(1);
        return self.t_live.len - 1;
    }
    // a timer that fires once, `ms` from now; its number, or -1 (too many timers, or a negative time)
    i64 after(self, i64 ms, String name) { return self.add_timer(ms, 0, name); }
    // a timer that fires every `ms` (1 or more)
    i64 every(self, i64 ms, String name) { if ms < 1 { return 0 - 1; } return self.add_timer(ms, ms, name); }
    bool cancel(self, i64 id) {
        if id < 0 || id >= self.t_live.len || self.t_live[id] != 1 { return false; }
        self.t_live[id] = 0;
        return true;
    }
    // sets the time (it never goes back) and posts an event for each timer that is due, the earliest first
    void tick(self, i64 now) {
        if now < self.clock { return; }
        self.clock = now;
        for round in 0..1000 {
            i64 best = 0 - 1;
            for i in 0..self.t_live.len {
                if self.t_live[i] == 1 && self.t_at[i] <= now && (best < 0 || self.t_at[i] < self.t_at[best]) { best = i; }
            }
            if best < 0 { break; }
            self.post("timer", self.t_name[best], best, self.t_at[best]);
            if self.t_period[best] > 0 { self.t_at[best] += self.t_period[best]; } else { self.t_live[best] = 0; }
        }
    }

    // ---- settings
    void set(self, String key, String value) { self.settings.set(key, value); }
    void set_int(self, String key, i64 v) { self.settings.set_int(key, v); }
    void set_bool(self, String key, bool v) { self.settings.set_bool(key, v); }
    String get(self, String key, String fallback) { return self.settings.get(key, fallback); }
    i64 get_int(self, String key, i64 fallback) { return self.settings.get_int(key, fallback); }
    bool get_bool(self, String key, bool fallback) { return self.settings.get_bool(key, fallback); }

    // the folder of this app's files: $XDG_CONFIG_HOME/name, else ~/.config/name; made when it is not there. "" when it cannot be made.
    String data_dir(self) {
        if self.dir.len > 0 { return self.dir + ""; }
        String base = Host::env_or("XDG_CONFIG_HOME", "");
        if base.len == 0 { String h = Host::home(); if h.len == 0 { return ""; } base = Path::join(h, ".config"); }
        String d = Path::join(base, self.name);
        Dir::make_all(d);
        if !Host::is_dir(d) { return ""; }
        self.dir = d + "";
        return d;
    }
    // use this folder instead (made when it is not there); false when it cannot be made
    bool set_dir(self, String d) {
        Dir::make_all(d);
        if !Host::is_dir(d) { return false; }
        self.dir = d + "";
        return true;
    }
    bool save(self) {
        String d = self.data_dir();
        if d.len == 0 { return false; }
        return self.settings.save(Path::join(d, "settings.txt"));
    }
    // false when there is no file (the settings stay as they are)
    bool load(self) {
        String d = self.data_dir();
        if d.len == 0 { return false; }
        bool ok = false;
        SaveData t = SaveData::load(Path::join(d, "settings.txt"), @ok);
        if !ok { t.keys.free(); t.vals.free(); return false; }
        for i in 0..t.keys.len { self.settings.set(t.keys[i], t.vals[i]); }
        for i in 0..t.keys.len { t.keys[i].free(); t.vals[i].free(); }
        t.keys.free();
        t.vals.free();
        return true;
    }
}
