// anim 0.9.1 -- the animations of the terminal as PURE functions (a frame is a String; nothing is written here).   #import <anim>
//   using Anim;   // the short form: then write the calls without Anim::   (the full form Anim::name(...) always works)
// Typewriter, scramble (random signs settle into the text), assemble (the logo of the boot screen: letters fly in as signs and settle), spinner (12 styles: braille dots line circle moon pulse ...),
// bar (the end cut in eighths of a block), countup, radar (a sweep over a circle). The numbers are whole (time in milliseconds, a part in thousandths 0..1000), so
// the same call gives the same frame on every machine; the Java of the app (Assemble.java in CMF-repo) gives the same sign and delay for the same input:
// tests/anim_vectors.txt is read by both tests.
//   Anim::ease(p)  Anim::progress(t, delay, travel)  Anim::delay(i, n, max, seed)  Anim::start_offset(i, axis, seed)  Anim::glyph(ch, p, t, seed)
//   Anim::typewriter(text, t, ms)   Anim::scramble(text, t, settle, seed)   Anim::spinner(style, t)   Anim::spinner_styles()
//   Anim::bar(value, max, width)    Anim::countup(from, to, t, dur)         Anim::radar(t, turn_ms, w, h, blips)
// Limits: frames are drawn for a terminal of 8 colours or more with UTF-8; a line is never wider than the width given (cut, not wrapped); the time comes from the caller (nothing sleeps here).
#import <stdlib>
i64 g_anim_speed;                       // the speed in percent (0: not read yet)

struct Anim {
    static String signs() { return "01#@%&$*+=<>/|?~:;"; }

    // fast at the start, soft at the end: 0..1000 -> 0..1000
    static i64 ease(i64 p) {
        if p <= 0 { return 0; }
        if p >= 1000 { return 1000; }
        i64 q = 1000 - p;
        return 1000 - (q * q * q) / 1000000;
    }

    // the part of the way done at time t (ms) for a letter that starts at `delay` and flies `travel` ms: 0..1000
    static i64 progress(i64 t, i64 delay, i64 travel) {
        if travel <= 0 { return 1000; }
        i64 p = (t - delay) * 1000 / travel;
        if p < 0 { return 0; }
        if p > 1000 { return 1000; }
        return p;
    }

    static i64 delay(i64 i, i64 n, i64 max, i64 seed) {
        i64 h = (i * 2654435761 + seed * 40503) & 4294967295;
        return (h % 1000) * max / 1000;
    }

    // -1000..1000 and never within 350 of the place: a letter starts far away
    static i64 start_offset(i64 i, i64 axis, i64 seed) {
        i64 h = ((i + 7) * 2246822519 + axis * 3266489917 + seed * 668265263) & 4294967295;
        i64 f = h % 2000 - 1000;
        if f >= 0 { return 350 + f * 9 / 10; }
        return f * 9 / 10 - 350;
    }

    static String sign_at(i64 step) {
        i64 v = step * 2654435761;
        if v < 0 { v = 0 - v; }
        i64 k = (v / 256) % 18;
        return Anim::signs().slice(k, k + 1);
    }

    // what a letter shows on its way: a sign that changes every 60 ms, its own letter from 880 thousandths; a space is a space
    static String glyph(String target, i64 p, i64 t, i64 seed) {
        if target == " " { return " "; }
        if p >= 880 { return target; }
        return Anim::sign_at(t / 60 + seed * 31);
    }

    // the part of a text that is typed after t ms (a letter of several bytes is never cut in the middle)
    static String typewriter(String text, i64 t, i64 ms) {
        if ms <= 0 { return text; }
        i64 n = t / ms;
        if n < 0 { n = 0; }
        if n > text.len { n = text.len; }
        while n > 0 && n < text.len && (text[n] & 192) == 128 { n -= 1; }
        return text.slice(0, n);
    }

    // the letters before t/settle of the text are settled, the others are signs that change every 60 ms (spaces stay): a code that "decodes"
    static String scramble(String text, i64 t, i64 settle, i64 seed) {
        if settle <= 0 || t >= settle { return text; }
        i64 len = text.len;
        i64 done = t * len / settle;
        String out = "";
        i64 i = 0;
        while i < len {
            i64 j = i + 1;
            while j < len && (text[j] & 192) == 128 { j += 1; }
            String ch = text.slice(i, j);
            if i < done || ch == " " { out = out + ch; } else { out = out + Anim::sign_at(t / 60 + i * 7 + seed); }
            i = j;
        }
        return out;
    }

    static String spinner_styles() { return "braille dots line circle moon pulse arc grow arrows clock box bounce"; }

    // one frame (the frame changes every 80 ms); an unknown style is braille
    static String spinner(String style, i64 t) {
        String f = "⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏";
        if style == "line" { f = "- \\ | /"; }
        else if style == "arc" { f = "◜ ◠ ◝ ◞ ◡ ◟"; }
        else if style == "dots" { f = "⣾ ⣽ ⣻ ⢿ ⡿ ⣟ ⣯ ⣷"; }
        else if style == "circle" { f = "◐ ◓ ◑ ◒"; }
        else if style == "moon" { f = "🌑 🌒 🌓 🌔 🌕 🌖 🌗 🌘"; }
        else if style == "pulse" { f = "▁ ▃ ▅ ▇ ▅ ▃"; }
        else if style == "grow" { f = "▏ ▎ ▍ ▌ ▋ ▊ ▉ █ ▉ ▊ ▋ ▌ ▍ ▎"; }
        else if style == "arrows" { f = "← ↖ ↑ ↗ → ↘ ↓ ↙"; }
        else if style == "clock" { f = "◴ ◷ ◶ ◵"; }
        else if style == "box" { f = "▖ ▘ ▝ ▗"; }
        else if style == "bounce" { f = "⠁ ⠂ ⠄ ⠂"; }
        String[] w = f.split(" ");
        i64 k = (t / 80) % w.len;
        if k < 0 { k = 0; }
        return w[k] + "";
    }

