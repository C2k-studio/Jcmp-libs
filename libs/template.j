// template 0.1.2 -- fill the {name} places of a text.   #import <template>   (license: MPL-2.0)
//   using Template;   // the short form: then write the calls without Template::   (the full form Template::name(...) always works)
//   Template t = Template::make();
//   t.set("name", "Lan");  t.set_int("gold", 35);
//   t.fill("Hello {name}, you have {gold} coins. {unknown} {{kept}}")
//       -> "Hello Lan, you have 35 coins. {unknown} {kept}"       // a name without a value stays; {{ and }} give one brace
//   String miss = t.missing(text);       // the first {name} that has no value ("" when all have)
// A text written in the program itself with {x} in it is filled by the compiler: give a template as data (a file, or "{{name}}" in code).
#import <stdlib>

struct Template {
    String[] key;
    String[] val;

    void free(self) { self.key.free(); self.val.free(); }

    static Template make() {
        Template t;
        t.key = arr(8);
        t.val = arr(8);
        return t;
    }
    i64 find(self, String name) {
        for i = 0 < self.key.len; i++ { if self.key[i] == name { return i; } }
        return 0 - 1;
    }
    void set(self, String name, String value) {
        i64 i = self.find(name);
        if i >= 0 { self.val[i] = value + ""; return; }
        self.key.push(name + "");
        self.val.push(value + "");
    }
    void set_int(self, String name, i64 value) { self.set(name, stg(value)); }
    String fill(self, String text) {
        String out = "";
        i64 i = 0;
        while i < text.len {
            char c = text[i];
            if (c == '{' || c == '}') && i + 1 < text.len && text[i + 1] == c { out.push(c); i += 2; continue; }
            if c == '{' {
                i64 e = i + 1;
                while e < text.len && text[e] != '}' && text[e] != '{' { e += 1; }
                if e < text.len && text[e] == '}' {
                    String name = text.slice(i + 1, e) + "";
                    i64 k = self.find(name);
                    if k >= 0 { out += self.val[k]; i = e + 1; continue; }
                }
            }
            out.push(c);
            i += 1;
        }
        return out;
    }
    String missing(self, String text) {
        i64 i = 0;
        while i < text.len {
            char c = text[i];
            if (c == '{' || c == '}') && i + 1 < text.len && text[i + 1] == c { i += 2; continue; }
            if c == '{' {
                i64 e = i + 1;
                while e < text.len && text[e] != '}' && text[e] != '{' { e += 1; }
                if e < text.len && text[e] == '}' {
                    String name = text.slice(i + 1, e) + "";
                    if self.find(name) < 0 { return name; }
                    i = e + 1;
                    continue;
                }
            }
            i += 1;
        }
        return "";
    }
}
