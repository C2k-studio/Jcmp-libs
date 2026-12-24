// config 0.1.0 -- the settings of a program from four places, the later one wins: the defaults, a settings file (ini), the environment (PREFIX_NAME), the command line (--name=value).   #import <config>   (license: MPL-2.0)
//   using Config;   // the short form: then write the calls without Config::   (the full form Config::name(...) always works)
//   Config c = Config::make("MYAPP");                 // the prefix of the environment names: screen.width is looked for as MYAPP_SCREEN_WIDTH
//   c.default_value("screen.width", "80");   c.default_value("colour", "on");      // every name that the program knows should have a default: the environment is only asked about known names
//   c.load_ini(Fs::read_text("app.ini").take());      // [screen] width = 100  becomes screen.width = 100; names before a [section] have no dot
//   c.load_env();                                     // MYAPP_SCREEN_WIDTH=120 changes screen.width
//   c.load_args(Env::args());                         // --screen.width=140   --screen.width 140 (only for a known name whose value is not a yes / no word)   --colour (true)   --no-colour (false)   other words are kept in c.rest
//   c.get("screen.width", "?")   c.get_int("screen.width", 80)   c.get_bool("colour", false)   c.get_double("scale", 1.0)   c.has("name")   c.source("screen.width")    // "default" "file" "env" "arg" or ""
//   String all = c.dump();                            // one line "name = value  (source)" for each name, in the order they were first seen
// A value from a later place replaces the earlier one. `--` alone ends the options (the rest are plain words). A bool is true for 1, true, yes, on and false for 0, false, no, off (any case); another text gives the fallback.
// Names are written with letters, digits, _ . and -; in the environment name a . or - becomes _ and letters become capitals.
#import <stdlib>

struct Config {
    String prefix;
    String[] keys;
    String[] vals;
    String[] srcs;
    String[] rest;
    bool made;