    // a bar `width` cells wide: whole blocks, then one cell cut in eighths, then room (spaces)
    static String bar(i64 value, i64 max, i64 width) {
        if max <= 0 || width <= 0 { return ""; }
        i64 e = value * width * 8 / max;
        if e < 0 { e = 0; }
        if e > width * 8 { e = width * 8; }
        i64 full = e / 8;
        i64 part = e % 8;
        String[] eighth = "▏ ▎ ▍ ▌ ▋ ▊ ▉".split(" ");
        String out = "";
        for i = 0 < full; i++ { out = out + "█"; }
        i64 used = full;
        if part > 0 { out = out + eighth[part - 1]; used += 1; }
        while used < width { out = out + " "; used += 1; }
        return out;
    }

    // the number between from and to after t ms of dur (soft at the end)
    static i64 countup(i64 from, i64 to, i64 t, i64 dur) {
        if dur <= 0 || t >= dur { return to; }
        if t <= 0 { return from; }
        return from + (to - from) * Anim::ease(t * 1000 / dur) / 1000;
    }

    // A radar of w x h cells (a cell is twice as high as wide: w should be about 2 h): lines of text joined by "\n". The sweep turns once in turn_ms; the cells
    // just behind it are lit (and fade over a quarter turn), the rings and the cross are dim, the centre is "+". blips: "dx dy" in cells from the centre, one per
    // item, separated by ";" ("5 -2;-3 1"): a blip is "o" and becomes "*" while the sweep has just passed it. A blip may have a colour word after the place
    // ("5 -2 y"; a fourth word of one letter, "5 -2 y 3", is drawn instead of the dot: the number of the network in a list):
    // g green (the default: new), y yellow (older, to update), n grey (absent), r red (stuck, obsolete or with a bug), w white (normal); used by radar_color only.
    static String radar(i64 t, i64 turn_ms, i64 w, i64 h, String blips) { return Anim::radar_grid(t, turn_ms, w, h, blips, false); }

    // the same radar in colour (ANSI): the trail of the sweep in greens (the newest is the brightest), the rings and the cross dim grey, the blips green dots
    // that flash bright when the sweep passes them
    static String radar_color(i64 t, i64 turn_ms, i64 w, i64 h, String blips) { return Anim::radar_grid(t, turn_ms, w, h, blips, true); }

    // for the app cmf: no glow on the new letters while a picture is drawn over itself (the radar, a loader): the glow makes it hazy and white. Write it at every frame (the app takes the
    // request back after 2.5 s, so a program that dies leaves the glow back) and glow_on() when the picture is gone. Outside the app: "" (nothing is written).
    static String glow_off() { return Anim::glow_osc("off"); }
    static String glow_on() { return Anim::glow_osc("on"); }
    static String glow_osc(String word) {
        String api = Env::get("CMF_API").or("");
        if api.len == 0 { return ""; }
        return "\x1b]7777;glow;" + word + "\x07";
    }

    // the speed of the animations in percent (the setting `speed` of the app cmf gives it in the environment ANIM_SPEED; 100 is normal, 200 twice as fast, from 25 to 400)
    static i64 speed() {
        if g_anim_speed == 0 {
            g_anim_speed = 100;
            String e = Env::get("ANIM_SPEED").or("");
            i64 v = 0;
            for k = 0 < e.len; k++ { if e[k] >= '0' && e[k] <= '9' && v < 100000 { v = v * 10 + (e[k] - '0'); } }
            if v >= 25 && v <= 400 { g_anim_speed = v; }
        }
        return g_anim_speed;
    }

    // the time of one turn of the radar in milliseconds at this speed (1600 at 100)
    static i64 turn_ms() { return 1600 * 100 / Anim::speed(); }

    static String radar_grid(i64 t, i64 turn_ms, i64 w, i64 h, String blips, bool colour) {
        turn_ms = turn_ms * 100 / Anim::speed();
        if w < 7 || h < 5 || turn_ms <= 0 { return ""; }
        i64 sweep = (t % turn_ms) * 360 / turn_ms;
        i64 cx = w / 2;
        i64 cy = h / 2;
        String[] lit = ". : + #".split(" ");
        String[] lit_code = "2;32 32 92 1;92".split(" ");              // a trail cell from the oldest (dim) to the newest (bright green)
        // the blips: place (dx dy) and colour word; found by the cell while drawing
        String[] bl = arr(8);
        if blips.trim().len > 0 { bl = blips.split(";"); }
        String out = "";
        for y = 0 < h; y++ {
            String row = "";
            for x = 0 < w; x++ {
                i64 dx = x - cx;
                i64 dy = y - cy;
                double fx = (double)dx / (double)cx;
                double fy = (double)dy / (double)cy;
                double r = Math::sqrt(fx * fx + fy * fy);
                String c = " ";
                String code = "";
                if r <= 1.02 {
                    if dx == 0 && dy == 0 { c = "+"; code = "1;97"; }
                    else {
                        double a = Math::atan2((double)dx, 0.0 - (double)dy) * 180.0 / 3.14159265;       // 0 = up, clockwise
                        if a < 0.0 { a = a + 360.0; }
                        i64 behind = (sweep - (i64)a + 360) % 360;
                        if behind < 90 { c = lit[3 - behind / 23] + ""; code = lit_code[3 - behind / 23] + ""; }
                        else if (r > 0.45 && r < 0.55) || (r > 0.92) { c = "·"; code = "90"; }
                        else if dx == 0 || dy == 0 { c = "·"; code = "90"; }
                    }
                }
                // a blip on this cell
                for b = 0 < bl.len; b++ {
                    String[] p = (bl[b] + "").trim().split(" ");
                    i64 bx = 0 - 1000;
                    i64 by = 0 - 1000;
                    if p.len >= 2 { bx = Anim::num(p[0] + ""); by = Anim::num(p[1] + ""); }
                    if bx == dx && by == dy && r <= 1.02 {
                        double a2 = Math::atan2((double)dx, 0.0 - (double)dy) * 180.0 / 3.14159265;
                        if a2 < 0.0 { a2 = a2 + 360.0; }
                        i64 passed = (sweep - (i64)a2 + 360) % 360;
                        String word = "g";
                        if p.len >= 3 { word = p[2] + ""; }
                        c = "o";
                        String lab = "";
                        if p.len >= 4 { lab = p[3] + ""; }
                        bool labelled = lab.len == 1;
                        if labelled { c = lab; }                                                    // a label letter or digit instead of the dot ("5 -2 g 3": the network 3)
                        code = "92";
                        if word == "y" { code = "93"; }
                        if word == "n" { code = "90"; }
                        if word == "r" { code = "91"; }
                        if word == "w" { code = "97"; }
                        if passed < 60 {
                            if !labelled { c = "*"; }
                            code = "1;97";
                            if word == "y" { code = "1;93"; }
                            if word == "n" { code = "97"; }
                            if word == "g" { code = "1;92"; }
                            if word == "r" { code = "1;91"; }
                            if word == "w" { code = "1;97"; }
                        }
                    }
                }
                if colour && code.len > 0 { row = row + "\x1b[" + code + "m" + c + "\x1b[0m"; } else { row = row + c; }
            }
            out = out + row;
            if y + 1 < h { out = out + "\n"; }
        }
        return out;
    }

