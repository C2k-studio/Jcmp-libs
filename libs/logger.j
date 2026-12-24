// logger 0.1.0 -- logs that a program (and a person) can search: levels, a name, key=value fields, a time, as a line of logfmt or of JSON; to the error output or to a file that is turned over when it is big.   #import <logger>   (license: MPL-2.0)
//   using Logger;   // the short form: then write the calls without Logger::   (the full form Logger::name(...) always works)
//   Logger log = Logger::make("app");              // the name of the part of the program
//   log.info("started");   log.warn("slow");   log.error("failed");   log.debug("detail");        // levels: debug 0, info 1, warn 2, error 3; log.set_level(1) hides debug (the default is 1)
//   log.field("request", "42");                    // from now on every line of this logger carries request=42
//   log.with_kv(2, "disk nearly full", "free_mb", "310");     // one line with a field of its own: level, message, name, value
//   log.json(true);                                // lines as JSON objects, one for each line (logfmt otherwise)
//   log.to_file("app.log", 1000000, 3);            // append to the file instead of stderr; over 1000000 bytes the file becomes app.log.1 (and .1 becomes .2 ... up to 3 old files)
//   ts=2026-12-23T10:15:30.123Z level=info logger=app msg="started" request=42        (logfmt)       {"ts":"2026-12-23T10:15:30.123Z","level":"info","logger":"app","msg":"started","request":"42"}     (JSON)
// The time is UTC from the clock of the machine. In logfmt a key has its spaces, =, quotes, backslashes and control characters changed to _ . A value with a space, a quote, an = or a control character is written in quotes with \" \\ \n \r \t escapes (JSON: also \u00XX); other text is written as it is (UTF-8 stays UTF-8).
// Logger::format(ms, level, name, msg, keys, vals, as_json) gives the line without writing it (for tests and for your own sink). A logger is not safe for two threads writing to the same file at once: use one for each thread.
#import <stdlib>

struct Logger {
    String name;
    i64 lvl;
    bool as_json;
    String path;
    i64 max_bytes;
    i64 keep;
    String[] keys;
    String[] vals;
    bool made;                // false for a value that was moved away (nothing to free)

    static Logger make(String name) {
        Logger l;
        l.name = name + "";
        l.lvl = 1;
        l.as_json = false;
        l.path = "";
        l.max_bytes = 0;
        l.keep = 0;
        l.keys = arr(4);
        l.vals = arr(4);
        l.made = true;
        return l;
    }
    void free(self) {
        if !self.made { return; }
        self.made = false;
        for i = 0 < self.keys.len; i++ { self.keys[i].free(); self.vals[i].free(); }
        self.keys.free(); self.vals.free(); self.name.free(); self.path.free();
    }
    void set_level(self, i64 level) { self.lvl = level; }
    void json(self, bool on) { self.as_json = on; }
    // a field that every following line carries (a second call with the same key changes it)
    void field(self, String key, String value) {
        for i = 0 < self.keys.len; i++ { if self.keys[i] == key { self.vals[i] = value + ""; return; } }
        self.keys.push(key + "");
        self.vals.push(value + "");
    }
    void to_file(self, String path, i64 max_bytes, i64 keep) { self.path = path + ""; self.max_bytes = max_bytes; self.keep = keep; }
    void to_stderr(self) { self.path = ""; }

