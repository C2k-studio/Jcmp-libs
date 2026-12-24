// cbor 0.2.0 -- CBOR (RFC 8949): write the items of the data model (integers, byte strings, text, arrays, maps, tags, booleans, null, floats in the shortest exact size) and read them back, or print any item in the diagnostic notation.   #import <cbor>   (license: MPL-2.0)
//   using Cbor;   // the short form: then write the calls without Cbor::   (the full form Cbor::name(...) always works)
//   CborWriter w = Cbor::writer();   w.map(2);   w.text("a");  w.integer(1);   w.text("b");  w.array(2);  w.integer(2);  w.integer(3);   String bytes = w.take();     // a2 61 61 01 61 62 82 02 03
//   CborReader r = Cbor::reader(bytes);   i64 n = r.map_len();   String k = r.text();   i64 v = r.integer();    // in the order they were written; r.ok is false after the first error (r.error says why)
//   String d = Cbor::diag(bytes);        // {"a": 1, "b": [2, 3]}     the notation of the RFC (section 8)
//   w: uint(v>=0) integer(v) bytes(s) text(s) array(n) map(n) tag(n) boolean(b) null() undefined() simple(n) number(double) float64(double)      r: kind() integer() bytes() text() array_len() map_len() tag() boolean() number() skip() done()
// kind() tells what comes next without reading it: "uint" "negint" "bytes" "text" "array" "map" "tag" "bool" "null" "undefined" "simple" "float" or "end".
// Indefinite lengths: the writer has array_open() map_open() bytes_open() text_open() end(); the reader gives -1 from array_len() / map_len() and you read items until r.at_break(); bytes() and text() join the chunks by themselves.
// Numbers up to 2^64 - 1: r.uint_bits() gives the 64 bits, Cbor::u64_text(bits) prints them (integer() refuses a number of 2^63 or more). Text is checked to be well-formed UTF-8 (no overlong forms, no surrogates).
// Deterministic maps (RFC 8949 section 4.2.1): Cbor::map_builder(), add(encoded key, encoded value) ..., build(): the pairs come out sorted by their encoded keys. Not here: tags 2 and 3 as numbers (read them as tag + bytes),
// shortest-form checks of the integers that are read. Bytes live in a String; the depth limit is 64 and a length is checked against the bytes left.
#import <stdlib>