    // sine and cosine of an angle in degrees, in thousandths (-1000..1000): to place a blip by an angle and a distance
    static i64 sin1000(i64 deg) { return (i64)(Math::sin((double)deg * 3.14159265 / 180.0) * 1000.0); }
    static i64 cos1000(i64 deg) { return (i64)(Math::cos((double)deg * 3.14159265 / 180.0) * 1000.0); }

    // THE ANIMATION "scanup" (named by the owner, 2026-12-15): the radar sweeps (blips = a dot for each thing looked at), under it a status line (a spinner, `status`, a bar
    // of done/total) and the last 6 lines of the log. Lines are joined by "\n"; the number of lines is Anim::scanup_lines(h, log). Used to look at things one by one before
    // something is done to them (cnf scanup, cnf upgrade, a scan of a network).
    static String scanup(i64 t, i64 w, i64 h, String blips, String status, i64 done, i64 total, String log) {
        String out = Anim::radar_color(t, 1600, w, h, blips) + "\n";
        out = out + "  " + Anim::spinner("braille", t) + " " + status + "  " + Anim::bar(done, total, 20) + " " + stg(done) + "/" + stg(total) + "\n";
        String[] ls = log.split("\n");
        i64 n = ls.len;
        if log.len == 0 { n = 0; }
        i64 from = n - 6;
        if from < 0 { from = 0; }
        for i = from < n; i++ { out = out + "  " + ls[i] + "\n"; }
        return out;
    }

    // how many letters a plain text has (a letter may be more than one byte)
    static i64 letters(String t) {
        i64 n = 0;
        for i = 0 < t.len; i++ { if ((t[i] & 255) & 192) != 128 { n += 1; } }
        return n;
    }