    static String level_name(i64 l) {
        if l <= 0 { return "debug"; }
        if l == 1 { return "info"; }
        if l == 2 { return "warn"; }
        return "error";
    }
    static String two(i64 n) { if n < 10 { return "0" + stg(n); } return stg(n); }
    // 2026-12-23T10:15:30.123Z from milliseconds since 1970 (UTC)
    static String iso(i64 ms) {
        i64 days = ms / 86400000;
        i64 rem = ms % 86400000;
        if rem < 0 { rem += 86400000; days -= 1; }
        i64 z = days + 719468;
        i64 era = z / 146097;
        if z < 0 { era = (z - 146096) / 146097; }
        i64 doe = z - era * 146097;
        i64 yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;
        i64 y = yoe + era * 400;
        i64 doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
        i64 mp = (5 * doy + 2) / 153;
        i64 d = doy - (153 * mp + 2) / 5 + 1;
        i64 m = mp + 3;
        if m > 12 { m -= 12; }
        if m <= 2 { y += 1; }
        i64 h = rem / 3600000;
        i64 mi = (rem / 60000) % 60;
        i64 s = (rem / 1000) % 60;
        i64 milli = rem % 1000;
        String f = stg(milli);
        while f.len < 3 { f = "0" + f; }
        return stg(y) + "-" + Logger::two(m) + "-" + Logger::two(d) + "T" + Logger::two(h) + ":" + Logger::two(mi) + ":" + Logger::two(s) + "." + f + "Z";
    }
    static bool needs_quotes(String s) {
        if s.len == 0 { return true; }
        for i = 0 < s.len; i++ { char c = s[i]; if c == ' ' || c == '"' || c == '=' || c == '\\' || (c & 255) < 32 || c == 127 { return true; } }
        return false;
    }
    static String quote(String s, bool json) {
        String o = "\"";
        String hex = "0123456789abcdef";
        for i = 0 < s.len; i++ {
            char c = s[i];
            i64 v = c & 255;
            if c == '"' { o.append("\\\""); }
            else if c == '\\' { o.append("\\\\"); }
            else if c == '\n' { o.append("\\n"); }
            else if c == '\r' { o.append("\\r"); }
            else if c == '\t' { o.append("\\t"); }
            else if v < 32 || v == 127 {
                if json { o.append("\\u00"); o.push(hex[v >> 4]); o.push(hex[v & 15]); } else { o.append("\\u00"); o.push(hex[v >> 4]); o.push(hex[v & 15]); }
            }
            else { o.push(c); }
        }
        o.push('"');
        return o;
    }
    // a key in logfmt: a space, =, quote, backslash or control character in it becomes _ (an empty key is _)
    static String key_text(String s) {
        if s.len == 0 { return "_"; }
        String o = "";
        for i = 0 < s.len; i++ { char c = s[i]; if c == ' ' || c == '"' || c == '=' || c == '\\' || (c & 255) < 32 || c == 127 { o.push('_'); } else { o.push(c); } }
        return o;
    }
    static String value_text(String s) { if Logger::needs_quotes(s) { return Logger::quote(s, false); } return s + ""; }
    static String format(i64 ms, i64 level, String name, String msg, String[] keys, String[] vals, bool as_json) {
        String ts = Logger::iso(ms);
        String ln = Logger::level_name(level);
        if as_json {
            String o = "{\"ts\":\"" + ts + "\",\"level\":\"" + ln + "\",\"logger\":" + Logger::quote(name, true) + ",\"msg\":" + Logger::quote(msg, true);
            for i = 0 < keys.len; i++ { o = o + "," + Logger::quote(keys[i], true) + ":" + Logger::quote(vals[i], true); }
            return o + "}";
        }
        String o = "ts=" + ts + " level=" + ln + " logger=" + Logger::value_text(name) + " msg=" + Logger::quote(msg, false);
        for i = 0 < keys.len; i++ { o = o + " " + Logger::key_text(keys[i]) + "=" + Logger::value_text(vals[i]); }
        return o;
    }
    // writes `text` and a new line to the file; first turns the file over when it is over max_bytes
    void sink(self, String line) {
        if self.path.len == 0 { String l = line + "\n"; Sys::write(2, l.c(), l.len); return; }
        if self.max_bytes > 0 {
            i64 st[18];
            if Sys::stat(self.path.c(), @st) == 0 && st[6] >= self.max_bytes {
                if self.keep < 1 { Sys::unlink(self.path.c()); }
                else {
                    String last = self.path + "." + stg(self.keep);
                    Sys::unlink(last.c());
                    i64 i = self.keep - 1;
                    while i >= 1 { String a = self.path + "." + stg(i); String b = self.path + "." + stg(i + 1); Sys::rename(a.c(), b.c()); i -= 1; }
                    String first = self.path + ".1";
                    Sys::rename(self.path.c(), first.c());
                }
            }
        }
        Fs::append_text(self.path, line + "\n");
    }
    void write(self, i64 level, String msg, String[] k2, String[] v2) {
        if level < self.lvl { return; }
        String[] ks = arr(self.keys.len + k2.len + 1);
        String[] vs = arr(self.keys.len + k2.len + 1);
        for i = 0 < self.keys.len; i++ { ks.push(self.keys[i] + ""); vs.push(self.vals[i] + ""); }
        for i = 0 < k2.len; i++ { ks.push(k2[i] + ""); vs.push(v2[i] + ""); }
        self.sink(Logger::format(Time::now_ms(), level, self.name, msg, ks, vs, self.as_json));
        for i = 0 < ks.len; i++ { ks[i].free(); vs[i].free(); }
        ks.free();
        vs.free();
    }
    void with_kv(self, i64 level, String msg, String key, String value) {
        String[] k = arr(1);
        String[] v = arr(1);
        k.push(key + "");
        v.push(value + "");
        self.write(level, msg, k, v);
        k[0].free(); v[0].free(); k.free(); v.free();
    }
    void plain(self, i64 level, String msg) { String[] k = arr(1); String[] v = arr(1); self.write(level, msg, k, v); k.free(); v.free(); }
    void debug(self, String msg) { self.plain(0, msg); }
    void info(self, String msg) { self.plain(1, msg); }
    void warn(self, String msg) { self.plain(2, msg); }
    void error(self, String msg) { self.plain(3, msg); }
}
