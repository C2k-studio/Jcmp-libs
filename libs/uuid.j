// uuid 0.2.0 -- identifiers for saved things that must not clash: random (4), from a name (3, 5), sortable by time (7).   #import <uuid>   (license: MPL-2.0)
//   using Uuid;   // the short form: then write the calls without Uuid::   (the full form Uuid::name(...) always works)
//   String id = Uuid::v4();                      // from the random bytes of the system
//   String same = Uuid::from_seed(42);           // the same seed, the same id (for tests and worlds; not secret)
//   bool ok = Uuid::valid(text);
//   String a = Uuid::v5(Uuid::ns_dns(), "example.org");   // aad03681-8b63-5304-89e0-8ca8f49461b5: the same name, the same id (v3 is the same with MD5)   needs <digest>
//   String t = Uuid::v7();   Uuid::time_ms(t);   Uuid::version(t);   // sortable by time: a later id sorts later as text; the time is in the first 48 bits   Uuid::v7_at(ms, seed) for tests
#import <stdlib>
#import <digest>

struct Uuid {
    static String format(char^ b) {
        String hex = "0123456789abcdef";
        String r = "";
        b[6] = (char)(((b[6] & 255) & 15) | 64);
        b[8] = (char)(((b[8] & 255) & 63) | 128);
        for i = 0 < 16; i++ {
            if i == 4 || i == 6 || i == 8 || i == 10 { r.push('-'); }
            i64 v = b[i] & 255;
            r.push(hex[v >> 4]);
            r.push(hex[v & 15]);
        }
        return r;
    }
    static String v4() {
        char b[16];
        i64 fd = Sys::open_read("/dev/urandom");
        i64 got = 0;
        if fd >= 0 { got = Sys::read(fd, @b, 16); Sys::close(fd); }
        if got != 16 { throw "uuid: no random bytes"; }
        return Uuid::format(@b);
    }
    static String from_seed(i64 seed) {
        char b[16];
        i64 s = seed;
        for i = 0 < 16; i++ {
            s = (s * 1103515245 + 12345) & 2147483647;
            b[i] = (char)((s >> 16) & 255);
        }
        return Uuid::format(@b);
    }
    static bool valid(String s) {
        if s.len != 36 { return false; }
        for i = 0 < 36; i++ {
            char c = s[i];
            if i == 8 || i == 13 || i == 18 || i == 23 { if c != '-' { return false; } continue; }
            if !((c >= '0' && c <= '9') || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F')) { return false; }
        }
        return true;
    }

    // ---- 0.2.0 ----
    static i64 hexval(char c) {
        if c >= '0' && c <= '9' { return c - '0'; }
        if c >= 'a' && c <= 'f' { return c - 'a' + 10; }
        if c >= 'A' && c <= 'F' { return c - 'A' + 10; }
        return 0 - 1;
    }
    // the 16 bytes of an id as a String of 16 characters, or "" when the text is not an id
    static String bytes_of(String id) {
        if !Uuid::valid(id) { return ""; }
        String o = "";
        i64 at = 0;
        while at < 36 {
            if id[at] == '-' { at += 1; continue; }
            o.push((char)(Uuid::hexval(id[at]) * 16 + Uuid::hexval(id[at + 1])));
            at += 2;
        }
        return o;
    }
    // 16 bytes with the version and the variant bits set, written as text
    static String with_version(char^ b, i64 ver) {
        b[6] = (char)(((b[6] & 255) & 15) | (ver << 4));
        b[8] = (char)(((b[8] & 255) & 63) | 128);
        String hex = "0123456789abcdef";
        String r = "";
        for i = 0 < 16; i++ {
            if i == 4 || i == 6 || i == 8 || i == 10 { r.push('-'); }
            i64 v = b[i] & 255;
            r.push(hex[v >> 4]);
            r.push(hex[v & 15]);
        }
        return r;
    }
    static String ns_dns() { return "6ba7b810-9dad-11d1-80b4-00c04fd430c8"; }
    static String ns_url() { return "6ba7b811-9dad-11d1-80b4-00c04fd430c8"; }
    static String ns_oid() { return "6ba7b812-9dad-11d1-80b4-00c04fd430c8"; }
    static String ns_x500() { return "6ba7b814-9dad-11d1-80b4-00c04fd430c8"; }
    // the id that a name has in a namespace (version 5: SHA-1; version 3: MD5): the same name always gives the same id, on every machine. "" when the namespace is not an id.
    static String named(String ns, String name, bool sha1) {
        String nb = Uuid::bytes_of(ns);
        if nb.len != 16 { return ""; }
        String msg = nb + name;
        String h = "";
        if sha1 { h = Sha1::hex(msg); } else { h = Md5::hex(msg); }
        char b[16];
        for i = 0 < 16; i++ { b[i] = (char)(Uuid::hexval(h[2 * i]) * 16 + Uuid::hexval(h[2 * i + 1])); }
        if sha1 { return Uuid::with_version(@b, 5); }
        return Uuid::with_version(@b, 3);
    }
    static String v5(String ns, String name) { return Uuid::named(ns, name, true); }
    static String v3(String ns, String name) { return Uuid::named(ns, name, false); }
    // version 7: the time in milliseconds in the first 48 bits, then random bits: ids made later sort later as text. `seed` makes the random part the same each time (for tests).
    static String v7_at(i64 ms, i64 seed) {
        char b[16];
        for i = 0 < 6; i++ { b[i] = (char)((ms >> (8 * (5 - i))) & 255); }
        i64 s = seed;
        for i = 6 < 16; i++ {
            s = (s * 1103515245 + 12345) & 2147483647;
            b[i] = (char)((s >> 16) & 255);
        }
        return Uuid::with_version(@b, 7);
    }
    static String v7() {
        char r[10];
        i64 fd = Sys::open_read("/dev/urandom");
        i64 got = 0;
        if fd >= 0 { got = Sys::read(fd, @r, 10); Sys::close(fd); }
        if got != 10 { throw "uuid: no random bytes"; }
        char b[16];
        i64 ms = Time::now_ms();
        for i = 0 < 6; i++ { b[i] = (char)((ms >> (8 * (5 - i))) & 255); }
        for i = 0 < 10; i++ { b[6 + i] = r[i]; }
        return Uuid::with_version(@b, 7);
    }
    // the version number of an id (the first digit of the third group), or -1 when it is not an id
    static i64 version(String id) { if !Uuid::valid(id) { return 0 - 1; } return Uuid::hexval(id[14]); }
    // the time of a version 7 id in milliseconds since 1970, or -1 when it is not one
    static i64 time_ms(String id) {
        if Uuid::version(id) != 7 { return 0 - 1; }
        String b = Uuid::bytes_of(id);
        i64 ms = 0;
        for i = 0 < 6; i++ { ms = ms * 256 + (b[i] & 255); }
        return ms;
    }
}