struct CborWriter {
    String out;
    bool made;
    void free(self) { if !self.made { return; } self.made = false; self.out.free(); }
    void put(self, i64 b) { self.out.push((char)(b & 255)); }
    // the head of an item: the major type and its argument (0 to 2^63 - 1)
    void head(self, i64 major, i64 arg) {
        i64 m = major << 5;
        if arg < 24 { self.put(m + arg); }
        else if arg < 256 { self.put(m + 24); self.put(arg); }
        else if arg < 65536 { self.put(m + 25); self.put(arg >> 8); self.put(arg); }
        else if arg < 4294967296 { self.put(m + 26); self.put(arg >> 24); self.put(arg >> 16); self.put(arg >> 8); self.put(arg); }
        else { self.put(m + 27); for i = 0 < 8; i++ { self.put(arg >> (56 - 8 * i)); } }
    }
    void uint(self, i64 v) { self.head(0, v); }
    void integer(self, i64 v) { if v >= 0 { self.head(0, v); } else { self.head(1, 0 - 1 - v); } }
    void bytes(self, String s) { self.head(2, s.len); self.out.append(s); }
    void text(self, String s) { self.head(3, s.len); self.out.append(s); }
    void array(self, i64 n) { self.head(4, n); }
    void map(self, i64 n) { self.head(5, n); }
    void tag(self, i64 n) { self.head(6, n); }
    void boolean(self, bool b) { if b { self.put(245); } else { self.put(244); } }
    void null(self) { self.put(246); }
    void undefined(self) { self.put(247); }
    void simple(self, i64 n) { if n < 24 { self.put(224 + n); } else { self.put(248); self.put(n); } }
    void float64(self, double d) { i64 b = Math::to_bits(d); self.put(251); for i = 0 < 8; i++ { self.put(b >> (56 - 8 * i)); } }
    // the shortest of half, single, double that holds the number exactly (NaN and the infinities are half)
    void number(self, double d) {
        i64 b = Math::to_bits(d);
        i64 sign = (b >> 63) & 1;
        i64 e = (b >> 52) & 2047;
        i64 m = b & 4503599627370495;
        if e == 2047 {
            i64 h = 31744;
            if m != 0 { h = 32256; }
            h = h | (sign << 15);
            self.put(249); self.put(h >> 8); self.put(h);
            return;
        }
        if e == 0 && m == 0 { self.put(249); self.put(sign << 7); self.put(0); return; }
        i64 E = e - 1023;
        if e != 0 && E >= 0 - 14 && E <= 15 && (m & 4398046511103) == 0 {
            i64 h = (sign << 15) | ((E + 15) << 10) | (m >> 42);
            self.put(249); self.put(h >> 8); self.put(h);
            return;
        }
        if e != 0 && E >= 0 - 24 && E < 0 - 14 {
            i64 shift = 28 - E;
            i64 full = 4503599627370496 + m;
            if (full & ((1 << shift) - 1)) == 0 {
                i64 h = (sign << 15) | (full >> shift);
                self.put(249); self.put(h >> 8); self.put(h);
                return;
            }
        }
        if e != 0 && E >= 0 - 126 && E <= 127 && (m & 536870911) == 0 {
            i64 s = (sign << 31) | ((E + 127) << 23) | (m >> 29);
            self.put(250); self.put(s >> 24); self.put(s >> 16); self.put(s >> 8); self.put(s);
            return;
        }
        self.float64(d);
    }
    // items of an indefinite length: open, write the items, end(); strings: open, write the chunks (of bytes() or text()), end()
    void array_open(self) { self.put(159); }
    void map_open(self) { self.put(191); }
    void bytes_open(self) { self.put(95); }
    void text_open(self) { self.put(127); }
    void end(self) { self.put(255); }
    // the bytes so far, and the writer starts again
    String take(self) { String s = self.out + ""; self.out.clear(); return s; }
}

struct CborText {
    // an unsigned 64-bit number (the bits in an i64) as text
    static String u64_text(i64 bits) {
        if bits >= 0 { return stg(bits); }
        i64 q = (bits >> 1 & 9223372036854775807) / 5;      // bits / 10 without a sign
        i64 r = bits - q * 10;
        return stg(q) + stg(r);
    }
    static String hex(String s) {
        String o = "";
        String d = "0123456789abcdef";
        for i = 0 < s.len; i++ { i64 b = s[i] & 255; o.push(d[b >> 4]); o.push(d[b & 15]); }
        return o;
    }
    static String quote(String s) {
        String o = "\"";
        for i = 0 < s.len; i++ {
            char c = s[i];
            if c == '"' { o.append("\\\""); } else if c == '\\' { o.append("\\\\"); } else if c == '\n' { o.append("\\n"); } else if c == '\r' { o.append("\\r"); } else if c == '\t' { o.append("\\t"); } else { o.push(c); }
        }
        o.push('"');
        return o;
    }
}

struct CborUtf8 {
    // true when s is well-formed UTF-8: shortest forms only, no surrogates, nothing above U+10FFFF
    static bool valid(String s) {
        i64 i = 0;
        while i < s.len {
            i64 c = s[i] & 255;
            i64 n = 0;
            i64 lo = 0;
            if c < 128 { i += 1; continue; }
            else if c >= 194 && c <= 223 { n = 1; lo = 128; }
            else if c >= 224 && c <= 239 { n = 2; lo = 2048; }
            else if c >= 240 && c <= 244 { n = 3; lo = 65536; }
            else { return false; }
            if i + n >= s.len + 0 && i + n > s.len - 1 { return false; }
            i64 cp = c & (127 >> (n + 1));
            for k = 1 < n + 1; k++ { i64 d = s[i + k] & 255; if (d & 192) != 128 { return false; } cp = (cp << 6) | (d & 63); }
            if cp < lo || cp > 1114111 || (cp >= 55296 && cp <= 57343) { return false; }
            i += n + 1;
        }
        return true;
    }
}

