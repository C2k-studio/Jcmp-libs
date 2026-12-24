// msgpack 0.1.0 -- MessagePack: write nil, booleans, integers (the shortest form), floats, strings, binary, arrays, maps and extension values; read them back; print any value as text.   #import <msgpack>   (license: MPL-2.0)
//   using Msgpack;   // the short form: then write the calls without Msgpack::   (the full form Msgpack::name(...) always works)
//   MsgpackWriter w = Msgpack::writer();   w.map(2);   w.str("compact");  w.boolean(true);   w.str("schema");  w.integer(0);   String b = w.take();     // 82 a7 compact c3 a6 schema 00
//   MsgpackReader r = Msgpack::reader(b);   i64 n = r.map_len();   String k = r.str();   bool v = r.boolean();         // r.ok is false after the first error (r.error says why)
//   String t = Msgpack::show(b);         // {"compact": true, "schema": 0}
//   w: nil() boolean(b) integer(v) uint64_bits(bits) number(d) float64(d) str(s) bin(s) array(n) map(n) ext(type, s)      r: kind() integer() number() str() bin() array_len() map_len() ext() boolean() is_nil() skip() done()
// kind() says what comes next: "nil" "bool" "int" "uint64" "float" "str" "bin" "array" "map" "ext" or "end". A number of 2^63 or more has kind "uint64": read it with uint64_bits() (the 64 bits in an i64).
// Strings are checked to be well-formed UTF-8 when read; lengths are checked against the bytes left; the depth limit is 64. Not here: the timestamp extension as a date (read it as ext -1 and its bytes), map key order.
#import <stdlib>

struct MsgpackWriter {
    String out;
    bool made;
    void free(self) { if !self.made { return; } self.made = false; self.out.free(); }
    void put(self, i64 b) { self.out.push((char)(b & 255)); }
    void be(self, i64 v, i64 n) { for i = 0 < n; i++ { self.put(v >> (8 * (n - 1 - i))); } }
    void nil(self) { self.put(192); }
    void boolean(self, bool b) { if b { self.put(195); } else { self.put(194); } }
    void integer(self, i64 v) {
        if v >= 0 {
            if v < 128 { self.put(v); }
            else if v < 256 { self.put(204); self.put(v); }
            else if v < 65536 { self.put(205); self.be(v, 2); }
            else if v < 4294967296 { self.put(206); self.be(v, 4); }
            else { self.put(207); self.be(v, 8); }
            return;
        }
        if v >= 0 - 32 { self.put(v); }
        else if v >= 0 - 128 { self.put(208); self.put(v); }
        else if v >= 0 - 32768 { self.put(209); self.be(v, 2); }
        else if v >= 0 - 2147483648 { self.put(210); self.be(v, 4); }
        else { self.put(211); self.be(v, 8); }
    }
    // an unsigned number of 2^63 or more, given as its 64 bits
    void uint64_bits(self, i64 bits) { self.put(207); self.be(bits, 8); }
    void float64(self, double d) { self.put(203); self.be(Math::to_bits(d), 8); }
    // a float: 32 bits when that holds the number exactly, else 64
    void number(self, double d) {
        i64 b = Math::to_bits(d);
        i64 e = (b >> 52) & 2047;
        i64 m = b & 4503599627370495;
        i64 E = e - 1023;
        i64 sign = (b >> 63) & 1;
        if e == 0 && m == 0 { self.put(202); self.be(sign << 31, 4); return; }
        if e != 0 && e != 2047 && E >= 0 - 126 && E <= 127 && (m & 536870911) == 0 {
            self.put(202); self.be((sign << 31) | ((E + 127) << 23) | (m >> 29), 4);
            return;
        }
        if e == 2047 && m == 0 { self.put(202); self.be((sign << 31) | 2139095040, 4); return; }
        self.float64(d);
    }
    void head(self, i64 fix, i64 fixmax, i64 c8, i64 c16, i64 c32, i64 n) {
        if fix >= 0 && n <= fixmax { self.put(fix + n); }
        else if c8 >= 0 && n < 256 { self.put(c8); self.put(n); }
        else if n < 65536 { self.put(c16); self.be(n, 2); }
        else { self.put(c32); self.be(n, 4); }
    }
    void str(self, String s) { self.head(160, 31, 217, 218, 219, s.len); self.out.append(s); }
    void bin(self, String s) { self.head(0 - 1, 0, 196, 197, 198, s.len); self.out.append(s); }
    void array(self, i64 n) { self.head(144, 15, 0 - 1, 220, 221, n); }
    void map(self, i64 n) { self.head(128, 15, 0 - 1, 222, 223, n); }
    void ext(self, i64 type, String s) {
        i64 n = s.len;
        if n == 1 { self.put(212); } else if n == 2 { self.put(213); } else if n == 4 { self.put(214); } else if n == 8 { self.put(215); } else if n == 16 { self.put(216); }
        else if n < 256 { self.put(199); self.put(n); }
        else if n < 65536 { self.put(200); self.be(n, 2); }
        else { self.put(201); self.be(n, 4); }
        self.put(type);
        self.out.append(s);
    }
    String take(self) { String s = self.out + ""; self.out.clear(); return s; }
}

