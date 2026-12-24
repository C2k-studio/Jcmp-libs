// host 0.1.0 -- the machine your program runs on: details of a file, copy and walk folders, links, permissions, temp files, who and where you are, memory and disk, the cpu.   #import <host>   (license: MPL-2.0)
//   using Host;   // the short form: then write the calls without Host::   (the full form Host::name(...) always works)
//   Result<FileInfo, Error> r = Host::info("notes.txt");   FileInfo f = r.take();       // f.size (bytes), f.mode (e.g. 420 = 0644), f.mtime (seconds since 1970), f.kind ("file", "dir", "other")
//   Host::is_file(p)  Host::is_dir(p)  Host::is_link(p)  Host::mtime(p)  Host::chmod(p, 493)  Host::symlink("target", "name")  Host::read_link(p)
//   Host::copy("a.txt", "b.txt")           // Result: the bytes copied; a file of any content (also bytes 0 and 255)
//   String[] all = Host::walk("project");  // every file under a folder, as paths relative to it, in order, folders first-come (links are not followed)
//   Host::remove_all(p)                    // a file, or a folder with everything in it (links are removed, not followed); refuses "", "/" and "."
//   String d = Host::temp_dir("job");      // a new empty folder under the temp place (TMPDIR or /tmp), "" when it cannot be made; remove it yourself when done
//   Host::pid()  Host::uid()  Host::hostname()  Host::home()  Host::cwd()  Host::kernel()  Host::cpu_count()  Host::mem_total_kb()  Host::mem_available_kb()  Host::uptime_s()  Host::disk_free_kb(path)
// Linux and Android (and what they share): the system numbers come from /proc and /sys, a value that cannot be read is -1 (a number) or "" (a text); nothing stops. On Windows file details work and the /proc ones answer -1 / "".
// Safe by default: every call that can fail gives a Result or an empty / -1 answer; remove_all is the only call that deletes more than one thing and it has the three refusals above.
#import <stdlib>

struct FileInfo {
    i64 size;
    i64 mode;                // the permission bits, 0 .. 4095 (493 is 0755)
    i64 mtime;               // the last change, seconds since 1970
    bool is_file;
    bool is_dir;
}

struct Host {
    static Error fail(i64 e, String what, String path) { return Fs::error(e, what, path); }

    static Result<FileInfo, Error> info(String path) {
        i64 st[18];
        i64 r = Sys::stat(path.c(), @st);
        if r < 0 { return Result<FileInfo, Error>::Err(Host::fail(r, "cannot read the details of ", path)); }
        FileInfo f;
        i64 m = st[STAT_MODE_AT / 8] & 4294967295;
        f.mode = m & 4095;
        f.is_file = (m & 61440) == 32768;
        f.is_dir = (m & 61440) == 16384;
        f.size = st[6];
        f.mtime = st[11];
        return Result<FileInfo, Error>::Ok(f);
    }
    static bool is_file(String path) { Result<FileInfo, Error> r = Host::info(path); switch r { Result::Ok(f): return f.is_file; Result::Err(e): return false; } return false; }
    static bool is_dir(String path) { Result<FileInfo, Error> r = Host::info(path); switch r { Result::Ok(f): return f.is_dir; Result::Err(e): return false; } return false; }
    // the modification time in seconds since 1970, or -1
    static i64 mtime(String path) { Result<FileInfo, Error> r = Host::info(path); switch r { Result::Ok(f): return f.mtime; Result::Err(e): return 0 - 1; } return 0 - 1; }
    static i64 size(String path) { Result<FileInfo, Error> r = Host::info(path); switch r { Result::Ok(f): return f.size; Result::Err(e): return 0 - 1; } return 0 - 1; }
    static i64 mode(String path) { Result<FileInfo, Error> r = Host::info(path); switch r { Result::Ok(f): return f.mode; Result::Err(e): return 0 - 1; } return 0 - 1; }