// a map with the keys in the deterministic order of RFC 8949 section 4.2.1 (the encoded keys sorted bytewise): add the encoded key and the encoded value, then build()
struct CborMapBuilder {
    String[] keys;
    String[] vals;
    bool made;
    void free(self) { if !self.made { return; } self.made = false; for i = 0 < self.keys.len; i++ { self.keys[i].free(); self.vals[i].free(); } self.keys.free(); self.vals.free(); }
    void add(self, String key, String value) { self.keys.push(key + ""); self.vals.push(value + ""); }
    static bool less(String a, String b) {
        i64 n = a.len;
        if b.len < n { n = b.len; }
        for i = 0 < n; i++ { i64 x = a[i] & 255; i64 y = b[i] & 255; if x != y { return x < y; } }
        return a.len < b.len;
    }
    String build(self) {
        i64 n = self.keys.len;
        for i = 1 < n; i++ {
            i64 j = i;
            while j > 0 && CborMapBuilder::less(self.keys[j], self.keys[j - 1]) {
                String tk = self.keys[j]; self.keys[j] = self.keys[j - 1]; self.keys[j - 1] = tk;
                String tv = self.vals[j]; self.vals[j] = self.vals[j - 1]; self.vals[j - 1] = tv;
                j -= 1;
            }
        }
        CborWriter w;
        w.out = ""; w.made = true;
        w.map(n);
        String o = w.take();
        for i = 0 < n; i++ { o.append(self.keys[i]); o.append(self.vals[i]); }
        w.free();
        return o;
    }
}