    static Config make(String prefix) {
        Config c;
        c.prefix = prefix + "";
        c.keys = arr(8);
        c.vals = arr(8);
        c.srcs = arr(8);
        c.rest = arr(4);
        c.made = true;
        return c;
    }
    void free(self) {
        if !self.made { return; }
        self.made = false;
        for i = 0 < self.keys.len; i++ { self.keys[i].free(); self.vals[i].free(); self.srcs[i].free(); }
        for i = 0 < self.rest.len; i++ { self.rest[i].free(); }
        self.keys.free(); self.vals.free(); self.srcs.free(); self.rest.free(); self.prefix.free();
    }
    i64 find(self, String key) { for i = 0 < self.keys.len; i++ { if self.keys[i] == key { return i; } } return 0 - 1; }
    void put(self, String key, String value, String source) {
        i64 i = self.find(key);
        if i >= 0 { self.vals[i] = value + ""; self.srcs[i] = source + ""; return; }
        self.keys.push(key + "");
        self.vals.push(value + "");
        self.srcs.push(source + "");
    }
    void default_value(self, String key, String value) { self.put(key, value, "default"); }
    bool has(self, String key) { return self.find(key) >= 0; }
    String source(self, String key) { i64 i = self.find(key); if i < 0 { return ""; } return self.srcs[i] + ""; }
    String get(self, String key, String fallback) { i64 i = self.find(key); if i < 0 { return fallback + ""; } return self.vals[i] + ""; }
    i64 get_int(self, String key, i64 fallback) {
        i64 i = self.find(key);
        if i < 0 { return fallback; }
        String v = self.vals[i] + "";
        i64 at = 0;
        if v.len > 0 && (v[0] == '-' || v[0] == '+') { at = 1; }
        if at >= v.len || v.len > 18 { return fallback; }
        i64 n = 0;
        for k = at < v.len; k++ { if v[k] < '0' || v[k] > '9' { return fallback; } n = n * 10 + (v[k] - '0'); }
        if v[0] == '-' { return 0 - n; }
        return n;
    }
    double get_double(self, String key, double fallback) {
        i64 i = self.find(key);
        if i < 0 { return fallback; }
        String v = self.vals[i] + "";
        if v.len == 0 { return fallback; }
        bool dot = false;
        i64 at = 0;
        if v[0] == '-' || v[0] == '+' { at = 1; }
        if at >= v.len { return fallback; }
        bool digit = false;
        for k = at < v.len; k++ {
            if v[k] == '.' { if dot { return fallback; } dot = true; }
            else if v[k] >= '0' && v[k] <= '9' { digit = true; }
            else { return fallback; }
        }
        if !digit { return fallback; }
        return v.to_double();
    }
    bool get_bool(self, String key, bool fallback) {
        i64 i = self.find(key);
        if i < 0 { return fallback; }
        String v = self.vals[i].lower();
        if v == "1" || v == "true" || v == "yes" || v == "on" { return true; }
        if v == "0" || v == "false" || v == "no" || v == "off" { return false; }
        return fallback;
    }
    static bool is_bool_word(String v) {
        String l = v.lower();
        return l == "1" || l == "0" || l == "true" || l == "false" || l == "yes" || l == "no" || l == "on" || l == "off";
    }
    // the settings of an ini text: [screen] width = 100 gives screen.width
    void load_ini(self, String text) {
        String section = "";
        String[] lines = text.split("\n");
        for li = 0 < lines.len; li++ {
            String l = lines[li].trim();
            if l.len == 0 || l[0] == '#' || l[0] == ';' { continue; }
            if l[0] == '[' { i64 e = l.find("]"); if e > 0 { section = l.slice(1, e).trim(); } continue; }
            i64 eq = l.find("=");
            if eq <= 0 { continue; }
            String name = l.slice(0, eq).trim();
            String value = l.slice(eq + 1, l.len).trim();
            if section.len > 0 { name = section + "." + name; }
            self.put(name, value, "file");
        }
        lines.free();
    }
    static String env_name(String prefix, String key) {
        String o = "";
        if prefix.len > 0 { o = prefix + "_"; }
        for i = 0 < key.len; i++ {
            char c = key[i];
            if c == '.' || c == '-' { o.push('_'); }
            else if c >= 'a' && c <= 'z' { o.push((char)(c - 32)); }
            else { o.push(c); }
        }
        return o;
    }
    // for every name that is known now: the environment variable PREFIX_NAME, when it is set (an empty value counts as set)
    void load_env(self) {
        i64 n = self.keys.len;
        for i = 0 < n; i++ {
            String name = Config::env_name(self.prefix, self.keys[i]);
            Option<String> v = Env::get(name);
            switch v { Option::Some(s): { self.vals[i] = s + ""; self.srcs[i] = "env"; } Option::None: { } }
        }
    }
    // the words of a command line (index 0 is the program and is skipped)
    void load_args(self, String[] words) {
        bool options = true;
        i64 i = 1;
        while i < words.len {
            String w = words[i];
            i += 1;
            if options && w == "--" { options = false; continue; }
            if !options || !w.starts_with("--") || w.len < 3 { self.rest.push(w + ""); continue; }
            String body = w.slice(2, w.len);
            i64 eq = body.find("=");
            if eq > 0 { self.put(body.slice(0, eq), body.slice(eq + 1, body.len), "arg"); continue; }
            if body.starts_with("no-") && body.len > 3 { self.put(body.slice(3, body.len), "false", "arg"); continue; }
            if i < words.len && !words[i].starts_with("--") && self.find(body) >= 0 {
                String cur = self.get(body, "");
                bool boolish = Config::is_bool_word(cur);
                if !boolish { self.put(body, words[i], "arg"); i += 1; continue; }
            }
            self.put(body, "true", "arg");
        }
    }
    String dump(self) {
        String o = "";
        for i = 0 < self.keys.len; i++ { o = o + self.keys[i] + " = " + self.vals[i] + "  (" + self.srcs[i] + ")\n"; }
        return o;
    }
}