    static Result<i64, Error> chmod(String path, i64 mode) {
        if mode < 0 || mode > 4095 { return Result<i64, Error>::Err(Error::make(ErrorKind::Invalid, "a mode is 0 .. 4095 (for example 493 for 0755)")); }
        i64 r = Sys::chmod(path.c(), mode);
        if r < 0 { return Result<i64, Error>::Err(Host::fail(r, "cannot change the permissions of ", path)); }
        return Result<i64, Error>::Ok(0);
    }
    // a link called `name` that points to `target` (the target need not exist)
    static Result<i64, Error> symlink(String target, String name) {
        i64 r = Sys::symlink(target.c(), name.c());
        if r < 0 { return Result<i64, Error>::Err(Host::fail(r, "cannot make the link ", name)); }
        return Result<i64, Error>::Ok(0);
    }
    // where a link points to, or "" when the path is not a link
    static String read_link(String path) {
        char buf[4096];
        i64 n = Sys::readlink(path.c(), @buf, 4096);
        String s = "";
        if n > 0 { for i = 0 < n; i++ { s.push(buf[i]); } }
        return s;
    }
    static bool is_link(String path) { return Host::read_link(path).len > 0; }

    // copies the bytes and the permissions; the bytes copied. An existing target is overwritten.
    static Result<i64, Error> copy(String from, String to) {
        i64 a = Sys::open_read(from.c());
        if a < 0 { return Result<i64, Error>::Err(Host::fail(a, "cannot open ", from)); }
        i64 b = Sys::open_write(to.c());
        if b < 0 { Sys::close(a); return Result<i64, Error>::Err(Host::fail(b, "cannot write ", to)); }
        char buf[65536];
        i64 total = 0;
        i64 n = Sys::read(a, @buf, 65536);
        while n > 0 {
            i64 done = 0;
            while done < n {
                char^ p = (char^)@buf;
                i64 w = Sys::write(b, @p[done], n - done);
                if w <= 0 { Sys::close(a); Sys::close(b); return Result<i64, Error>::Err(Host::fail(w, "cannot write ", to)); }
                done += w;
            }
            total += n;
            n = Sys::read(a, @buf, 65536);
        }
        Sys::close(a);
        Sys::close(b);
        if n < 0 { return Result<i64, Error>::Err(Host::fail(n, "cannot read ", from)); }
        i64 m = Host::mode(from);
        if m >= 0 { Sys::chmod(to.c(), m); }
        return Result<i64, Error>::Ok(total);
    }

    static void walk_into(String root, String rel, String[] out) {
        String here = root;
        if rel.len > 0 { here = Path::join(root, rel); }
        Result<String[], Error> r = Dir::list(here);
        switch r {
            Result::Ok(names): {
                for i = 0 < names.len; i++ {
                    String sub = names[i];
                    if rel.len > 0 { sub = rel + "/" + names[i]; }
                    String full = Path::join(root, sub);
                    if Host::is_dir(full) && !Host::is_link(full) { Host::walk_into(root, sub, out); } else { out.push(sub); }
                }
            }
            Result::Err(e): { }
        }
    }
    // every file (and link, and other thing) under a folder, as a path relative to it, folders in the order of their names; a link to a folder is listed, not entered
    static String[] walk(String root) {
        String[] out = arr(16);
        Host::walk_into(root, "", out);
        return out;
    }

    // a file, a link, or a folder with all that is in it. Refuses "", "/", "." and "..": false.
    static bool remove_all(String path) {
        if path.len == 0 || path == "/" || path == "." || path == ".." || path == "./" { return false; }
        if Host::is_link(path) { return Sys::unlink(path.c()) == 0; }
        if Host::is_dir(path) {
            Result<String[], Error> r = Dir::list(path);
            switch r {
                Result::Ok(names): { for i = 0 < names.len; i++ { Host::remove_all(Path::join(path, names[i])); } }
                Result::Err(e): { }
            }
            return Sys::rmdir(path.c()) == 0;
        }
        return Sys::unlink(path.c()) == 0;
    }