struct CborReader {
    String data;
    i64 pos;
    bool ok;
    String error;
    i64 depth;
    bool big;
    bool allow_big;
    bool made;
    void free(self) { if !self.made { return; } self.made = false; self.data.free(); self.error.free(); }
    // an unsigned number up to 2^64 - 1 as its 64 bits (a number of 2^63 or more comes out negative: print it with `Cbor::u64_text`)
    i64 uint_bits(self) { self.allow_big = true; i64 v = self.expect(0, "an unsigned integer"); self.allow_big = false; if !self.ok { return 0; } return v; }
    bool fail(self, String why) { if self.ok { self.ok = false; self.error = why + " (at byte " + stg(self.pos) + ")"; } return false; }
    bool done(self) { return self.pos >= self.data.len; }
    i64 byte_at(self, i64 i) { return self.data[i] & 255; }
    // the major type of the next item, -1 at the end
    i64 major(self) { if self.pos >= self.data.len { return 0 - 1; } return self.byte_at(self.pos) >> 5; }
    String kind(self) {
        if self.pos >= self.data.len { return "end"; }
        i64 b = self.byte_at(self.pos);
        i64 mj = b >> 5;
        i64 lo = b & 31;
        if mj == 0 { return "uint"; }
        if mj == 1 { return "negint"; }
        if mj == 2 { return "bytes"; }
        if mj == 3 { return "text"; }
        if mj == 4 { return "array"; }
        if mj == 5 { return "map"; }
        if mj == 6 { return "tag"; }
        if lo == 20 || lo == 21 { return "bool"; }
        if lo == 22 { return "null"; }
        if lo == 23 { return "undefined"; }
        if lo == 25 || lo == 26 || lo == 27 { return "float"; }
        return "simple";
    }
    // reads a head: the argument (or -1 on an error); `info` is the low 5 bits
    i64 arg(self, i64 info) {
        if info < 24 { return info; }
        i64 n = 0;
        if info == 24 { n = 1; } else if info == 25 { n = 2; } else if info == 26 { n = 4; } else if info == 27 { n = 8; }
        else if info == 31 { self.fail("an indefinite length is not supported"); return 0 - 1; }
        else { self.fail("a reserved additional information"); return 0 - 1; }
        if self.pos + n > self.data.len { self.fail("the data ends inside a head"); return 0 - 1; }
        i64 v = 0;
        for i = 0 < n; i++ { v = (v << 8) | self.byte_at(self.pos + i); }
        self.pos += n;
        if n == 8 && v < 0 { self.big = true; if !self.allow_big { self.fail("a number of 2^63 or more: read it with uint_bits()"); return 0 - 1; } }
        return v;
    }
    // the head of the next item when its major type is `want`: the argument, else -1 and the error
    i64 expect(self, i64 want, String what) {
        if !self.ok { return 0 - 1; }
        if self.pos >= self.data.len { self.fail("the data ended, " + what + " was expected"); return 0 - 1; }
        i64 b = self.byte_at(self.pos);
        if (b >> 5) != want { self.fail(what + " was expected, found " + self.kind()); return 0 - 1; }
        self.pos += 1;
        return self.arg(b & 31);
    }
    i64 integer(self) {
        if !self.ok { return 0; }
        if self.pos >= self.data.len { self.fail("the data ended, an integer was expected"); return 0; }
        i64 mj = self.major();
        if mj == 0 { i64 v = self.expect(0, "an integer"); if v < 0 { return 0; } return v; }
        if mj == 1 { i64 v = self.expect(1, "an integer"); if v < 0 { return 0; } return 0 - 1 - v; }
        self.fail("an integer was expected, found " + self.kind());
        return 0;
    }
    // true (and the byte is passed) when the next byte opens an indefinite item of this major type
    bool indef(self, i64 major) { if self.ok && self.pos < self.data.len && self.byte_at(self.pos) == (major << 5) + 31 { self.pos += 1; return true; } return false; }
    // true (and the byte is passed) at the end mark of an indefinite item
    bool at_break(self) { if self.pos < self.data.len && self.byte_at(self.pos) == 255 { self.pos += 1; return true; } return false; }
    String take_bytes(self, i64 major, String what) {
        if self.indef(major) {
            String all = "";
            while true {
                if self.at_break() { break; }
                if !self.ok || self.pos >= self.data.len { self.fail("the data ends inside an indefinite string"); return ""; }
                if (self.byte_at(self.pos) >> 5) != major { self.fail("a chunk of another type inside an indefinite string"); return ""; }
                if (self.byte_at(self.pos) & 31) == 31 { self.fail("an indefinite chunk inside an indefinite string"); return ""; }
                all.append(self.take_bytes(major, what));
                if !self.ok { return ""; }
            }
            if major == 3 && !CborUtf8::valid(all) { self.fail("the text is not valid UTF-8"); return ""; }
            return all;
        }
        i64 n = self.expect(major, what);
        if n < 0 { return ""; }
        if self.pos + n > self.data.len { self.fail("the data ends inside " + what); return ""; }
        String s = self.data.slice(self.pos, self.pos + n);
        self.pos += n;
        if major == 3 && !CborUtf8::valid(s) { self.fail("the text is not valid UTF-8"); return ""; }
        return s;
    }
    String bytes(self) { return self.take_bytes(2, "a byte string"); }
    String text(self) { return self.take_bytes(3, "a text string"); }
    // the number of items of an array, or of pairs of a map (the items follow; read them in order); -1 when the length is indefinite: read items until at_break()
    i64 array_len(self) { if self.indef(4) { return 0 - 1; } i64 n = self.expect(4, "an array"); if n > self.data.len - self.pos { self.fail("an array longer than the data"); return 0; } if n < 0 { return 0; } return n; }
    i64 map_len(self) { if self.indef(5) { return 0 - 1; } i64 n = self.expect(5, "a map"); if n > self.data.len - self.pos { self.fail("a map longer than the data"); return 0; } if n < 0 { return 0; } return n; }
    i64 tag(self) { i64 n = self.expect(6, "a tag"); if n < 0 { return 0; } return n; }
    bool boolean(self) {
        if !self.ok { return false; }
        if self.pos < self.data.len { i64 b = self.byte_at(self.pos); if b == 244 || b == 245 { self.pos += 1; return b == 245; } }
        self.fail("a boolean was expected, found " + self.kind());
        return false;
    }
    bool is_null(self) { if self.pos < self.data.len && self.byte_at(self.pos) == 246 { self.pos += 1; return true; } return false; }
    // a half, single or double float as a double
    double number(self) {
        if !self.ok { return 0.0; }
        if self.pos >= self.data.len { self.fail("the data ended, a float was expected"); return 0.0; }
        i64 b = self.byte_at(self.pos);
        if b == 249 {
            if self.pos + 3 > self.data.len { self.fail("the data ends inside a float"); return 0.0; }
            i64 h = (self.byte_at(self.pos + 1) << 8) | self.byte_at(self.pos + 2);
            self.pos += 3;
            i64 sign = (h >> 15) & 1;
            i64 e = (h >> 10) & 31;
            i64 m = h & 1023;
            double v = 0.0;
            if e == 0 { v = (double)m / 16777216.0; }                                   // m * 2^-24
            else if e == 31 { if m == 0 { v = Math::inf(); } else { return Math::nan(); } }
            else { v = (1.0 + (double)m / 1024.0) * Math::pow(2.0, (double)(e - 15)); }
            if sign == 1 { return 0.0 - v; }
            return v;
        }
        if b == 250 {
            if self.pos + 5 > self.data.len { self.fail("the data ends inside a float"); return 0.0; }
            i64 s = 0;
            for i = 0 < 4; i++ { s = (s << 8) | self.byte_at(self.pos + 1 + i); }
            self.pos += 5;
            i64 sign = (s >> 31) & 1;
            i64 e = (s >> 23) & 255;
            i64 m = s & 8388607;
            double v = 0.0;
            if e == 0 { v = (double)m * Math::pow(2.0, 0.0 - 149.0); }
            else if e == 255 { if m == 0 { v = Math::inf(); } else { return Math::nan(); } }
            else { v = (1.0 + (double)m / 8388608.0) * Math::pow(2.0, (double)(e - 127)); }
            if sign == 1 { return 0.0 - v; }
            return v;
        }
        if b == 251 {
            if self.pos + 9 > self.data.len { self.fail("the data ends inside a float"); return 0.0; }
            i64 bits = 0;
            for i = 0 < 8; i++ { bits = (bits << 8) | self.byte_at(self.pos + 1 + i); }
            self.pos += 9;
            return Math::from_bits(bits);
        }
        self.fail("a float was expected, found " + self.kind());
        return 0.0;
    }
    // the next item and everything inside it, written in the diagnostic notation
    String diag_item(self) {
        if !self.ok { return ""; }
        if self.pos >= self.data.len { self.fail("the data ended, an item was expected"); return ""; }
        if self.depth > 64 { self.fail("nesting deeper than 64"); return ""; }
        String k = self.kind();
        if k == "uint" { i64 u = self.uint_bits(); if !self.ok { return ""; } if u < 0 { return CborText::u64_text(u); } return stg(u); }
        if k == "negint" { return stg(self.integer()); }
        if (k == "bytes" || k == "text") && self.byte_at(self.pos) == (self.major() << 5) + 31 {
            i64 mj = self.major();
            self.pos += 1;
            String o = "(_ ";
            i64 cnt = 0;
            while !self.at_break() {
                if !self.ok || self.pos >= self.data.len { self.fail("the data ends inside an indefinite string"); return ""; }
                if (self.byte_at(self.pos) >> 5) != mj || (self.byte_at(self.pos) & 31) == 31 { self.fail("a wrong chunk inside an indefinite string"); return ""; }
                if cnt > 0 { o.append(", "); }
                cnt += 1;
                o.append(self.diag_item());
                if !self.ok { return ""; }
            }
            o.append(")");
            return o;
        }
        if k == "bytes" { String s = self.bytes(); if !self.ok { return ""; } return "h'" + CborText::hex(s) + "'"; }
        if k == "text" { String s = self.text(); if !self.ok { return ""; } return CborText::quote(s); }
        if k == "bool" { if self.boolean() { return "true"; } return "false"; }
        if k == "null" { self.pos += 1; return "null"; }
        if k == "undefined" { self.pos += 1; return "undefined"; }
        if k == "float" {
            double d = self.number();
            if !self.ok { return ""; }
            if Math::is_nan(d) { return "NaN"; }
            if d == Math::inf() { return "Infinity"; }
            if d == 0.0 - Math::inf() { return "-Infinity"; }
            String ds = stg(d);
            bool plain = true;
            for i = 0 < ds.len; i++ { char c = ds[i]; if c == '.' || c == 'e' || c == 'E' { plain = false; } }
            if plain { ds.append(".0"); }
            return ds;
        }
        if k == "simple" {
            i64 b = self.byte_at(self.pos);
            self.pos += 1;
            i64 v = b & 31;
            if v == 24 { if self.pos >= self.data.len { self.fail("the data ends inside a simple value"); return ""; } v = self.byte_at(self.pos); self.pos += 1; }
            else if v > 24 { self.fail("a reserved additional information"); return ""; }
            return "simple(" + stg(v) + ")";
        }
        if k == "tag" {
            i64 t = self.tag();
            if !self.ok { return ""; }
            self.depth += 1;
            String inner = self.diag_item();
            self.depth -= 1;
            return stg(t) + "(" + inner + ")";
        }
        if k == "array" || k == "map" {
            i64 n = 0;
            if k == "array" { n = self.array_len(); } else { n = self.map_len(); }
            if !self.ok { return ""; }
            String o = "[";
            if k == "map" { o = "{"; }
            self.depth += 1;
            if n < 0 {
                o.append("_ ");
                i64 cnt = 0;
                while !self.at_break() {
                    if !self.ok || self.pos >= self.data.len { self.fail("the data ends inside an indefinite item"); return ""; }
                    if cnt > 0 { o.append(", "); }
                    cnt += 1;
                    o.append(self.diag_item());
                    if k == "map" { o.append(": "); o.append(self.diag_item()); }
                    if !self.ok { return ""; }
                }
                self.depth -= 1;
                if k == "map" { o.append("}"); } else { o.append("]"); }
                return o;
            }
            for i = 0 < n; i++ {
                if i > 0 { o.append(", "); }
                o.append(self.diag_item());
                if k == "map" { o.append(": "); o.append(self.diag_item()); }
                if !self.ok { return ""; }
            }
            self.depth -= 1;
            if k == "map" { o.append("}"); } else { o.append("]"); }
            return o;
        }
        self.fail("an unexpected end of the data");
        return "";
    }
    // skips the next item with everything inside it
    void skip(self) { self.diag_item(); }
}

struct Cbor {
    static CborMapBuilder map_builder() { CborMapBuilder m; m.keys = arr(8); m.vals = arr(8); m.made = true; return m; }
    static CborWriter writer() { CborWriter w; w.out = ""; w.made = true; return w; }
    static CborReader reader(String data) { CborReader r; r.data = data + ""; r.pos = 0; r.ok = true; r.error = ""; r.depth = 0; r.big = false; r.allow_big = false; r.made = true; return r; }
    static String hex(String s) { return CborText::hex(s); }
    static String quote(String s) { return CborText::quote(s); }
    static String u64_text(i64 bits) { return CborText::u64_text(bits); }
    // the diagnostic notation of the first item, or "error: ..." (the whole data must be that one item)
    static String diag(String data) {
        CborReader r = Cbor::reader(data);
        String s = r.diag_item();
        if r.ok && !r.done() { r.fail("bytes are left after the item"); }
        String res = s + "";
        if !r.ok { res = "error: " + r.error; }
        r.free();
        return res;
    }
}
