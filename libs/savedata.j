// savedata 0.2.0 -- save and load a game: names with values in a text file that can be read by eye.   #import <savedata>   (license: MPL-2.0)
//   using Savedata;   // the short form: then write the calls without Savedata::   (the full form Savedata::name(...) always works)
//   SaveData s = SaveData::make();
//   s.set_int("day", 12);   s.set("name", "Lan");   s.set_bool("rain", true);
//   bool ok = s.save("farm.save");                 // written to farm.save.tmp first, then renamed: a crash cannot leave half a file
//   SaveData t = SaveData::load("farm.save", @ok); // ok false: no file (t is empty)
//   i64 day = t.get_int("day", 1);  String n = t.get("name", "?");  bool r = t.get_bool("rain", false);
//   if t.has("day") { ... }   t.remove("day");     t.keys.len
// 0.2.0: a SaveData frees itself at the end of its block (it moves when passed by value: pass a SaveData^).
// The file: one "name=value" per line; a new line, a backslash and '=' inside a name or a value are written as \n, \\ and \e.
#import <stdlib>

struct SaveData {
    String[] keys;
    String[] vals;
    bool made;                 // false for a value that was moved away

    void free(self) {
        if !self.made { return; }
        self.made = false;
        for i = 0 < self.keys.len; i++ { self.keys[i].free(); self.vals[i].free(); }
        self.keys.free(); self.vals.free();
    }

    static SaveData make() {
        SaveData s;
        s.keys = arr(16);
        s.vals = arr(16);
        s.made = true;
        return s;
    }

    i64 find(self, String key) {
        for i = 0 < self.keys.len; i++ { if self.keys[i] == key { return i; } }
        return 0 - 1;
    }
    bool has(self, String key) { return self.find(key) >= 0; }
    void set(self, String key, String value) {
        i64 i = self.find(key);
        if i >= 0 { self.vals[i] = value + ""; return; }
        self.keys.push(key + "");
        self.vals.push(value + "");
    }
    void set_int(self, String key, i64 v) { self.set(key, stg(v)); }
    void set_bool(self, String key, bool v) { if v { self.set(key, "1"); } else { self.set(key, "0"); } }
    String get(self, String key, String fallback) {
        i64 i = self.find(key);
        if i < 0 { return fallback + ""; }
        return self.vals[i] + "";
    }
    i64 get_int(self, String key, i64 fallback) {
        i64 i = self.find(key);
        if i < 0 { return fallback; }
        String v = self.vals[i] + "";
        i64 at = 0;
        if v.len > 0 && v[0] == '-' { at = 1; }
        if at >= v.len || v.len > 18 { return fallback; }
        i64 n = 0;
        while at < v.len {
            if v[at] < '0' || v[at] > '9' { return fallback; }
            n = n * 10 + (v[at] - '0');
            at += 1;
        }
        if v[0] == '-' { return 0 - n; }
        return n;
    }
    bool get_bool(self, String key, bool fallback) {
        i64 i = self.find(key);
        if i < 0 { return fallback; }
        return self.vals[i] == "1" || self.vals[i] == "true";
    }
    void remove(self, String key) {
        i64 i = self.find(key);
        if i < 0 { return; }
        for k = i < self.keys.len - 1; k++ {
            self.keys[k] = self.keys[k + 1] + "";
            self.vals[k] = self.vals[k + 1] + "";
        }
        self.keys.pop();
        self.vals.pop();
    }

    static String pack(String s) {
        String r = "";
        for i = 0 < s.len; i++ {
            char c = s[i];
            if c == '\\' { r.push('\\'); r.push('\\'); }
            else if c == '\n' { r.push('\\'); r.push('n'); }
            else if c == '=' { r.push('\\'); r.push('e'); }
            else { r.push(c); }
        }
        return r;
    }
    static String unpack(String s) {
        String r = "";
        i64 i = 0;
        while i < s.len {
            char c = s[i];
            if c == '\\' && i + 1 < s.len {
                char d = s[i + 1];
                if d == 'n' { r.push('\n'); }
                else if d == 'e' { r.push('='); }
                else { r.push(d); }
                i += 2;
            } else { r.push(c); i += 1; }
        }
        return r;
    }

    String text(self) {
        String out = "";
        for i = 0 < self.keys.len; i++ {
            String line = SaveData::pack(self.keys[i]) + "=" + SaveData::pack(self.vals[i]);
            out = out + line + "\n";
        }
        return out;
    }
    static SaveData parse(String text) {
        SaveData s = SaveData::make();
        String[] lines = text.split("\n");
        for i = 0 < lines.len; i++ {
            String line = lines[i] + "";
            i64 eq = line.find("=");
            if eq < 0 { continue; }
            String k = line.slice(0, eq) + "";
            String v = line.slice(eq + 1, line.len) + "";
            s.set(SaveData::unpack(k), SaveData::unpack(v));
        }
        return s;
    }
    bool save(self, String path) {
        String tmp = path + ".tmp";
        Result<i64, Error> w = Fs::write_text(tmp, self.text());
        if !w.is_ok() { return false; }
        Result<i64, Error> m = Fs::rename(tmp, path);
        return m.is_ok();
    }
    static SaveData load(String path, bool^ ok) {
        Result<String, Error> r = Fs::read_text(path);
        if !r.is_ok() { ok[0] = false; return SaveData::make(); }
        ok[0] = true;
        String t = "";
        switch r { Result::Ok(v): { t = v; } Result::Err(e): { } }
        return SaveData::parse(t);
    }
}