    static String env_or(String name, String fallback) {
        Option<String> v = Env::get(name);
        switch v { Option::Some(s): { if s.len > 0 { return s; } } Option::None: { } }
        return fallback;
    }
    static String home() { return Host::env_or("HOME", ""); }
    static String cwd() { Result<String, Error> r = Dir::current(); switch r { Result::Ok(s): return s; Result::Err(e): return ""; } return ""; }
    static i64 pid() { return Sys::getpid(); }
    static i64 uid() { return Sys::user_id(); }
    static i64 gid() { return Sys::group_id(); }

    static String temp_dir(String prefix) {
        String base = Host::env_or("TMPDIR", "/tmp");
        i64 ts[2];
        Sys::clock_gettime(1, @ts);
        for attempt = 0 < 20; attempt++ {
            String p = Path::join(base, prefix + "-" + stg(Host::pid()) + "-" + stg((ts[1] / 1000 + attempt * 7919) % 1000000));
            Result<i64, Error> r = Dir::make(p);
            if r.is_ok() { return p; }
        }
        return "";
    }

    static String proc_text(String path) {
        Result<String, Error> r = Fs::read_text(path);
        switch r { Result::Ok(s): return s; Result::Err(e): return ""; }
        return "";
    }
    // the number after a name such as "MemTotal:" in a text of lines "Name:   123 kB", or -1
    static i64 field(String text, String name) {
        String[] ls = text.split("\n");
        for i = 0 < ls.len; i++ {
            if ls[i].starts_with(name) {
                String rest = ls[i].slice(name.len, ls[i].len).trim();
                String num = "";
                for k = 0 < rest.len; k++ { if rest[k] >= '0' && rest[k] <= '9' { num.push(rest[k]); } else { break; } }
                if num.len > 0 { return num.to_int(); }
            }
        }
        return 0 - 1;
    }
    static i64 mem_total_kb() { return Host::field(Host::proc_text("/proc/meminfo"), "MemTotal:"); }
    static i64 mem_available_kb() { return Host::field(Host::proc_text("/proc/meminfo"), "MemAvailable:"); }
    // seconds since the machine started, or -1
    static i64 uptime_s() {
        String t = Host::proc_text("/proc/uptime");
        String num = "";
        for k = 0 < t.len; k++ { if t[k] >= '0' && t[k] <= '9' { num.push(t[k]); } else { break; } }
        if num.len == 0 { return 0 - 1; }
        return num.to_int();
    }
    static String hostname() {
        String h = Host::proc_text("/proc/sys/kernel/hostname").trim();
        if h.len == 0 { h = Host::proc_text("/etc/hostname").trim(); }
        return h;
    }
    // "Linux 4.14.116" (the system and its release), or ""
    static String kernel() {
        String a = Host::proc_text("/proc/sys/kernel/ostype").trim();
        String b = Host::proc_text("/proc/sys/kernel/osrelease").trim();
        if a.len == 0 { return ""; }
        return a + " " + b;
    }
    // the processors that are on (from the list in /sys such as "0-7" or "0,2-3"), or -1
    static i64 cpu_count() {
        String t = Host::proc_text("/sys/devices/system/cpu/online").trim();
        if t.len == 0 {
            String c = Host::proc_text("/proc/cpuinfo");
            String[] ls = c.split("\n");
            i64 n = 0;
            for i = 0 < ls.len; i++ { if ls[i].starts_with("processor") { n += 1; } }
            if n == 0 { return 0 - 1; }
            return n;
        }
        i64 total = 0;
        String[] parts = t.split(",");
        for i = 0 < parts.len; i++ {
            String[] ab = parts[i].split("-");
            if ab.len == 2 { total += ab[1].to_int() - ab[0].to_int() + 1; } else { total += 1; }
        }
        return total;
    }
    // the free space (for a program that is not root) of the file system of a path, in KB, or -1
    static i64 disk_free_kb(String path) {
        i64 b[16];
        if Sys::disk_info(path.c(), @b) < 0 { return 0 - 1; }
        return b[1] * b[4] / 1024;
    }
}
