// ini 0.1.2 -- settings files with [sections] and name = value lines.   #import <ini>   (license: MPL-2.0)
//   using Ini;   // the short form: then write the calls without Ini::   (the full form Ini::name(...) always works)
//   Ini c = Ini::parse("# note\n[screen]\nwidth = 80\ncolour = on\n");
//   c.get("screen", "width", "0")      c.get_int("screen", "width", 40)      c.get_bool("screen", "colour", false)
//   c.set("screen", "width", "100");   String file = c.text();               // names before any [section] are in section ""
//   Lines that start with # or ; are notes (they are not kept by text()).
#import <stdlib>

struct Ini {
    String[] sec;
    String[] key;
    String[] val;

    void free(self) { self.sec.free(); self.key.free(); self.val.free(); }

    static Ini make() {
        Ini c;
        c.sec = arr(8);
        c.key = arr(8);
        c.val = arr(8);
        return c;
    }
    static Ini parse(String text) {
        Ini c = Ini::make();
        String section = "";
        String[] lines = text.split("\n");
        for i = 0 < lines.len; i++ {
            String l = lines[i].trim() + "";
            if l.len == 0 || l[0] == '#' || l[0] == ';' { continue; }
            if l[0] == '[' && l[l.len - 1] == ']' { section = l.slice(1, l.len - 1).trim() + ""; continue; }
            i64 eq = l.find("=");
            if eq < 0 { continue; }
            String k = l.slice(0, eq).trim() + "";
            String v = l.slice(eq + 1, l.len).trim() + "";
            c.set(section, k, v);
        }
        return c;
    }
    i64 find(self, String section, String name) {
        for i = 0 < self.key.len; i++ { if self.sec[i] == section && self.key[i] == name { return i; } }
        return 0 - 1;
    }
    bool has(self, String section, String name) { return self.find(section, name) >= 0; }
    String get(self, String section, String name, String fallback) {
        i64 i = self.find(section, name);
        if i < 0 { return fallback + ""; }
        return self.val[i] + "";
    }
    i64 get_int(self, String section, String name, i64 fallback) {
        i64 i = self.find(section, name);
        if i < 0 { return fallback; }
        String v = self.val[i] + "";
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
    bool get_bool(self, String section, String name, bool fallback) {
        i64 i = self.find(section, name);
        if i < 0 { return fallback; }
        String v = self.val[i] + "";
        if v == "1" || v == "true" || v == "on" || v == "yes" { return true; }
        if v == "0" || v == "false" || v == "off" || v == "no" { return false; }
        return fallback;
    }
    void set(self, String section, String name, String value) {
        i64 i = self.find(section, name);
        if i >= 0 { self.val[i] = value + ""; return; }
        self.sec.push(section + "");
        self.key.push(name + "");
        self.val.push(value + "");
    }
    String text(self) {
        String out = "";
        Set<String> done;
        // names without a section first
        for i = 0 < self.key.len; i++ { if self.sec[i].len == 0 { out += self.key[i] + " = " + self.val[i] + "\n"; } }
        for i = 0 < self.key.len; i++ {
            String s = self.sec[i] + "";
            if s.len == 0 { continue; }
            if !done.add(s + "") { continue; }
            out += "[" + s + "]\n";
            for j = i < self.key.len; j++ { if self.sec[j] == s { out += self.key[j] + " = " + self.val[j] + "\n"; } }
        }
        return out;
    }
}
