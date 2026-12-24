// keymap 0.1.2 -- say what a key does by a name, so the player can change the keys.   #import <keymap>   (license: MPL-2.0)
//   using Keymap;   // the short form: then write the calls without Keymap::   (the full form Keymap::name(...) always works)
//   KeyMap k = KeyMap::make();
//   k.bind("left", 'a');  k.bind("left", 260);  k.bind("quit", 'q');      // 257 up 258 down 259 right 260 left (Input::key)
//   String act = k.action(Input::key());          // "" when the key does nothing
//   k.load("left = a, left\nquit = q, esc\n");     // lines "action = key, key"; keys: a letter or a digit, or up down left right enter esc space tab backspace comma
//   String file = k.text();                       // the same form, to save
#import <stdlib>

struct KeyMap {
    String[] names;
    i64[] keys;

    // called by the compiler at the end of the block: gives back the two lists
    void free(self) { self.names.free(); self.keys.free(); }

    static KeyMap make() {
        KeyMap k;
        k.names = arr(16);
        k.keys = arr(16);
        return k;
    }
    // a key has one action: binding it again moves it
    void bind(self, String action, i64 key) {
        for i = 0 < self.keys.len; i++ { if self.keys[i] == key { self.names[i] = action + ""; return; } }
        self.names.push(action + "");
        self.keys.push(key);
    }
    String action(self, i64 key) {
        for i = 0 < self.keys.len; i++ { if self.keys[i] == key { return self.names[i] + ""; } }
        return "";
    }
    bool is(self, String action, i64 key) { return self.action(key) == action; }

    // the number of a key name, -1 when unknown
    static i64 code(String name) {
        if name.len == 1 { return (i64)name[0] & 255; }
        if name == "up" { return 257; }
        if name == "down" { return 258; }
        if name == "right" { return 259; }
        if name == "left" { return 260; }
        if name == "enter" { return 10; }
        if name == "esc" { return 27; }
        if name == "space" { return 32; }
        if name == "tab" { return 9; }
        if name == "backspace" { return 127; }
        if name == "comma" { return 44; }          // the comma has a name because the list of keys is split on commas
        return 0 - 1;
    }
    static String name_of(i64 key) {
        if key == 257 { return "up"; }
        if key == 258 { return "down"; }
        if key == 259 { return "right"; }
        if key == 260 { return "left"; }
        if key == 10 { return "enter"; }
        if key == 27 { return "esc"; }
        if key == 32 { return "space"; }
        if key == 9 { return "tab"; }
        if key == 127 { return "backspace"; }
        if key == 44 { return "comma"; }
        String s = "";
        s.push((char)key);
        return s;
    }
    // returns how many words were not understood
    i64 load(self, String text) {
        i64 bad = 0;
        String[] lines = text.split("\n");
        for i = 0 < lines.len; i++ {
            String line = lines[i] + "";
            i64 eq = line.find("=");
            if eq < 0 { continue; }
            String act = line.slice(0, eq).trim() + "";
            String rest = line.slice(eq + 1, line.len) + "";
            String[] parts = rest.split(",");
            for j = 0 < parts.len; j++ {
                String w = parts[j].trim() + "";
                if w.len == 0 { continue; }
                i64 c = KeyMap::code(w);
                if c < 0 { bad += 1; } else { self.bind(act, c); }
            }
        }
        return bad;
    }
    String text(self) {
        String out = "";
        bool[] done = arr(self.keys.len + 1);
        for i = 0 < self.keys.len; i++ { done.push(false); }
        for i = 0 < self.keys.len; i++ {
            if done[i] { continue; }
            String line = self.names[i] + " = " + KeyMap::name_of(self.keys[i]);
            for j = i + 1 < self.keys.len; j++ {
                if self.names[j] == self.names[i] { line = line + ", " + KeyMap::name_of(self.keys[j]); done[j] = true; }
            }
            out = out + line + "\n";
        }
        return out;
    }
}