    // the first `n` letters of a text (a letter is never cut in the middle); ANSI codes are not looked at: use it on plain text only
    static String fit(String t, i64 n) {
        if n < 1 { return ""; }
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

    // the same picture as scanup, but NO LINE IS WIDER THAN THE SCREEN (a line that wraps makes the picture one line taller than the tool thinks: every frame then lands
    // lower and the frames pile up on the screen): the status is cut, the bar takes what is left, the log lines are cut. cols = the width of the terminal.
    static String scanup_fit(i64 t, i64 w, i64 h, String blips, String status, i64 done, i64 total, String log, i64 cols) {
        i64 room = cols - 1;
        // the radar is never wider than the screen (zoomed in a long way the screen has 10 or 12 columns: a line of 23 would wrap, the page grows and the next frame writes over the wrong lines)
        i64 rw = w;
        if rw > cols - 2 { rw = cols - 2; }
        if rw % 2 == 0 { rw -= 1; }
        String out = "";
        if rw >= 7 { out = Anim::radar_color(t, 1600, rw, h, blips) + "\n"; }
        else { for k = 0 < h; k++ { out = out + "\n"; } }                    // too narrow for a radar: the same number of lines, empty
        String counts = " " + stg(done) + "/" + stg(total);
        // the status takes the width it needs (it was cut at half of the screen: "turn slow", "upg"); the bar only gets what is left, and goes when nothing is left
        String st = Anim::fit(status, room - 4 - counts.len);
        i64 barw = room - 4 - Anim::letters(st) - counts.len - 2;       // "  " + spinner + " " + status + "  " + bar + counts
        if barw > 20 { barw = 20; }
        String bar = "";
        if barw >= 4 { bar = "  " + Anim::bar(done, total, barw); }
        out = out + Anim::fit("  " + Anim::spinner("braille", t) + " " + st + bar + counts, room) + "\n";
        String[] ls = log.split("\n");
        i64 n = ls.len;
        if log.len == 0 { n = 0; }
        i64 from = n - 6;
        if from < 0 { from = 0; }
        for i = from < n; i++ { out = out + Anim::fit("  " + ls[i], room) + "\n"; }
        return out;
    }

    // how many lines scanup() writes (all end with a newline)
    static i64 scanup_lines(i64 h, String log) {
        String[] ls = log.split("\n");
        i64 n = ls.len;
        if log.len == 0 { n = 0; }
        i64 shown = n;
        if shown > 6 { shown = 6; }
        return h + 1 + shown;
    }

    // where a dot for `name` goes on the radar and its colour word: "dx dy g" (the place follows from the name: the same on every run)
    static String dot(String name, String colour) {
        i64 hv = 7;
        for ci = 0 < name.len; ci++ { hv = (hv * 31 + (name[ci] & 255)) % 100000; }
        i64 ring = 3 + hv % 8;
        i64 ang = (hv / 8) % 360;
        i64 bdx = (ring * Anim::sin1000(ang)) / 1000;
        i64 bdy = 0 - (ring * 5 / 10 * Anim::cos1000(ang)) / 1000;
        return stg(bdx) + " " + stg(bdy) + " " + colour;
    }

    static i64 num(String t) {
        switch Num::parse_int(t) {
            Result::Ok(v): { return v; }
            Result::Err(e): { return 0; }
        }
        return 0;
    }

    // ---------------------------------------------------------------- more looks (owner's list, 2026-12-15): download block, multi process, audio processing, data processing, wave loading
    // the block of a download, four lines:  File: NAME / [████████░░░░] 80% / Downloaded: 800.0 MB / 1.0 GB / Speed: 12.5 MB/s   00:16 left
    static String download_block(String name, i64 got, i64 total, i64 speed, i64 width) {
        String b = "[";
        String pc = "";
        if total > 0 {
            i64 fill = got * width / total;
            if fill > width { fill = width; }
            for i = 0 < width; i++ { if i < fill { b = b + "█"; } else { b = b + "░"; } }
            i64 pct = got * 100 / total;
            if pct > 100 { pct = 100; }
            pc = " " + stg(pct) + "%";
        } else { for i = 0 < width; i++ { b = b + "░"; } }
        b = b + "]";
        String of = Anim::size(got);
        if total > 0 { of = Anim::size(got) + " / " + Anim::size(total); }
        String left = "";
        if total > 0 && speed > 0 && got < total {
            i64 sec = (total - got) / speed;
            String m = stg(sec / 60);
            String r = stg(sec % 60);
            if sec / 60 < 10 { m = "0" + m; }
            if sec % 60 < 10 { r = "0" + r; }
            left = "   " + m + ":" + r + " left";
        }
        String sp = "-";
        if speed > 0 { sp = Anim::size(speed) + "/s"; }
        return "File: " + name + "\n" + b + pc + "\nDownloaded: " + of + "\nSpeed: " + sp + left;
    }

    // 1.5 kB, 12.5 MB, 1.0 GB
    static String size(i64 n) {
        if n < 0 { return "?"; }
        if n < 1000 { return stg(n) + " B"; }
        if n < 1000000 { i64 t = (n * 10 + 500) / 1000; return stg(t / 10) + "." + stg(t % 10) + " kB"; }
        if n < 1000000000 { i64 t = (n / 1000 * 10 + 500) / 1000; return stg(t / 10) + "." + stg(t % 10) + " MB"; }
        i64 t = (n / 1000000 * 10 + 500) / 1000;
        return stg(t / 10) + "." + stg(t % 10) + " GB";
    }

    // MULTI PROCESS: a line for each process:  NAME  [██████░░░░] 60%  state;  items: "name|percent|state" joined by "\n" (state: run, done, fail, wait)
    static String multi(String items, i64 width) {
        String[] ls = items.split("\n");
        String out = "";
        i64 namew = 0;
        for i = 0 < ls.len; i++ { String[] p = ls[i].split("|"); if p.len >= 1 && p[0].len > namew { namew = p[0].len; } }
        for i = 0 < ls.len; i++ {
            String[] p = ls[i].split("|");
            if p.len < 3 { continue; }
            String nm = p[0] + "";
            while nm.len < namew { nm = nm + " "; }
            i64 pct = Anim::num(p[1] + "");
            String mark = "·";
            if (p[2] + "") == "run" { mark = "▶"; } else if (p[2] + "") == "done" { mark = "✓"; } else if (p[2] + "") == "fail" { mark = "✗"; }
            String line = mark + " " + nm + " [";
            i64 fill = pct * width / 100;
            for k = 0 < width; k++ { if k < fill { line = line + "█"; } else { line = line + "░"; } }
            line = line + "] " + stg(pct) + "%";
            if out.len > 0 { out = out + "\n"; }
            out = out + line;
        }
        return out;
    }

    // a number from t that looks like a random one but is the same every time (0..999)
    static i64 noise(i64 a, i64 b) {
        i64 v = (a * 73856093 + b * 19349663 + 83492791) % 1000003;
        if v < 0 { v = 0 - v; }
        return v % 1000;
    }

    // AUDIO PROCESSING: an equaliser of w columns, h lines high, the bars jump with the time (a bar changes every 90 ms); lines joined by "\n"
    static String audio(i64 t, i64 w, i64 h) {
        String[] eighth = "▁ ▂ ▃ ▄ ▅ ▆ ▇ █".split(" ");
        i64 step = t / 90;
        String out = "";
        for row = 0 < h; row++ {
            i64 line = h - 1 - row;
            String s = "";
            for c = 0 < w; c++ {
                i64 a = Anim::noise(c, step);
                i64 b = Anim::noise(c, step + 1);
                i64 frac = (t % 90) * 1000 / 90;
                i64 level = (a * (1000 - frac) + b * frac) / 1000;          // the bar glides from one value to the next
                level = level * (700 + 300 * (w - c) / w) / 1000;            // the low columns are taller (like music)
                i64 units = level * h * 8 / 1000;
                i64 base = line * 8;
                if units >= base + 8 { s = s + "█"; }
                else if units > base { s = s + eighth[units - base - 1]; }
                else { s = s + " "; }
            }
            if row > 0 { out = out + "\n"; }
            out = out + s;
        }
        return out;
    }

    // DATA PROCESSING: streams of data (0 1 and hex letters) run down w columns, h lines; the head of every stream is a bright #
    static String data(i64 t, i64 w, i64 h) {
        String digits = "0123456789ABCDEF";
        i64 step = t / 70;
        String out = "";
        for row = 0 < h; row++ {
            String s = "";
            for c = 0 < w; c++ {
                i64 speed = 1 + Anim::noise(c, 7) % 3;
                i64 head = (step * speed / 2 + Anim::noise(c, 3)) % (h + 6);
                i64 d = head - row;
                if d == 0 { s = s + "#"; }
                else if d > 0 && d < 5 { s = s + digits.slice(Anim::noise(c * 31 + row, step / 3) % 16, Anim::noise(c * 31 + row, step / 3) % 16 + 1); }
                else { s = s + " "; }
            }
            if row > 0 { out = out + "\n"; }
            out = out + s;
        }
        return out;
    }

    // WAVE LOADING: a wave of w columns, h lines high, slides along; the part that is done (done/total) is drawn with █, the rest with ░ (a line of the wave in the middle)
    static String wave(i64 t, i64 w, i64 h, i64 done, i64 total) {
        i64 reach = 0;
        if total > 0 { reach = done * w / total; }
        i64[] ys = arr(w + 1);
        for c = 0 < w; c++ {
            double ph = (double)c / 5.0 + (double)t / 220.0;
            double y = (Math::sin(ph) + 1.0) / 2.0;
            ys.push((i64)(y * (double)(h - 1) + 0.5));
        }
        String out = "";
        for row = 0 < h; row++ {
            String s = "";
            for c = 0 < w; c++ {
                if ys[c] == row { if c < reach { s = s + "█"; } else { s = s + "░"; } }
                else if ys[c] > row && c < reach { s = s + "▒"; }                       // the water under the wave, only where it is done
                else { s = s + " "; }
            }
            if row > 0 { out = out + "\n"; }
            out = out + s;
        }
        return out;
    }

    // ---------------------------------------------------------------- the looks of a DOWNLOAD (owner, 2026-12-15): satellite, wave (Anim::wave), stream
    // SATELLITE: a communication satellite crosses the sky; from it the data comes down to a ground station in packets (↓): more packets the faster the download (rate 0..3);
    // the ground station fills as the download goes (pct 0..100). w x h cells (h from 5), lines joined by "\n".
    static String satellite(i64 t, i64 w, i64 h, i64 pct, i64 rate) {
        if w < 18 || h < 6 { return ""; }
        i64 gx = w / 2;                                           // the ground station
        i64 span = w - 16;
        i64 phase = (t / 160) % (span * 2);
        i64 sx = phase;
        if phase >= span { sx = span * 2 - phase - 1; }          // it goes to and fro
        sx = sx + 8;                                             // the middle of the satellite
        String[] rows = Anim::canvas(w, h);
        for k = 0 < 7; k++ {                                           // stars that twinkle
            i64 x = Anim::noise(k, 11) % w;
            i64 y = Anim::noise(k, 29) % 2;
            if (t / 350 + k) % 3 != 0 { rows[y] = Anim::put(rows[y] + "", x, "·"); }
        }
        rows[0] = Anim::put(rows[0] + "", sx - 4, "══╪[◉]╪══");           // the satellite with its two solar panels
        String arc = "))";
        if (t / 200) % 3 == 1 { arc = ")))"; } else if (t / 200) % 3 == 2 { arc = "))))"; }
        rows[1] = Anim::put(rows[1] + "", sx - 1, "╲");                       // the beam leaves the dish of the satellite
        rows[1] = Anim::put(rows[1] + "", sx + 1, "╱");
        i64 beam_h = h - 4;
        // the beam: two edges that come together at the ground station, the data in the middle
        for k = 2 < beam_h + 2; k++ {
            i64 mid = sx + (gx - sx) * (k - 1) / (beam_h + 1);
            i64 half = 1 + (beam_h + 1 - (k - 1)) / 3;
            rows[k] = Anim::put(rows[k] + "", mid - half, "░");
            rows[k] = Anim::put(rows[k] + "", mid + half, "░");
        }
        // the packets run down the middle of the beam; more of them the faster the download; a bit string (01) in each
        i64 packets = 2 + rate * 2;
        String landed = "";
        for p = 0 < packets; p++ {
            i64 pos = (t / 80 + p * (beam_h + 1) / packets) % (beam_h + 1);
            i64 k = pos + 2;
            i64 mid = sx + (gx - sx) * (k - 1) / (beam_h + 1);
            String bits = "▐01▌";
            if (t / 160 + p) % 2 == 1 { bits = "▐10▌"; }
            if k <= beam_h { rows[k] = Anim::put(rows[k] + "", mid - 2, bits); }           // a packet you can see: four letters wide, with the bits inside
            if pos >= beam_h - 1 { landed = "*"; }
        }
        // the ground station: a dish under the beam; a flash when a packet lands
        rows[h - 3] = Anim::put(rows[h - 3] + "", gx - 3, "▂▄█▄▂");
        if landed.len > 0 { rows[h - 3] = Anim::put(rows[h - 3] + "", gx + 4, "◂RX ✦"); }              // the station takes the packet: RX
        // the answer of the station (ACK) goes up along the right side of the beam, one arrow at a time
        i64 ack = (t / 110) % (beam_h + 2);
        i64 ak = h - 4 - ack;
        if ak >= 1 && ak <= beam_h { i64 mid2 = sx + (gx - sx) * (ak - 1) / (beam_h + 1); rows[ak] = Anim::put(rows[ak] + "", mid2 + 4, "↑"); }
        rows[h - 2] = Anim::put(rows[h - 2] + "", gx - 6, "══╧═══╧══");
        String tank = "[";
        i64 tw = w - 10;
        i64 fill = pct * tw / 100;
        for c = 0 < tw; c++ { if c < fill { tank = tank + "█"; } else { tank = tank + "░"; } }
        tank = tank + "] " + stg(pct) + "%";
        rows[h - 1] = tank;
        if arc.len > 0 { rows[1] = Anim::put(rows[1] + "", sx + 3, arc); }
        String out = "";
        for r = 0 < h; r++ { if r > 0 { out = out + "\n"; } out = out + rows[r]; }
        return out;
    }

    // puts `text` into the line `row` from column x (the line keeps its width in letters: one letter of text for one letter of row)
    static String put(String row, i64 x, String text) {
        String[] r = arr(row.len + 1);
        // the row is a row of letters (some of them 3 bytes): work with letters
        String out = "";
        i64 n = Anim::letters(row);
        String[] cells = arr(n + 1);
        i64 at = 0;
        i64 i = 0;
        while i < row.len {
            i64 b = row[i] & 255;
            i64 len = 1;
            if b >= 240 { len = 4; } else if b >= 224 { len = 3; } else if b >= 192 { len = 2; }
            cells.push(row.slice(i, i + len) + "");
            i += len;
        }
        i64 j = 0;
        i64 tl = Anim::letters(text);
        String[] tcells = arr(tl + 1);
        i64 q = 0;
        while q < text.len {
            i64 b2 = text[q] & 255;
            i64 len2 = 1;
            if b2 >= 240 { len2 = 4; } else if b2 >= 224 { len2 = 3; } else if b2 >= 192 { len2 = 2; }
            tcells.push(text.slice(q, q + len2) + "");
            q += len2;
        }
        for k = 0 < tcells.len; k++ {
            i64 pos = x + k;
            if pos >= 0 && pos < cells.len { cells[pos] = tcells[k]; }
        }
        for k = 0 < cells.len; k++ { out = out + cells[k]; }
        return out;
    }

    // STREAM: data blocks flow from the server through a pipe into a tank:   server ══▓▓══▓══▓▓══▶ [█████░░░] 64%   (a line of w letters; `rate` 0..3 = how many blocks)
    static String stream(i64 t, i64 w, i64 pct, i64 rate) {
        if w < 36 {                                                    // a short screen: no server and no pipe, only the tank and the percent
            i64 tk = w - 8;
            if tk < 3 { tk = 3; }
            String sh = "[";
            i64 fill_s = pct * tk / 100;
            for c = 0 < tk; c++ { if c < fill_s { sh = sh + "█"; } else { sh = sh + "░"; } }
            return sh + "] " + stg(pct) + "%";
        }
        i64 tank = 12;
        i64 pipe = w - 7 - 2 - (tank + 2) - 5;                        // "server " + pipe + "▶ " + [tank] + " 100%"
        if pipe < 6 { pipe = 6; }
        String p = "";
        i64 blocks = 2 + rate * 2;
        for c = 0 < pipe; c++ {
            i64 off = (c + t / 80) % (pipe / blocks + 1);
            if off == 0 { p = p + "▓"; } else { p = p + "═"; }
        }
        String tk = "[";
        i64 fill = pct * tank / 100;
        for c = 0 < tank; c++ { if c < fill { tk = tk + "█"; } else { tk = tk + "░"; } }
        tk = tk + "]";
        return "server " + p + "▶ " + tk + " " + stg(pct) + "%";
    }

    // ---------------------------------------------------------------- MORE SCENES (owner, 2026-12-15: "anim should have all kinds of animations"): every one is a pure function of the
    // time t (ms) and returns h lines of w letters joined by "\n"; the same t gives the same picture. Anim::scene(name, ...) calls them by name.
    static String scenes() { return "radar satellite wave stream audio data ecg orbit starfield ripple helix rocket signal hourglass bounce fireworks battery"; }

    // an empty canvas of h rows of w spaces
    static String[] canvas(i64 w, i64 h) {
        String[] rows = arr(h + 1);
        String blank = "";
        for c = 0 < w; c++ { blank = blank + " "; }
        for r = 0 < h; r++ { rows.push(blank + ""); }
        return rows;
    }

    static String join(String[] rows, i64 h) {
        String out = "";
        for r = 0 < h; r++ { if r > 0 { out = out + "\n"; } out = out + rows[r]; }
        return out;
    }

    // ECG: a heartbeat line that runs across (a beat every 1.2 s)
    static String ecg(i64 t, i64 w, i64 h) {
        if w < 12 || h < 5 { return ""; }
        String[] rows = Anim::canvas(w, h);
        i64 mid = h / 2;
        i64 beat = 26;                                            // columns of one beat
        i64 shift = (t / 45) % beat;
        // the shape of one beat as the height of each column over the line (+ up, - down): a flat line, a small bump (P), the spike (QRS), a small dip, a rounder bump (T)
        String shape = "0 0 0 1 1 1 0 0 0 0 -1 4 -4 1 0 0 0 1 2 2 2 1 0 0 0 0";
        String[] sh = shape.split(" ");
        i64 prev = 0;
        for c = 0 < w; c++ {
            i64 p = (c + shift) % beat;
            i64 v = 0;
            switch Num::parse_int(sh[p] + "") { Result::Ok(x): { v = x; } Result::Err(e): { } }
            i64 scale = 1;
            i64 y = mid - v * (h / 2) / 4;
            if y < 0 { y = 0; }
            if y >= h { y = h - 1; }
            rows[y] = Anim::put(rows[y] + "", c, "●");
            // connect to the column before it so that the spike is a line, not dots
            i64 lo = y;
            i64 hi = prev;
            if lo > hi { lo = prev; hi = y; }
            for k = lo + 1 < hi; k++ { rows[k] = Anim::put(rows[k] + "", c, "│"); }
            prev = y;
        }
        return Anim::join(rows, h);
    }

    // ORBIT: a planet in the middle and moons that go round it on ellipses (the path of each is dotted)
    static String orbit(i64 t, i64 w, i64 h) {
        if w < 20 || h < 7 { return ""; }
        String[] rows = Anim::canvas(w, h);
        i64 cx = w / 2;
        i64 cy = h / 2;
        // the paths: dotted ellipses
        for k = 0 < 3; k++ {
            i64 rx = 5 + k * 4;
            if rx > cx - 2 { rx = cx - 2; }
            i64 ry = 1 + k;
            if ry > cy { ry = cy; }
            for d = 0 < 72; d++ {
                i64 a = d * 5;
                i64 x = cx + rx * Anim::cos1000(a) / 1000;
                i64 y = cy + ry * Anim::sin1000(a) / 1000;
                if y >= 0 && y < h { rows[y] = Anim::put(rows[y] + "", x, "·"); }
            }
        }
        rows[cy] = Anim::put(rows[cy] + "", cx - 2, "◖██◗");              // the planet with a ring over it
        rows[cy - 1] = Anim::put(rows[cy - 1] + "", cx - 1, "▄▄");
        rows[cy + 1] = Anim::put(rows[cy + 1] + "", cx - 1, "▀▀");
        // the moons (each with a tail of three dots behind it)
        for k = 0 < 3; k++ {
            i64 rx = 5 + k * 4;
            if rx > cx - 2 { rx = cx - 2; }
            i64 ry = 1 + k;
            if ry > cy { ry = cy; }
            i64 speed = 9 + k * 5;
            for tail = 0 < 4; tail++ {
                i64 deg = ((t / speed + k * 120) % 360 + 360 - tail * 14) % 360;
                i64 x = cx + rx * Anim::cos1000(deg) / 1000;
                i64 y = cy + ry * Anim::sin1000(deg) / 1000;
                String m = "●";
                if tail == 1 { m = "•"; } else if tail == 2 { m = "∙"; } else if tail == 3 { m = "·"; }
                if y >= 0 && y < h { rows[y] = Anim::put(rows[y] + "", x, m); }
            }
        }
        return Anim::join(rows, h);
    }

    // STARFIELD: stars fly past from the right to the left, the near ones fast and big
    static String starfield(i64 t, i64 w, i64 h) {
        if w < 10 || h < 3 { return ""; }
        String[] rows = Anim::canvas(w, h);
        for k = 0 < w / 2; k++ {
            i64 y = Anim::noise(k, 5) % h;
            i64 speed = 1 + Anim::noise(k, 9) % 3;
            i64 x = (Anim::noise(k, 13) % w - (t / 60) * speed) % w;
            if x < 0 { x = x + w; }
            String star = "·";
            if speed == 2 { star = "+"; } else if speed == 3 { star = "*"; }
            rows[y] = Anim::put(rows[y] + "", x, star);
        }
        return Anim::join(rows, h);
    }

    // RIPPLE: rings that spread from the middle and fade (three at a time)
    static String ripple(i64 t, i64 w, i64 h) {
        if w < 12 || h < 5 { return ""; }
        String[] rows = Anim::canvas(w, h);
        i64 cx = w / 2;
        i64 cy = h / 2;
        for k = 0 < 3; k++ {
            i64 age = (t / 70 + k * 6) % 18;                         // the radius grows with the age
            i64 rx = age;
            i64 ry = age / 2;
            String ch = "o";
            if age > 12 { ch = "·"; } else if age > 7 { ch = "°"; }
            for deg = 0 < 24; deg++ {
                i64 a = deg * 15;
                i64 x = cx + rx * Anim::cos1000(a) / 1000;
                i64 y = cy + ry * Anim::sin1000(a) / 1000;
                if y >= 0 && y < h { rows[y] = Anim::put(rows[y] + "", x, ch); }
            }
        }
        return Anim::join(rows, h);
    }

    // HELIX: a double helix (two strands that cross) that turns along the line
    static String helix(i64 t, i64 w, i64 h) {
        if w < 10 || h < 3 { return ""; }
        String[] rows = Anim::canvas(w, h);
        i64 mid = h / 2;
        for c = 0 < w; c++ {
            i64 deg = (c * 30 + t / 6) % 360;
            i64 y1 = mid + (h / 2 - 0) * Anim::sin1000(deg) / 1000;
            i64 y2 = mid - (h / 2 - 0) * Anim::sin1000(deg) / 1000;
            if y1 < 0 { y1 = 0; } if y1 >= h { y1 = h - 1; }
            if y2 < 0 { y2 = 0; } if y2 >= h { y2 = h - 1; }
            rows[y1] = Anim::put(rows[y1] + "", c, "●");
            rows[y2] = Anim::put(rows[y2] + "", c, "○");
            if c % 4 == 0 && y1 != y2 {                                // the rungs
                i64 lo = y1; i64 hi = y2;
                if lo > hi { lo = y2; hi = y1; }
                for y = lo + 1 < hi; y++ { rows[y] = Anim::put(rows[y] + "", c, "│"); }
            }
        }
        return Anim::join(rows, h);
    }

    // ROCKET: a rocket climbs as the percent grows (an upload), with a flame; the sky has stars, the ground a line
    static String rocket(i64 t, i64 w, i64 h, i64 pct) {
        if w < 8 || h < 6 { return ""; }
        String[] rows = Anim::canvas(w, h);
        for k = 0 < 6; k++ { rows[Anim::noise(k, 3) % (h - 2)] = Anim::put(rows[Anim::noise(k, 3) % (h - 2)] + "", Anim::noise(k, 17) % w, "·"); }
        i64 x = w / 2;
        i64 y = (h - 4) - pct * (h - 4) / 100;                       // the top of the rocket
        rows[y] = Anim::put(rows[y] + "", x, "▲");
        if y + 1 < h { rows[y + 1] = Anim::put(rows[y + 1] + "", x - 1, "▐█▌"); }
        if y + 2 < h { rows[y + 2] = Anim::put(rows[y + 2] + "", x - 1, "/█\\"); }
        String flame = "▼";
        if (t / 100) % 2 == 0 { flame = "▽"; }
        if y + 3 < h { rows[y + 3] = Anim::put(rows[y + 3] + "", x, flame); }
        String ground = "";
        for c = 0 < w; c++ { ground = ground + "▔"; }
        rows[h - 1] = ground;
        return Anim::join(rows, h);
    }

    // SIGNAL: the bars of a signal fill one after the other (connecting):  ▂▄▆█  one line
    static String signal(i64 t, i64 w) {
        String[] bars = "▂ ▄ ▆ █".split(" ");
        i64 on = (t / 250) % 5;
        String s = "";
        for k = 0 < 4; k++ { if k < on { s = s + bars[k]; } else { s = s + "·"; } }
        return s;
    }

    // HOURGLASS: four frames (the sand runs, then it turns), 5 lines of 7 letters
    static String hourglass(i64 t) {
        i64 f = (t / 400) % 4;
        String top = "▀▀▀▀▀▀▀";
        if f == 0 { return " ═════ \n  ▓▓▓  \n   ▒   \n  ░░░  \n ═════ "; }
        if f == 1 { return " ═════ \n  ░▓░  \n   ▒   \n  ▒▒▒  \n ═════ "; }
        if f == 2 { return " ═════ \n   ░   \n   ▒   \n ▓▓▓▓▓ \n ═════ "; }
        return " ═════ \n ▓▓▓▓▓ \n   ▒   \n   ░   \n ═════ ";
    }

    // BOUNCE: a ball bounces along a line (w letters wide, 3 lines)
    static String bounce(i64 t, i64 w) {
        if w < 8 { return ""; }
        String[] rows = Anim::canvas(w, 3);
        i64 span = w - 2;
        i64 ph = (t / 45) % (span * 2);
        i64 x = ph;
        if ph >= span { x = span * 2 - ph - 1; }
        i64 hop = (t / 90) % 6;
        i64 up = hop;
        if hop > 3 { up = 6 - hop; }
        i64 y = 2 - up / 2;
        if y < 0 { y = 0; }
        rows[y] = Anim::put(rows[y] + "", x, "●");
        String ground = "";
        for c = 0 < w; c++ { ground = ground + "▔"; }
        rows[2] = Anim::put(rows[2] + "", 0, ground);
        if y == 2 { rows[2] = Anim::put(rows[2] + "", x, "●"); }
        return Anim::join(rows, 3);
    }

    // FIREWORKS: bursts that open and fall (three at different times)
    static String fireworks(i64 t, i64 w, i64 h) {
        if w < 16 || h < 6 { return ""; }
        String[] rows = Anim::canvas(w, h);
        for k = 0 < 3; k++ {
            i64 round = (t / 70 + k * 12) / 36;
            i64 age = (t / 70 + k * 12) % 36;
            i64 cx = 5 + Anim::noise(k, round) % (w - 10);
            i64 cy = 1 + Anim::noise(k + 7, round) % (h / 2);
            if age < 8 {                                              // the rocket goes up with a trail
                i64 y = h - 1 - age * (h - 1 - cy) / 8;
                rows[y] = Anim::put(rows[y] + "", cx, "┃");
                if y + 1 < h { rows[y + 1] = Anim::put(rows[y + 1] + "", cx, "╎"); }
            } else {
                i64 r = age - 8;                                      // the burst: 16 sparks that go out and then fall
                String ch = "✦";
                if r > 14 { ch = "·"; } else if r > 9 { ch = "∙"; } else if r > 5 { ch = "*"; }
                for deg = 0 < 16; deg++ {
                    i64 a = deg * 22 + 11;
                    i64 x = cx + r * Anim::cos1000(a) / 650;
                    i64 y = cy + r * Anim::sin1000(a) / 1500 + r * r / 40;       // gravity: the sparks fall
                    if y >= 0 && y < h { rows[y] = Anim::put(rows[y] + "", x, ch); }
                }
            }
        }
        return Anim::join(rows, h);
    }

    // BATTERY: a battery that fills with the percent:  [██████░░░░]▮ 60%
    static String battery(i64 pct) { return Anim::battery_w(pct, 40); }

    // the same for a screen of w letters (the cells shrink from 10 to 3 when the screen is narrow)
    static String battery_w(i64 pct, i64 w) {
        i64 cells = 10;
        if w - 8 < cells { cells = w - 8; }
        if cells < 3 { cells = 3; }
        i64 fill = pct * cells / 100;
        String b = "[";
        for c = 0 < cells; c++ { if c < fill { b = b + "█"; } else { b = b + "░"; } }
        return b + "]▮ " + stg(pct) + "%";
    }

    // a scene by its name (the names are in Anim::scenes()); pct and rate matter to the ones that show a download
    static String scene(String name, i64 t, i64 w, i64 h, i64 pct, i64 rate) {
        if name == "radar" {
            i64 rw = 23;
            if rw > w { rw = w; }
            if rw % 2 == 0 { rw -= 1; }
            if rw < 7 { return ""; }
            return Anim::radar_color(t, 1600, rw, 11, "");
        }
        if name == "satellite" { return Anim::satellite(t, w, h, pct, rate); }
        if name == "wave" { return Anim::wave(t, w, h, pct, 100); }
        if name == "stream" { return Anim::stream(t, w, pct, rate); }
        if name == "audio" { return Anim::audio(t, w, h); }
        if name == "data" { return Anim::data(t, w, h); }
        if name == "ecg" { return Anim::ecg(t, w, h); }
        if name == "orbit" { return Anim::orbit(t, w, h); }
        if name == "starfield" { return Anim::starfield(t, w, h); }
        if name == "ripple" { return Anim::ripple(t, w, h); }
        if name == "helix" { return Anim::helix(t, w, h); }
        if name == "rocket" { return Anim::rocket(t, w, h, pct); }
        if name == "signal" { return Anim::signal(t, w); }
        if name == "hourglass" { return Anim::hourglass(t); }
        if name == "bounce" { return Anim::bounce(t, w); }
        if name == "fireworks" { return Anim::fireworks(t, w, h); }
        if name == "battery" { return Anim::battery_w(pct, w); }
        return "";
    }

    // SATELLITE READY (owner, 2026-12-15: "while it waits for the y, a page that prepares the satellite"): the satellite unfolds its panels, warms up its dish and aligns the beam with the ground
    // station (the link grows from nothing to ready and then waits for the go); a dish turns under it. w x h (h from 6), lines joined by "\n"; `wait_for` is the words after "READY" (e.g. "press y").
    static String satellite_ready(i64 t, i64 w, i64 h, String wait_for) {
        if w < 20 || h < 6 { return ""; }
        String[] rows = Anim::canvas(w, h);
        i64 gx = w / 2;
        i64 sx = w / 2 + 8;                                        // the satellite hangs a little to the right
        for k = 0 < 7; k++ {
            i64 x = Anim::noise(k, 11) % w;
            i64 y = Anim::noise(k, 29) % 2;
            if (t / 350 + k) % 3 != 0 { rows[y] = Anim::put(rows[y] + "", x, "·"); }
        }
        // the panels unfold in three steps (about 2 s), then they stay open
        i64 step = t / 600;
        if step > 3 { step = 3; }
        String sat = "[◉]";
        if step == 1 { sat = "╪[◉]╪"; } else if step == 2 { sat = "═╪[◉]╪═"; } else if step >= 3 { sat = "══╪[◉]╪══"; }
        rows[0] = Anim::put(rows[0] + "", sx - Anim::letters(sat) / 2, sat);
        // the link: the beam is laid dot by dot from the satellite to the station, over about 3 s; when it is whole it pulses and says READY
        i64 beam_h = h - 4;
        i64 laid = (t / 300) % (beam_h + 6);
        bool whole = false;
        if t > 2400 { laid = beam_h + 1; whole = true; }
        for k = 1 < beam_h + 1; k++ {
            i64 x = sx + (gx - sx) * k / (beam_h + 1);
            if k <= laid { rows[k] = Anim::put(rows[k] + "", x, "░"); }
        }
        if whole && (t / 400) % 2 == 0 { rows[1] = Anim::put(rows[1] + "", sx - 2, "))"); }
        // the dish under the beam turns (four angles), the ground station
        String[] dish = "▂▄█▄▂ ▃▅█▅▃ ▄▆█▆▄ ▃▅█▅▃".split(" ");
        rows[h - 3] = Anim::put(rows[h - 3] + "", gx - 2, dish[(t / 250) % 4] + "");
        rows[h - 2] = Anim::put(rows[h - 2] + "", gx - 6, "══╧═══╧══");
        String state = "preparing the satellite";
        if t > 800 { state = "unfolding the panels"; }
        if t > 1600 { state = "aligning the dish"; }
        if whole { state = "READY: " + wait_for; }
        rows[h - 1] = Anim::fit(state + " ", w - 1);
        String out = "";
        for r = 0 < h; r++ { if r > 0 { out = out + "\n"; } out = out + rows[r]; }
        return out;
    }
}
