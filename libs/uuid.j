// uuid 0.1.1 -- random identifiers (version 4) for saved things that must not clash.   #import <uuid>   (license: MPL-2.0)
//   using Uuid;   // the short form: then write the calls without Uuid::   (the full form Uuid::name(...) always works)
//   String id = Uuid::v4();                      // from the random bytes of the system
//   String same = Uuid::from_seed(42);           // the same seed, the same id (for tests and worlds; not secret)
//   bool ok = Uuid::valid(text);
#import <stdlib>

struct Uuid {
    static String format(char^ b) {
        String hex = "0123456789abcdef";
        String r = "";
        b[6] = (char)(((b[6] & 255) & 15) | 64);
        b[8] = (char)(((b[8] & 255) & 63) | 128);
        for i in 0..16 {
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
        for i in 0..16 {
            s = (s * 1103515245 + 12345) & 2147483647;
            b[i] = (char)((s >> 16) & 255);
        }
        return Uuid::format(@b);
    }
    static bool valid(String s) {
        if s.len != 36 { return false; }
        for i in 0..36 {
            char c = s[i];
            if i == 8 || i == 13 || i == 18 || i == 23 { if c != '-' { return false; } continue; }
            if !((c >= '0' && c <= '9') || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F')) { return false; }
        }
        return true;
    }
}
