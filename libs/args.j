// args 0.1.2 -- read the command line of a tool without writing the loop again: flags, options with a value, plain words.   #import <args>   (license: MPL-2.0)
//   using Args;   // the short form: then write the calls without Args::   (the full form Args::name(...) always works)
//   Args a = Args::parse(Env::args());          // looks at the words after the program name
//   if a.flag("-v") { ... }                      // true when -v (or --verbose, if you ask for "--verbose") is there
//   String out = a.value("-o", "a.out");         // the word after -o  (or "-o=file" / "--out=file"); the second is the default
//   i64 n = a.number("-n", 10);                  // like value, as a number; it throws "not a number" when the value is not one (-n abc)
//   if a.is_number("-n") { }                     // asks without a throw: true when -n is there and its value is a number
//   a.words.len   a.words[0]                     // the plain words (not flags, not the values of options that you asked for with value/number)
// Ask for the options (value / number) before you read words: that is how Args knows that the word after -o belongs to -o.
// An Args frees its memory at the end of its block; so it is moved, not copied (pass an Args^ to a function).
#import <stdlib>

struct Args {
    String[] all;                  // every word after the program name
    String[] words;                // the plain words, after the options were taken
    bool[] used;

    static Args parse(String[] argv) {
        Args a;
        a.all = arr(8);
        a.words = arr(8);
        a.used = arr(8);
        for i = 1 < argv.len; i++ { a.all.push(argv[i] + ""); a.used.push(false); }
        a.refresh();
        return a;
    }

    void free(self) { self.all.free(); self.words.free(); self.used.free(); }

    void refresh(self) {
        self.words.clear();
        for i = 0 < self.all.len; i++ {
            String w = self.all[i] + "";
            if !self.used[i] && !(w.starts_with("-") && w.len > 1) { self.words.push(w); }
        }
    }

    bool flag(self, String name) {
        for i = 0 < self.all.len; i++ {
            if self.all[i] == name { self.used[i] = true; self.refresh(); return true; }
        }
        return false;
    }

    String value(self, String name, String fallback) {
        for i = 0 < self.all.len; i++ {
            String w = self.all[i] + "";
            if w == name && i + 1 < self.all.len { self.used[i] = true; self.used[i + 1] = true; self.refresh(); return self.all[i + 1] + ""; }
            if w.starts_with(name + "=") { self.used[i] = true; self.refresh(); return w.slice(name.len + 1, w.len) + ""; }
        }
        return fallback;
    }

    bool is_number(self, String name) {
        String v = self.value(name, "");
        if v.len == 0 { return false; }
        bool good = true;
        try { v.to_int(); } catch (e) { good = false; }
        return good;
    }

    i64 number(self, String name, i64 fallback) {
        String v = self.value(name, "");
        if v.len == 0 { return fallback; }
        return v.to_int();
    }
}
