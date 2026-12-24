// cgate 0.7.1 -- libcgate: the way in and out of the machine to the network (the library under the tool cgate; cnf and the others use it too).   #import <cgate>
//   using Cgate;   // the short form: then write the calls without Cgate::   (the full form Cgate::name(...) always works)
//   Cgate::get(spec, to, quiet)       // fetch to the file `to` ("-" = the screen); spec = one address, or several parted by | (mirrors): the first that works
//   Cgate::text(spec)                 // the answer as a String (Result): mirrors are tried in order
//   Cgate::fresh(spec, to, max_age)   // fetch only when the file `to` is missing or older than max_age seconds (a cached index), true when `to` is good
//   Cgate::raw(url)                   // a github.com/USER/REPO/blob/REF/PATH page becomes its raw file address
//   Cgate::get_many(specs, tos, jobs, quiet)  // several files at once (jobs at a time), one bar for each and one for the whole; returns the number that failed
//   Cgate::bar(...) / size_text / speed_text / eta_text   // the pieces of the bar, so a tool can draw the same look
//   Cgate::get_many_cb(specs, tos, jobs, quiet, done)   // the same, and done(index, ok) is called as soon as each file ends, while the others go on (i64 done(i64 index, i64 ok))
//   Cgate::stall(seconds)             // a file that gets no new byte for this long is given up (default 30, 0 never): get_many goes on with the others
//   Cgate::check_many(urls, jobs)     // ask several addresses at once (a HEAD request): the code and the size of each, fast; returns how many are not good
//   Cgate::label(text)                // the name that the bar of the next single download shows (once)
//   Cgate::name_of(url)               // the file name for an address: the last part of the path, without ? and #; index.html when there is none
// get_many and check_many work with child processes (fork), so one bad server cannot stop the others.
// One process: the first mirror that answers is remembered for the next calls (Cgate::last_ok), so the nearest one is asked first.
// http:// and https:// are fetched by the language itself (TLS 1.3 with the check of the certificate); other addresses (file://, ftp://) and a
// server with an older TLS go to curl, or wget when there is no curl. Not in this version: parallel downloads, a kept connection (planned).
#import <stdlib>
#import <anim>
String g_cgate_last_ok;
i64 g_cgate_in_child;                     // 1 in the child process of get_many (it downloads without a bar: the parent draws)
i64 g_cgate_style;                        // 0 blocks for one or two downloads, 1 always lines (Cgate::style)
String g_cgate_look;                      // the name of the scene of the library anim when g_cgate_scene is 5
i64 g_cgate_gfd;                          // the frame of a picture is written to a file and goes to the screen in ONE write (Cgate::grab_begin / grab_end)
i64 g_cgate_hold;                         // a process that keeps a picture turning until the first frame of get_many (Cgate::hold)
i64 g_cgate_off;                          // milliseconds added to the clock of the radar (Cgate::radar_from): the sweep goes on from where an earlier picture stopped
i64 g_cgate_scene;                        // what get_many draws over its bars: 0 nothing, 1 the radar (the scene "combo"), 2 satellite, 3 wave, 4 stream (Cgate::look); set by Cgate::scene
i64 g_cgate_has_label;                    // 1 when the next bar uses g_cgate_label as its name (set by Cgate::label, used once)
String g_cgate_label;
i64 g_cgate_stall;                        // seconds without a new byte of a file before get_many gives that file up (0 with g_cgate_stall_set 1: never); default 30
i64 g_cgate_stall_set;
i64 g_cgate_has_ok;                       // 1 when g_cgate_last_ok holds an address (a global String starts as null)
struct Cgate {
    // no new byte of a file for `seconds` (1 or more): get_many kills that download and counts it as failed, the others go on. 0: never give up. Default 30.
    static void stall(i64 seconds) { g_cgate_stall = seconds; g_cgate_stall_set = 1; }
    static i64 stall_seconds() { if g_cgate_stall_set == 1 { return g_cgate_stall; } return 30; }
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
        for i = 4 < w.len; i++ { r = r + "/" + w[i]; }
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
        for i = start < u.len; i++ { if u[i] == '/' { last = i; } }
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
        for i = 0 < list.len; i++ { String m = list[i].trim(); if m.len > 0 && m == first { out.push(m + ""); } }
        for i = 0 < list.len; i++ { String m = list[i].trim(); if m.len > 0 && m != first { out.push(m + ""); } }
        return out;
    }
    // quiet = false on a screen: the bar of get_many is drawn for this one file (a child does the download, this process draws)
    static bool get(String spec, String to, bool quiet) {
        if !quiet && to != "-" && Sys::isatty(2) == 0 && g_cgate_in_child == 0 {
            String[] one = arr(1);
            String[] dest = arr(1);
            one.push(spec);
            dest.push(to);
            return Cgate::get_many(one, dest, 1, false) == 0;
        }
        String[] list = Cgate::order(Cgate::raw(spec));
        for i = 0 < list.len; i++ {
            if Cgate::one(list[i], to, quiet) { g_cgate_last_ok = list[i] + ""; g_cgate_has_ok = 1; return true; }
        }
        return false;
    }
    static Result<String, Error> text(String spec) {
        String[] list = Cgate::order(Cgate::raw(spec));
        String why = "no address";
        for i = 0 < list.len; i++ {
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
        for i = 0 < 8; i++ { t = t | ((st[88 + i] & 255) << (8 * i)); }
        return t;
    }
    static bool fresh(String spec, String to, i64 max_age) {
        i64 m = Cgate::mtime(to);
        if m > 0 && Time::now_ms() / 1000 - m < max_age { return true; }
        return Cgate::get(spec, to, true);
    }

    // ---------------------------------------------------------------- the look of a download
    static String size_text(i64 n) {
        if n < 0 { return "?"; }
        if n < 1000 { return stg(n) + " B"; }
        if n < 1000000 { i64 t = (n * 10 + 500) / 1000; return stg(t / 10) + "." + stg(t % 10) + " kB"; }
        if n < 1000000000 { i64 t = (n / 1000 * 10 + 500) / 1000; return stg(t / 10) + "." + stg(t % 10) + " MB"; }
        i64 t = (n / 1000000 * 10 + 500) / 1000;
        return stg(t / 10) + "." + stg(t % 10) + " GB";
    }
    static String speed_text(i64 bps) {
        if bps <= 0 { return "-"; }
        return Cgate::size_text(bps) + "/s";
    }
    static String eta_text(i64 s) {
        if s < 0 { return "--:--"; }
        i64 m = s / 60;
        i64 r = s % 60;
        String a = stg(m);
        String b = stg(r);
        if m < 10 { a = "0" + a; }
        if r < 10 { b = "0" + b; }
        return a + ":" + b;
    }
    // the letters that are SEEN in a line: the colour codes (ESC [ ... m) are not letters
    static i64 vlen(String t) {
        i64 n = 0;
        bool code = false;
        for i = 0 < t.len; i++ {
            i64 b = t[i] & 255;
            if code { if b == 109 { code = false; } continue; }
            if b == 27 { code = true; continue; }
            if (b & 192) != 128 { n += 1; }
        }
        return n;
    }
    // the first n seen letters of a line with colour codes (the codes before the cut are kept, and the colour is closed)
    static String cut_visible(String t, i64 n) {
        i64 seen = 0;
        bool code = false;
        for i = 0 < t.len; i++ {
            i64 b = t[i] & 255;
            if code { if b == 109 { code = false; } continue; }
            if b == 27 { code = true; continue; }
            if (b & 192) != 128 {
                if seen == n { return t.slice(0, i) + "\x1b[0m"; }
                seen += 1;
            }
        }
        return t;
    }

    // true when the bars may have colours: a person at a screen, and no NO_COLOR
    static bool coloured() {
        String nc = Env::get("NO_COLOR").or("");
        return Sys::isatty(2) == 0 && nc.len == 0;
    }

    // THE BAR (owner, 2026-12-19: "plain: [<>] that slides to and fro; a little depth"): the marker <> slides from one end to the other and back inside the brackets, a short trail of shading behind it
    // (dim, then lighter) gives it depth; the NUMBER says how far the download is (the bar never lies about it). `colour`: the marker is bright cyan, the trail dim cyan; without colour only <>.
    static String slide(i64 width, i64 tick, bool colour) {
        if width < 4 { width = 4; }
        i64 span = width - 2;                                 // the places of the left cell of <>
        i64 period = span * 2;
        i64 q = tick % period;
        i64 p = q;
        bool right = true;
        if q > span { p = period - q; right = false; }
        // the trail is made of # (owner, 2026-12-19: "# that follows is better than grey"): five of them behind the marker, each cell its own colour from bright cyan to purple, never grey
        String[] shade = "1;96 36 94 34 35".split(" ");
        String b = "[";
        for i = 0 < width; i++ {
            i64 d = 0;                                        // the distance behind the marker (1 = the next to it); 0: not in the trail
            if right && i < p && p - i <= 5 { d = p - i; }
            if !right && i > p + 1 && i - (p + 1) <= 5 { d = i - (p + 1); }
            if i == p { if colour { b.append("\x1b[1;96m<"); } else { b.append("<"); } }
            else if i == p + 1 { if colour { b.append(">\x1b[0m"); } else { b.append(">"); } }
            else if d > 0 { if colour { b.append("\x1b[" + shade[d - 1] + "m#\x1b[0m"); } else { b.append("#"); } }
            else { b.append(" "); }
        }
        b.append("]");
        return b;
    }

    // a finished download: the whole bar, green
    static String full(i64 width, bool colour) {
        String b = "[";
        for i = 0 < width; i++ { b.append("#"); }
        b.append("]");
        if colour { return "\x1b[92m" + b + "\x1b[0m"; }
        return b;
    }

    // the look of the bar of a download: sliding while it comes, full when it is done
    static String bar_look(i64 done, i64 total, i64 width, i64 tick) {
        bool col = Cgate::coloured();
        if total > 0 && done >= total { return Cgate::full(width, col); }
        return Cgate::slide(width, tick, col);
    }

    // the block of one download (owner, 2026-12-15): four lines
    //   File: game.zip
    //   [████████████░░░░] 80%
    //   Downloaded: 800.0 MB / 1.0 GB
    //   Speed: 12.5 MB/s   00:16 left
    static String block(String name, i64 got, i64 total, i64 speed, i64 tick, i64 width) {
        String b = Cgate::bar_look(got, total, width, tick);
        String pc = "";
        if total > 0 {
            i64 pct = got * 100 / total;
            if pct > 100 { pct = 100; }
            pc = " " + stg(pct) + "%";
        }
        String of = Cgate::size_text(got);
        if total > 0 { of = Cgate::size_text(got) + " / " + Cgate::size_text(total); }
        String left = "";
        if total > 0 && speed > 0 && got < total { left = "   " + Cgate::eta_text((total - got) / speed) + " left"; }
        return "File: " + name + "\n" + b + pc + "\nDownloaded: " + of + "\nSpeed: " + Cgate::speed_text(speed) + left;
    }

    // [=====>    ] of `width` letters inside the brackets; with no total a moving mark
    static String bar(i64 done, i64 total, i64 width, i64 tick) {
        String b = "[";
        if total > 0 {
            i64 fill = done * width / total;
            if fill > width { fill = width; }
            for i = 0 < width; i++ {
                if i < fill - 1 || (i == fill - 1 && done >= total) { b.append("="); }
                else if i == fill - 1 { b.append(">"); }
                else { b.append(" "); }
            }
        } else {
            i64 at = tick % width;
            for i = 0 < width; i++ { if i == at { b.append("<"); } else if i == at + 1 { b.append(">"); } else { b.append(" "); } }
        }
        return b + "]";
    }
    // the name that the bar of the next download shows instead of the name of the file (once)
    // the scene "combo": the radar sweeps over the bars of get_many, a dot for each file (grey waiting, yellow coming, green done; a file whose name ends in .sums has none)
    // the first `n` letters (a letter is never cut in the middle)
    static String cut_letters(String t, i64 n) {
        i64 seen = 0;
        for i = 0 < t.len; i++ {
            i64 b = t[i] & 255;
            if (b & 192) != 128 {
                if seen == n { return t.slice(0, i) + ""; }
                seen += 1;
            }
        }
        return t;
    }
    // the look: 0 the block of four lines for one or two downloads (the default), 1 always a line for each file
    static void style(i64 v) { g_cgate_style = v; }
    static void scene(bool on) { g_cgate_scene = 0; }          // the radar is off (owner, 2026-12-22): only the [ ] bar
    // the look of a download (owner, 2026-12-15): "satellite" (a communication satellite sends the data down), "wave" (a wave that rises with the percent), "stream" (blocks of data
    // flow through a pipe into a tank), "radar" (the combo) or "none" (only the bars)
    static void look(String name) {
        g_cgate_scene = 0;
        g_cgate_look = "";
        // the radar is off (owner, 2026-12-22: "only the [ ] bar, take the radar out"): "radar" is the same as "none"
        if name == "radar" { g_cgate_scene = 0; }
        else if name == "satellite" { g_cgate_scene = 2; }
        else if name == "wave" { g_cgate_scene = 3; }
        else if name == "stream" { g_cgate_scene = 4; }
        else if name != "none" && name.len > 0 {
            String known = Anim::scenes() + "";
            if known.contains(name) { g_cgate_scene = 5; g_cgate_look = name + ""; }          // any other scene of the library anim, by its name
        }
    }
    // the radar of the next downloads starts at ms of its turn (a picture before it, the question of cnf, has turned for that long): one radar, not two
    static void radar_from(i64 ms) { g_cgate_off = ms; }
    // ONE write for a frame (owner, 2026-12-20: "cnf jerks"): on a terminal every  jerr <<  is a write of its own, a frame is about 75 of them and the screen of the app drew it
    // piece by piece. The frame goes to a file and is written to the screen at once (the same as the live screen of the tool task).
    static void grab_begin() {
        g_cgate_gfd = 0 - 1;
        String path = Env::get("TMPDIR").or("/tmp") + "/.cgate-frame-" + stg(Sys::getpid());
        i64 fd = Sys::open_write(path.c());
        if fd < 0 { return; }
        Sys::dup2(2, 57);
        Sys::dup2(fd, 2);
        Sys::close(fd);
        g_cgate_gfd = fd;
    }
    static void grab_end() {
        if g_cgate_gfd < 0 { return; }
        Sys::dup2(57, 2);
        Sys::close(57);
        g_cgate_gfd = 0 - 1;
        String path = Env::get("TMPDIR").or("/tmp") + "/.cgate-frame-" + stg(Sys::getpid());
        Result<String, Error> r = Fs::read_text(path);
        Fs::remove(path);
        if r.is_err() { return; }
        String t = r.take();
        Sys::write(2, t.c(), t.len);
    }
    // a process (pid) that keeps a picture turning while the downloads start: get_many ends it just before its first frame (and at its end), so the picture never stops
    static void hold(i64 pid) { g_cgate_hold = pid; }
    static void release_hold() {
        if g_cgate_hold > 0 {
            Sys::kill(g_cgate_hold, 9);
            i64 hst = 0;
            Sys::wait(g_cgate_hold, @hst);
            g_cgate_hold = 0;
            jerr << "\x1b[J";                  // the picture of the process rested with the cursor at its top: what it drew last is cleared (nothing stays on the screen)
        }
    }
    static void label(String text) { g_cgate_label = text + ""; g_cgate_has_label = 1; }
    static String pad(String s, i64 n) {
        String r = s;
        while r.len < n { r.append(" "); }
        if r.len > n { r = r.slice(0, n); }
        return r;
    }
    static String padl(String s, i64 n) {
        String r = s;
        while r.len < n { r = " " + r; }
        return r;
    }
    // the height of the terminal in lines (24 when it is not told): the picture of get_many must be lower than this, or the cursor cannot go back up to redraw it
    static i64 rows() {
        char ws[8];
        if Sys::window_size(2, @ws) >= 0 {
            i64 r = (ws[0] & 255) | ((ws[1] & 255) << 8);
            if r >= 5 { return r; }
        }
        return 24;
    }
    static i64 columns() {
        char ws[8];
        if Sys::window_size(2, @ws) >= 0 {
            i64 c = (ws[2] & 255) | ((ws[3] & 255) << 8);
            if c >= 20 { return c; }
        }
        return 70;
    }
    static i64 file_size(String path) {
        char st[128];
        if Sys::stat(path.c(), @st) != 0 { return 0; }
        i64 t = 0;
        for i = 0 < 8; i++ { t = t | ((st[48 + i] & 255) << (8 * i)); }
        return t;
    }
    // the size and the code of an address by a HEAD request: "CODE SIZE" (size -1 when the server does not say)
    static String lower(String s) {
        String r = "";
        for i = 0 < s.len; i++ { char c = s[i]; if c >= 'A' && c <= 'Z' { c = c + 32; } r.push(c); }
        return r;
    }
    static String base_name(String path) {
        i64 last = 0 - 1;
        for i = 0 < path.len; i++ { if path[i] == '/' { last = i; } }
        return path.slice(last + 1, path.len);
    }
    static String head(String url) {
        switch Net::http_exchange("HEAD", url, "", "", 1, 0) {
            Result::Ok(text): {
                i64 code = 0;
                if text.len >= 12 { code = text.slice(9, 12).to_int(); }
                String low = Cgate::lower(text.slice(0, text.find("\r\n\r\n") + 1));
                i64 size = 0 - 1;
                i64 cl = low.find("content-length:");
                if cl >= 0 {
                    i64 q = cl + 15;
                    while q < low.len && low[q] == ' ' { q += 1; }
                    size = 0;
                    while q < low.len && low[q] >= '0' && low[q] <= '9' { size = size * 10 + (low[q] - '0'); q += 1; }
                }
                return stg(code) + " " + stg(size);
            }
            Result::Err(e): { return "0 -1"; }
        }
        return "0 -1";
    }
    // ---------------------------------------------------------------- several at once
    // specs[i] is fetched to tos[i], `jobs` at a time, each in its own process (a child does Cgate::get, so mirrors and the other tries still work).
    // On a terminal one line for each file (name, bar, %, size, speed, time left) and one for the whole; without one, a line when a file is done.
    // quiet: no lines. Returns how many failed.
    static i64 get_many(String[] specs, String[] tos, i64 jobs, bool quiet) { return Cgate::get_many_cb(specs, tos, jobs, quiet, null); }
    // the same, and `done(index, ok)` is called in this process as soon as each file ends (ok 1: the file is in place, 0: it failed), while the others go on: a tool can install the files that are ready at once.
    // The bars are taken off the screen before the call and drawn again after it, so the function may print.
    static i64 get_many_cb(String[] specs, String[] tos, i64 jobs, bool quiet, i64(i64, i64)^ done) {
        i64 n = specs.len;
        if n == 0 { return 0; }
        if jobs < 1 { jobs = 1; }
        bool tty = !quiet && Sys::isatty(2) == 0;
        i64[] pid = arr(n);
        i64[] state = arr(n);       // 0 waiting, 1 running, 2 done, 3 failed
        i64[] total = arr(n);
        i64[] got = arr(n);
        i64[] speed = arr(n);
        i64[] t0 = arr(n);
        i64[] grew = arr(n);        // the time of the last new byte of each file
        i64 stall_ms = Cgate::stall_seconds() * 1000;
        for i = 0 < n; i++ { grew.push(0); }
        for i = 0 < n; i++ { pid.push(0); state.push(0); total.push(0 - 1); got.push(0); speed.push(0); t0.push(0); }
        i64 cols = Cgate::columns();
        i64 next = 0;
        i64 running = 0;
        i64 finished = 0;
        i64 failed = 0;
        i64 tick = 0;
        i64 start = Time::now_ms();
        i64 last = start;
        i64 drawn = 0;
        i64 scene_pct = 0;                                      // the percent and the speed of ALL the files, for the look of the download (satellite, wave, stream)
        i64 scene_speed = 0;
        while finished < n {
            while running < jobs && next < n {
                String[] mirrors = Cgate::raw(specs[next]).split("|");
                String first = mirrors[0].trim() + "";
                if tty && (first.starts_with("http://") || first.starts_with("https://")) {
                    String hd = Cgate::head(first);
                    String[] w = hd.split(" ");
                    if w.len == 2 { total[next] = w[1].to_int(); }
                }
                i64 p = Sys::fork();
                if p == 0 {
                    g_cgate_in_child = 1;
                    bool ok = Cgate::get(specs[next], tos[next], true);
                    if ok { Sys::exit(0); }
                    Sys::exit(1);
                }
                if p < 0 { state[next] = 3; failed += 1; finished += 1; next += 1; continue; }
                pid[next] = p;
                state[next] = 1;
                t0[next] = Time::now_ms();
                grew[next] = t0[next];
                running += 1;
                next += 1;
            }
            Sys::sleep_ms(120);
            tick += 1;
            i64 now = Time::now_ms();
            i64 dt = now - last;
            if dt < 1 { dt = 1; }
            for i = 0 < n; i++ {
                if state[i] != 1 { continue; }
                i64 st = 0;
                i64 r = Sys::try_wait(pid[i], @st);
                i64 size = Cgate::file_size(tos[i] + ".part");
                if size > got[i] { grew[i] = now; }
                if r != pid[i] && stall_ms > 0 && now - grew[i] >= stall_ms { Sys::kill(pid[i], 9); }          // nothing came for too long: the next look finds the child ended and counts a failure
                if r == pid[i] {
                    running -= 1;
                    finished += 1;
                    if st == 0 { state[i] = 2; size = Cgate::file_size(tos[i]); if total[i] < 0 { total[i] = size; } }
                    else { state[i] = 3; failed += 1; }
                    if !tty && !quiet {
                        if state[i] == 2 { jerr << Cgate::base_name(tos[i]) << "  " << Cgate::size_text(size) << "  ok\n"; }
                        else { jerr << Cgate::base_name(tos[i]) << "  FAILED\n"; }
                    }
                    if done != null {
                        if tty && drawn > 0 { jerr << "\x1b[" << stg(drawn) << "A\x1b[J"; drawn = 0; }
                        i64 okv = 0;
                        if state[i] == 2 { okv = 1; }
                        done(i, okv);
                    }
                }
                i64 gain = size - got[i];
                if gain < 0 { gain = 0; }
                speed[i] = (speed[i] * 6 + (gain * 1000 / dt) * 4) / 10;
                got[i] = size;
            }
            last = now;
            if tty {
                Cgate::grab_begin();
                if drawn == 0 { Cgate::release_hold(); }
                if drawn > 0 { jerr << "\x1b[" << stg(drawn) << "A"; }
                if g_cgate_scene >= 1 { jerr << Anim::glow_off(); }                      // a picture over the bars: no glow of new letters in the app cmf
                drawn = 0;
                if g_cgate_scene == 1 && cols >= 40 {
                    String blips = "";
                    for i = 0 < n; i++ {
                        String bn = Cgate::base_name(tos[i]);
                        if bn.ends_with(".sums") { continue; }
                        String cw = "n";
                        if state[i] == 1 { cw = "y"; } else if state[i] == 2 { cw = "g"; }
                        if blips.len > 0 { blips = blips + ";"; }
                        blips = blips + Anim::dot(bn, cw);
                    }
                    String pic = Anim::radar_color(Time::now_ms() - start + g_cgate_off, 1600, 23, 11, blips);
                    String[] pl = pic.split("\n");
                    for r = 0 < pl.len; r++ { jerr << "\x1b[2K" << pl[r] << "\n"; drawn += 1; }
                } else if g_cgate_scene >= 2 && cols >= 30 {                          // satellite, wave or stream: over the bars, with the percent and the speed of all the files
                    i64 tnow = Time::now_ms() - start;
                    i64 rate = 0;
                    if scene_speed >= 100000 { rate = 1; }
                    if scene_speed >= 1000000 { rate = 2; }
                    if scene_speed >= 5000000 { rate = 3; }
                    i64 sw = cols - 1;
                    String pic = "";
                    if g_cgate_scene == 2 { if sw > 34 { sw = 34; } pic = Anim::satellite(tnow, sw, 6, scene_pct, rate); }
                    else if g_cgate_scene == 3 { if sw > 40 { sw = 40; } pic = Anim::wave(tnow, sw, 5, scene_pct, 100); }
                    else if g_cgate_scene == 4 { if sw > 60 { sw = 60; } pic = Anim::stream(tnow, sw, scene_pct, rate); }
                    else { if sw > 40 { sw = 40; } pic = Anim::scene(g_cgate_look, tnow, sw, 7, scene_pct, rate); }          // a scene by its name (rocket, orbit, fireworks, ecg ...)
                    String[] pl = pic.split("\n");
                    for r = 0 < pl.len; r++ { jerr << "\x1b[2K" << pl[r] << "\n"; drawn += 1; }
                }
                i64 namew = 14;
                if cols < 70 { namew = 10; }
                i64 barw = cols - namew - 52;                           // the line is: name, bar, percent, "size / size", speed, "done": 52 more letters at most
                if barw < 4 { barw = 4; }
                if barw > 40 { barw = 40; }
                i64 sum_done = 0;
                i64 sum_total = 0;
                bool known = true;
                i64 sum_speed = 0;
                i64 running_now = 0;
                for i = 0 < n; i++ { if state[i] == 1 { running_now += 1; } }
                i64 waiting_n = 0; i64 done_n = 0;
                for i = 0 < n; i++ { if state[i] == 0 { waiting_n += 1; } else if state[i] == 2 { done_n += 1; } }
                // many files: only what runs (and what failed) gets a line; the rest is one line of numbers, so that the picture is always lower than the screen
                i64 room = Cgate::rows() - 4 - drawn;
                if room < 3 { room = 3; }
                bool compact = n + 1 > room;
                i64 shown_n = 0;
                bool blocks = running_now <= 2 && cols >= 34 && g_cgate_style != 1 && !compact;           // one or two downloads: the block of four lines for each; more: a line each
                for i = 0 < n; i++ {
                    String shown = Cgate::base_name(tos[i]);
                    if g_cgate_has_label == 1 && n == 1 { shown = g_cgate_label + ""; }
                    if blocks && state[i] == 1 {
                        i64 bw = cols - 12;
                        if bw > 30 { bw = 30; }
                        if bw < 8 { bw = 8; }
                        sum_done += got[i];
                        if total[i] > 0 { sum_total += total[i]; } else { known = false; }
                        sum_speed += speed[i];
                        String[] bl = Cgate::block(shown, got[i], total[i], speed[i], tick, bw).split("\n");
                        for q = 0 < bl.len; q++ {
                            String one = bl[q] + "";
                            if one.len > cols - 1 && q != 1 { one = Cgate::cut_letters(one, cols - 1); }
                            jerr << "\x1b[2K" << one << "\n"; drawn += 1;
                        }
                        continue;
                    }
                    String name = Cgate::pad(shown, namew);
                    String line = "";
                    i64 pct = 0;
                    if total[i] > 0 { pct = got[i] * 100 / total[i]; if pct > 100 { pct = 100; } }
                    sum_done += got[i];
                    if total[i] > 0 { sum_total += total[i]; } else { known = false; }
                    sum_speed += speed[i];
                    if state[i] == 0 { line = name + " waiting"; }
                    else if state[i] == 3 { line = name + " FAILED"; }
                    else {
                        String b = Cgate::bar_look(got[i], total[i], barw, tick);
                        String pc = "   ";
                        String of = Cgate::size_text(got[i]);
                        if total[i] > 0 { pc = Cgate::padl(stg(pct) + "%", 4); of = Cgate::size_text(got[i]) + " / " + Cgate::size_text(total[i]); }
                        String eta = "";
                        if state[i] == 1 && total[i] > 0 && speed[i] > 0 { eta = "  " + Cgate::eta_text((total[i] - got[i]) / speed[i]); }
                        if state[i] == 2 { eta = "  done"; }
                        line = name + " " + b + " " + pc + "  " + of + "  " + Cgate::speed_text(speed[i]) + eta;
                        if Cgate::vlen(line) > cols - 1 { line = name + " " + b + " " + pc + "  " + Cgate::size_text(got[i]) + eta; }          // a narrow screen: less on the line, never a line that wraps
                        if Cgate::vlen(line) > cols - 1 { line = name + " " + b + " " + pc + eta; }
                        if Cgate::vlen(line) > cols - 1 { line = Cgate::cut_visible(line, cols - 1); }
                    }
                    if compact {
                        if state[i] == 0 || state[i] == 2 { continue; }
                        if shown_n >= room - 2 { continue; }
                        shown_n += 1;
                    }
                    jerr << "\x1b[2K" << line << "\n";
                    drawn += 1;
                }
                if compact && n > 1 {
                    String sl = "  " + stg(done_n) + " done, " + stg(running_now) + " running, " + stg(waiting_n) + " waiting";
                    if failed > 0 { sl = sl + ", " + stg(failed) + " FAILED"; }
                    jerr << "\x1b[2K" << Cgate::cut_visible(sl, cols - 1) << "\n";
                    drawn += 1;
                }
                if n > 1 {
                    String b = Cgate::bar_look(sum_done, sum_total, barw, tick);
                    if !known { b = Cgate::bar_look(sum_done, 0 - 1, barw, tick); }
                    String tline = Cgate::pad("total", namew) + " " + b + "  " + stg(finished) + "/" + stg(n) + " files  " + Cgate::size_text(sum_done) + "  " + Cgate::speed_text(sum_speed);
                    jerr << "\x1b[2K" << Cgate::cut_visible(tline, cols - 1) << "\n";                // a line never wider than the screen
                    drawn += 1;
                }
                if sum_total > 0 { scene_pct = sum_done * 100 / sum_total; if scene_pct > 100 { scene_pct = 100; } }
                scene_speed = sum_speed;
                jerr << "\x1b[J";                                          // what is left of a longer picture before (a block of four lines became a line): cleared
                Cgate::grab_end();
            }
        }
        if g_cgate_scene >= 1 && tty && drawn > 0 { jerr << Anim::glow_on() << "\x1b[" << stg(drawn) << "A\x1b[J"; }          // the scene goes away at the end (the lines "installed X" of the tool stay)
        Cgate::release_hold();
        g_cgate_has_label = 0;
        return failed;
    }
    // several addresses asked at once with a HEAD request (nothing is downloaded): prints  CODE  SIZE  ADDRESS  for each; returns how many are not 2xx
    static i64 check_many(String[] urls, i64 jobs, bool quiet) {
        i64 n = urls.len;
        if n == 0 { return 0; }
        if jobs < 1 { jobs = 1; }
        String tmp = Env::get("TMPDIR").or("/tmp");
        String base = tmp + "/.cgate_check_" + stg(Time::now_ms());
        i64[] pid = arr(n);
        i64[] done = arr(n);
        for i = 0 < n; i++ { pid.push(0); done.push(0); }
        i64 next = 0;
        i64 running = 0;
        i64 finished = 0;
        i64 bad = 0;
        while finished < n {
            while running < jobs && next < n {
                i64 p = Sys::fork();
                if p == 0 {
                    String r = Cgate::head(urls[next]);
                    Fs::write_text(base + "_" + stg(next), r);
                    Sys::exit(0);
                }
                if p < 0 { done[next] = 1; finished += 1; bad += 1; next += 1; continue; }
                pid[next] = p;
                running += 1;
                next += 1;
            }
            Sys::sleep_ms(20);
            for i = 0 < n; i++ {
                if pid[i] == 0 || done[i] == 1 { continue; }
                i64 st = 0;
                if Sys::try_wait(pid[i], @st) == pid[i] { done[i] = 1; running -= 1; finished += 1; }
            }
        }
        for i = 0 < n; i++ {
            String r = "0 -1";
            String f = base + "_" + stg(i);
            if Fs::exists(f) { switch Fs::read_text(f) { Result::Ok(t): { r = t.trim() + ""; } Result::Err(e): { } } Fs::remove(f); }
            String[] w = r.split(" ");
            i64 code = w[0].to_int();
            if code < 200 || code > 299 { bad += 1; }
            if !quiet { jout << Cgate::padl(w[0], 4) << "  " << Cgate::padl(Cgate::size_text(w[1].to_int()), 9) << "  " << urls[i] << "\n"; }
        }
        return bad;
    }
}
