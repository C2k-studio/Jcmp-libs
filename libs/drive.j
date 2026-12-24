// drive 0.1.1 -- the drives of Chemora OS (design 44): the letter before the colon, `h:/docs`, `0:/Download`, `:/x` (home), `r:/`.   #import <drive>
//   using Drive;   // the short form: then write the calls without Drive::   (the full form Drive::name(...) always works)
//   Drive::is_path("h:/docs")        // true: NAME:/... or :/...   (a URL such as https://x is never a drive path)
//   Drive::real("h:/docs")           // the place on this machine ("" when the name is not a drive that exists)
//   Drive::reserved("h")             // true for the names of the system (h s r c t l p d n v), the digits, and f (the old name of h)
//   Drive::name_ok("music")          // a name that a person may make with `drive new`: letters, digits and _, up to 12, not reserved
// h is home (HOME); f is the same for three releases; 0 and u are the storage of the phone; r is the root /; the other drives are
// the lines `NAME /full/path` of the file ~/.cmsh_drives (the file ~/.jsh_drives is read when there is no new one).
#import <stdlib>
struct Drive {
    static bool reserved(String name) {
        if name.len == 0 { return false; }
        if name.len == 1 {
            String sys = "hsrctlpdnvf";
            for i = 0 < sys.len; i++ { if name[0] == sys[i] { return true; } }
        }
        if name[0] >= '0' && name[0] <= '9' { return true; }
        return false;
    }
    static bool name_ok(String name) {
        if name.len == 0 || name.len > 12 { return false; }
        for i = 0 < name.len; i++ {
            char c = name[i];
            bool letter = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_';
            bool digit = c >= '0' && c <= '9';
            if !letter && !digit { return false; }
        }
        return !Drive::reserved(name);
    }
    // NAME:/rest or :/rest, and not a URL (`https://` has two slashes after the colon)
    static bool is_path(String p) {
        i64 c = p.find(":");
        if c < 0 || c > 12 { return false; }
        if p.len < c + 2 || p[c + 1] != '/' { return false; }
        if p.len > c + 2 && p[c + 2] == '/' { return false; }
        for i = 0 < c; i++ { if p[i] == '/' { return false; } }
        return true;
    }
    static String home() {
        Option<String> h = Env::get("HOME");
        if h.is_some() { return h.unwrap(); }
        return "";
    }
    static String phone() {
        if Dir::exists("/storage/emulated/0") { return "/storage/emulated/0"; }
        if Dir::exists("/sdcard") { return "/sdcard"; }
        return "";
    }
    static String user_drive(String name) {
        String file = Drive::home() + "/.cmsh_drives";
        if !Fs::exists(file) { file = Drive::home() + "/.jsh_drives"; }
        if !Fs::exists(file) { return ""; }
        Result<String, Error> r = Fs::read_text(file);
        if r.is_err() { return ""; }
        String[] ls = r.take().split("\n");
        for i = 0 < ls.len; i++ {
            String ln = ls[i].trim();
            if ln.len == 0 || ln[0] == '#' { continue; }
            i64 sp = ln.find(" ");
            if sp <= 0 { continue; }
            if ln.slice(0, sp).trim() == name { return ln.slice(sp + 1, ln.len).trim(); }
        }
        return "";
    }
    static String real(String p) {
        if !Drive::is_path(p) { return ""; }
        i64 c = p.find(":");
        String name = p.slice(0, c);
        String rest = p.slice(c + 2, p.len);
        String base = "";
        if name.len == 0 || name == "h" || name == "f" { base = Drive::home(); }
        else if name == "0" || name == "u" { base = Drive::phone(); }
        else if name == "r" { base = ""; }
        else { base = Drive::user_drive(name); if base.len == 0 { return ""; } }
        if name == "r" { return "/" + rest; }
        if base.len == 0 { return ""; }
        if rest.len == 0 { return base; }
        return base + "/" + rest;
    }
}