struct MsgpackText {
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
    static bool valid_utf8(String s) {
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
            if i + n >= s.len { return false; }
            i64 cp = c & (127 >> (n + 1));
            for k = 1 < n + 1; k++ { i64 d = s[i + k] & 255; if (d & 192) != 128 { return false; } cp = (cp << 6) | (d & 63); }
            if cp < lo || cp > 1114111 || (cp >= 55296 && cp <= 57343) { return false; }
            i += n + 1;
        }
        return true;
    }
    static String u64_text(i64 bits) {
        if bits >= 0 { return stg(bits); }
        i64 q = (bits >> 1 & 9223372036854775807) / 5;
        i64 r = bits - q * 10;
        return stg(q) + stg(r);
    }
}

struct MsgpackReader {
    String data;
    i64 pos;
    bool ok;
    String error;
    i64 depth;
    bool made;
    void free(self) { if !self.made { return; } self.made = false; self.data.free(); self.error.free(); }
    bool fail(self, String why) { if self.ok { self.ok = false; self.error = why + " (at byte " + stg(self.pos) + ")"; } return false; }
    bool done(self) { return self.pos >= self.data.len; }
    i64 byte_at(self, i64 i) { return self.data[i] & 255; }
    String kind(self) {
        if self.pos >= self.data.len { return "end"; }
        i64 b = self.byte_at(self.pos);
        if b < 128 || b >= 224 || (b >= 204 && b <= 206) || (b >= 208 && b <= 210) { return "int"; }
        if b == 207 { if self.pos + 9 <= self.data.len && (self.byte_at(self.pos + 1) & 128) != 0 { return "uint64"; } return "int"; }
        if b == 211 { return "int"; }
        if b >= 128 && b <= 143 { return "map"; }
        if b >= 144 && b <= 159 { return "array"; }
        if (b >= 160 && b <= 191) || (b >= 217 && b <= 219) { return "str"; }
        if b >= 196 && b <= 198 { return "bin"; }
        if b == 192 { return "nil"; }
        if b == 194 || b == 195 { return "bool"; }
        if b == 202 || b == 203 { return "float"; }
        if (b >= 212 && b <= 216) || (b >= 199 && b <= 201) { return "ext"; }
        if b == 222 || b == 223 { return "map"; }
        if b == 220 || b == 221 { return "array"; }
        return "reserved";
    }
    // n bytes, big endian, after the first byte (the first byte is passed); -1 on a short data (and the error)
    i64 be(self, i64 n) {
        if self.pos + n > self.data.len { self.fail("the data ends inside a number"); return 0 - 1; }
        i64 v = 0;
        for i = 0 < n; i++ { v = (v << 8) | self.byte_at(self.pos + i); }
        self.pos += n;
        return v;
    }
    i64 signed(self, i64 v, i64 bits) { if bits < 64 && v >= (1 << (bits - 1)) { return v - (1 << bits); } return v; }
    i64 uint64_bits(self) {
        if !self.ok { return 0; }
        if self.pos >= self.data.len || self.byte_at(self.pos) != 207 { self.fail("a uint64 was expected, found " + self.kind()); return 0; }
        self.pos += 1;
        return self.be(8);
    }
    i64 integer(self) {
        if !self.ok { return 0; }
        if self.pos >= self.data.len { self.fail("the data ended, an integer was expected"); return 0; }
        i64 b = self.byte_at(self.pos);
        if b < 128 { self.pos += 1; return b; }
        if b >= 224 { self.pos += 1; return b - 256; }
        i64 n = 0;
        i64 sg = 0;
        if b == 204 { n = 1; } else if b == 205 { n = 2; } else if b == 206 { n = 4; } else if b == 207 { n = 8; }
        else if b == 208 { n = 1; sg = 8; } else if b == 209 { n = 2; sg = 16; } else if b == 210 { n = 4; sg = 32; } else if b == 211 { n = 8; sg = 64; }
        else { self.fail("an integer was expected, found " + self.kind()); return 0; }
        self.pos += 1;
        i64 v = self.be(n);
        if !self.ok { return 0; }
        if b == 207 && v < 0 { self.fail("a number of 2^63 or more: read it with uint64_bits()"); return 0; }
        if sg > 0 { return self.signed(v, sg); }
        return v;
    }
    bool boolean(self) {
        if !self.ok { return false; }
        if self.pos < self.data.len { i64 b = self.byte_at(self.pos); if b == 194 || b == 195 { self.pos += 1; return b == 195; } }
        self.fail("a boolean was expected, found " + self.kind());
        return false;
    }
    bool is_nil(self) { if self.pos < self.data.len && self.byte_at(self.pos) == 192 { self.pos += 1; return true; } return false; }
    double number(self) {
        if !self.ok { return 0.0; }
        if self.pos >= self.data.len { self.fail("the data ended, a float was expected"); return 0.0; }
        i64 b = self.byte_at(self.pos);
        if b == 203 { self.pos += 1; i64 bits = self.be(8); if !self.ok { return 0.0; } return Math::from_bits(bits); }
        if b == 202 {
            self.pos += 1;
            i64 s = self.be(4);
            if !self.ok { return 0.0; }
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
        self.fail("a float was expected, found " + self.kind());
        return 0.0;
    }
    // the length in the head of a str, bin, array or map; `which`: 0 str, 1 bin, 2 array, 3 map, 4 ext; -1 and the error when it is another type
    i64 length(self, i64 which, String what) {
        if !self.ok { return 0 - 1; }
        if self.pos >= self.data.len { self.fail("the data ended, " + what + " was expected"); return 0 - 1; }
        i64 b = self.byte_at(self.pos);
        i64 n = 0 - 1;
        i64 w = 0;
        if which == 0 { if b >= 160 && b <= 191 { n = b - 160; } else if b == 217 { w = 1; } else if b == 218 { w = 2; } else if b == 219 { w = 4; } }
        if which == 1 { if b == 196 { w = 1; } else if b == 197 { w = 2; } else if b == 198 { w = 4; } }
        if which == 2 { if b >= 144 && b <= 159 { n = b - 144; } else if b == 220 { w = 2; } else if b == 221 { w = 4; } }
        if which == 3 { if b >= 128 && b <= 143 { n = b - 128; } else if b == 222 { w = 2; } else if b == 223 { w = 4; } }
        if which == 4 { if b >= 212 && b <= 216 { n = 1 << (b - 212); } else if b == 199 { w = 1; } else if b == 200 { w = 2; } else if b == 201 { w = 4; } }
        if n < 0 && w == 0 { self.fail(what + " was expected, found " + self.kind()); return 0 - 1; }
        self.pos += 1;
        if w > 0 { n = self.be(w); if !self.ok { return 0 - 1; } }
        return n;
    }
    String str(self) {
        i64 n = self.length(0, "a string");
        if n < 0 { return ""; }
        if self.pos + n > self.data.len { self.fail("the data ends inside a string"); return ""; }
        String s = self.data.slice(self.pos, self.pos + n);
        self.pos += n;
        if !MsgpackText::valid_utf8(s) { self.fail("the string is not valid UTF-8"); return ""; }
        return s;
    }
    String bin(self) {
        i64 n = self.length(1, "a binary value");
        if n < 0 { return ""; }
        if self.pos + n > self.data.len { self.fail("the data ends inside a binary value"); return ""; }
        String s = self.data.slice(self.pos, self.pos + n);
        self.pos += n;
        return s;
    }
    i64 array_len(self) { i64 n = self.length(2, "an array"); if n > self.data.len - self.pos { self.fail("an array longer than the data"); return 0; } if n < 0 { return 0; } return n; }
    i64 map_len(self) { i64 n = self.length(3, "a map"); if n > self.data.len - self.pos { self.fail("a map longer than the data"); return 0; } if n < 0 { return 0; } return n; }
    // an extension value: the type is stored where `type` points (i64 t = 0; r.ext(@t)), the bytes are returned
    String ext(self, i64^ type) {
        i64 n = self.length(4, "an extension value");
        if n < 0 { return ""; }
        if self.pos + 1 + n > self.data.len { self.fail("the data ends inside an extension value"); return ""; }
        type^ = self.signed(self.byte_at(self.pos), 8);
        String s = self.data.slice(self.pos + 1, self.pos + 1 + n);
        self.pos += 1 + n;
        return s;
    }
    String show_item(self) {
        if !self.ok { return ""; }
        if self.pos >= self.data.len { self.fail("the data ended, a value was expected"); return ""; }
        if self.depth > 64 { self.fail("nesting deeper than 64"); return ""; }
        String k = self.kind();
        if k == "int" { return stg(self.integer()); }
        if k == "uint64" { i64 u = self.uint64_bits(); if !self.ok { return ""; } return MsgpackText::u64_text(u); }
        if k == "nil" { self.pos += 1; return "null"; }
        if k == "bool" { if self.boolean() { return "true"; } return "false"; }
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
        if k == "str" { String s = self.str(); if !self.ok { return ""; } return MsgpackText::quote(s); }
        if k == "bin" { String s = self.bin(); if !self.ok { return ""; } return "h'" + MsgpackText::hex(s) + "'"; }
        if k == "ext" {
            i64 ty = 0;
            String s = self.ext(@ty);
            if !self.ok { return ""; }
            return "ext(" + stg(ty) + ", h'" + MsgpackText::hex(s) + "')";
        }
        if k == "array" || k == "map" {
            i64 n = 0;
            if k == "array" { n = self.array_len(); } else { n = self.map_len(); }
            if !self.ok { return ""; }
            String o = "[";
            if k == "map" { o = "{"; }
            self.depth += 1;
            for i = 0 < n; i++ {
                if i > 0 { o.append(", "); }
                o.append(self.show_item());
                if k == "map" { o.append(": "); o.append(self.show_item()); }
                if !self.ok { return ""; }
            }
            self.depth -= 1;
            if k == "map" { o.append("}"); } else { o.append("]"); }
            return o;
        }
        self.fail("a reserved byte");
        return "";
    }
    void skip(self) { self.show_item(); }
}

struct Msgpack {
    static MsgpackWriter writer() { MsgpackWriter w; w.out = ""; w.made = true; return w; }
    static MsgpackReader reader(String data) { MsgpackReader r; r.data = data + ""; r.pos = 0; r.ok = true; r.error = ""; r.depth = 0; r.made = true; return r; }
    static String hex(String s) { return MsgpackText::hex(s); }
    // the first value as text, JSON-like ("h'..'" for binary), or "error: ..." (the whole data must be that one value)
    static String show(String data) {
        MsgpackReader r = Msgpack::reader(data);
        String s = r.show_item();
        if r.ok && !r.done() { r.fail("bytes are left after the value"); }
        String res = s + "";
        if !r.ok { res = "error: " + r.error; }
        r.free();
        return res;
    }
}
