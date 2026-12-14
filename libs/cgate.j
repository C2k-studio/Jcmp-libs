// cgate 0.1.0 -- libcgate: the way in and out of the machine to the network (the library under the tool cgate; cnf and the others use it too).   #import <cgate>
//   Cgate::get(spec, to, quiet)       // fetch to the file `to` ("-" = the screen); spec = one address, or several parted by | (mirrors): the first that works
//   Cgate::text(spec)                 // the answer as a String (Result): mirrors are tried in order
//   Cgate::fresh(spec, to, max_age)   // fetch only when the file `to` is missing or older than max_age seconds (a cached index), true when `to` is good
//   Cgate::raw(url)                   // a github.com/USER/REPO/blob/REF/PATH page becomes its raw file address
//   Cgate::name_of(url)               // the file name for an address: the last part of the path, without ? and #; index.html when there is none
// One process: the first mirror that answers is remembered for the next calls (Cgate::last_ok), so the nearest one is asked first.
// http:// and https:// are fetched by the language itself (TLS 1.3 with the check of the certificate); other addresses (file://, ftp://) and a
// server with an older TLS go to curl, or wget when there is no curl. Not in this version: parallel downloads, a kept connection (planned).
#import <stdlib>
String g_cgate_last_ok;
i64 g_cgate_has_ok;                       // 1 when g_cgate_last_ok holds an address (a global String starts as null)
struct Cgate {
    static bool is_tty() { return Sys::isatty(2) == 0; }
    static i64 run_prog(String cmd, String[] args) {
        switch Proc::run(cmd, args) {
            Result::Ok(code): return code;
            Result::Err(e): return 127;
        }
        return 127;
    }
    static String raw(String u) {
        String p = "https://github.com/";
        if !u.starts_with(p) { return u; }
        String[] w = u.slice(p.len, u.len).split("/");
        if w.len < 5 || w[2] != "blob" { return u; }
        String r = "https://raw.githubusercontent.com/" + w[0] + "/" + w[1] + "/" + w[3];
        for i in 4..w.len { r = r + "/" + w[i]; }
        return r;
    }
    static String name_of(String url) {
        String u = url;
        i64 q = u.find("?");
        if q >= 0 { u = u.slice(0, q); }
        i64 h = u.find("#");
        if h >= 0 { u = u.slice(0, h); }
        i64 s = u.find("://");
        i64 start = 0;
        if s >= 0 { start = s + 3; }
        i64 last = 0 - 1;
        for i in start..u.len { if u[i] == '/' { last = i; } }
        if last < 0 || last + 1 >= u.len { return "index.html"; }
        return u.slice(last + 1, u.len);
    }
    static bool security_refusal(String why) {
        return why.contains("certificate") || why.contains("not trusted") || why.contains("did not prove");
    }
    static bool put_in_place(String part, String to) {
        if Sys::rename(part.c(), to.c()) < 0 { Sys::unlink(part.c()); return false; }
        return true;
    }
    static bool external(String address, String to, bool quiet) {
        bool show = !quiet && Cgate::is_tty() && to != "-";
        String target = to + ".part";
        String[] a = arr(0);
        a.push("-fL");
        if show { a.push("--progress-bar"); } else { a.push("-sS"); }
        if to != "-" { a.push("-o"); a.push(target); }
        a.push(address);
        i64 code = Cgate::run_prog("curl", a);
        if code == 127 {
            String[] w = arr(0);
            if !show { w.push("-q"); }
            w.push("-O");
            if to == "-" { w.push("-"); } else { w.push(target); }
            w.push(address);
            code = Cgate::run_prog("wget", w);
        }
        if code != 0 {
            if to != "-" { Sys::unlink(target.c()); }
            return false;
        }
        if to == "-" { return true; }
        return Cgate::put_in_place(target, to);
    }
    static bool one(String address, String to, bool quiet) {
        String native_err = "";
        if address.starts_with("http://") || address.starts_with("https://") {
            if to == "-" {
                switch Net::http.try_get(address) {
                    Result::Ok(body): { Sys::write(1, body.c(), body.len); return true; }
                    Result::Err(e): { native_err = e.message; }
                }
            } else {
                i64 show = 1;
                if quiet { show = 0; }
                switch Net::http.try_download(address, to, show) {
                    Result::Ok(n): { return true; }
                    Result::Err(e): { native_err = e.message; }
                }
            }
            if native_err.starts_with("HTTP ") || Cgate::security_refusal(native_err) { return false; }
        }
        return Cgate::external(address, to, quiet);
    }
    // the mirrors of a spec in the order to ask: the one that answered last first
    static String[] order(String spec) {
        String[] list = spec.split("|");
        String[] out = arr(list.len + 1);
        String first = "";
        if g_cgate_has_ok == 1 { first = g_cgate_last_ok; }
        for i in 0..list.len { String m = list[i].trim(); if m.len > 0 && m == first { out.push(m + ""); } }
        for i in 0..list.len { String m = list[i].trim(); if m.len > 0 && m != first { out.push(m + ""); } }
        return out;
    }
    static bool get(String spec, String to, bool quiet) {
        String[] list = Cgate::order(Cgate::raw(spec));
        for i in 0..list.len {
            if Cgate::one(list[i], to, quiet) { g_cgate_last_ok = list[i] + ""; g_cgate_has_ok = 1; return true; }
        }
        return false;
    }
    static Result<String, Error> text(String spec) {
        String[] list = Cgate::order(Cgate::raw(spec));
        String why = "no address";
        for i in 0..list.len {
            if list[i].starts_with("http://") || list[i].starts_with("https://") {
                switch Net::http.try_get(list[i]) {
                    Result::Ok(body): { g_cgate_last_ok = list[i] + ""; g_cgate_has_ok = 1; return Result<String, Error>::Ok(body); }
                    Result::Err(e): { why = e.message; }
                }
            }
        }
        return Result<String, Error>::Err(Error::make(ErrorKind::Io, why));
    }
    static i64 mtime(String path) {
        char st[128];
        if Sys::stat(path.c(), @st) != 0 { return 0; }
        i64 t = 0;
        for i in 0..8 { t = t | ((st[88 + i] & 255) << (8 * i)); }
        return t;
    }
    static bool fresh(String spec, String to, i64 max_age) {
        i64 m = Cgate::mtime(to);
        if m > 0 && Time::now_ms() / 1000 - m < max_age { return true; }
        return Cgate::get(spec, to, true);
    }
}
