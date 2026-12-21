// busy 0.3.5 -- a spinner for a wait that cannot be drawn by the program itself (it is blocked in a call: the net, a file, a build).   #import <busy>
//   using Busy;   // the short form: then write the calls without Busy::   (the full form Busy::name(...) always works)
//   Busy::start("looking up the name");     // a helper process draws the spinner and the label on the error output; this program goes on with its work
//   ... the work that waits ...
//   Busy::done();                            // the helper is stopped and the line is cleared; write the result after this line
// It can be used again and again (a program that asks many times). The helper ends by itself when this program ends (even when it is killed). Nothing is drawn, and
// nothing is started, when the error output is not a terminal, or with NO_COLOR: the program runs as it did. Do not write to the screen between start and done.
#import <stdlib>
#import <anim>
#import <animsfx>

i64 g_busy_pid;                         // the helper that draws (0: none)
bool g_busy_set;
i64 g_busy_lines;                       // the number of lines the helper draws (a spinner: 0, a page: 12)
i64 g_busy_wfd;                         // the write end of the pipe: its closing (when this program ends) tells the helper to stop

struct Busy {
    // true when the spinner is drawn
    static bool start(String label) { return Busy::begin(label, false); }

    // the same with a PAGE (owner, 2026-12-15: "every scan has the animation page"): the radar sweeps over a page of 12 lines with the label under it until Busy::done()
    static bool start_radar(String label) { return Busy::begin(label, true); }

    static bool begin(String label, bool page) {
        if !g_busy_set { g_busy_pid = 0; g_busy_wfd = 0 - 1; g_busy_set = true; }
        String nc = Env::get("NO_COLOR").or("");
        if Sys::isatty(2) != 0 || nc != "" || g_busy_pid > 0 { return false; }
        char fds[8];
        if Sys::pipe(@fds) < 0 { return false; }
        if page {
            i64 c0 = Term::cols();
            if c0 < 24 { c0 = 70; }
            jerr << Anim::scanup_fit(0, 23, 11, "", label, 0, 0, "", c0).replace("\n", "\x1b[K\n");
        }
        i32^ f = (i32^)@fds;
        i64 rfd = f[0];
        i64 wfd = f[1];
        i64 pid = Sys::fork();
        if pid < 0 { Sys::close(rfd); Sys::close(wfd); return false; }
        if pid == 0 {                                    // the helper: draws until the pipe is closed or it is killed
            Sys::close(wfd);
            i64 t0 = Time::now_ms();
            bool shown_page = page;                              // the parent has drawn the first picture (so that Busy::done knows that it is there)
            i64 tick_at = 0;                                      // the turn of the sweep (plus 1) that last played radar_tick
            while true {
                char pfd[8];
                i64^ q = (i64^)@pfd;
                q[0] = rfd | (1 << 32);
                char ts[16];
                i64^ t = (i64^)@ts;
                t[0] = 0;
                t[1] = 80000000;
                i64 r = Sys::ppoll(@pfd, 1, @ts);
                if r > 0 { Sys::exit(0); }                // the program ended (the write end is closed)
                i64 now = Time::now_ms() - t0;
                if page {
                    i64 c = Term::cols();
                    if c < 24 { c = 70; }
                    String pic = Anim::scanup_fit(now, 23, 11, "", label, 0, 0, "", c);
                    if shown_page { jerr << "\x1b[12A"; }
                    jerr << Anim::glow_off() << pic.replace("\n", "\x1b[K\n");
                    shown_page = true;
                    i64 turn = now / Anim::turn_ms() + 1;
                    if turn != tick_at { tick_at = turn; if Ex::inside() { Sfx::play("radar_tick"); } }
                } else {
                    i64 sc = Term::cols();
                    if sc < 12 { sc = 60; }
                    jerr << "\r" << Anim::spinner("braille", now) << " " << Anim::fit(label, sc - 3) << "\x1b[K";          // the label is cut to the screen (a longer line wraps and the spinner leaves lines behind)
                }
            }
        }
        Sys::close(rfd);
        g_busy_pid = pid;
        g_busy_wfd = wfd;
        g_busy_lines = 0;
        if page { g_busy_lines = 12; }
        return true;
    }

    // the work is done: the helper stops, the line is cleared
    static void done() {
        if !g_busy_set || g_busy_pid <= 0 { return; }
        Sys::kill(g_busy_pid, 9);
        i64 st = 0;
        Sys::wait(g_busy_pid, @st);
        Sys::close(g_busy_wfd);
        g_busy_pid = 0;
        g_busy_wfd = 0 - 1;
        if g_busy_lines > 0 { jerr << Anim::glow_on() << "\x1b[12A\x1b[J"; g_busy_lines = 0; }          // the page goes
        else { jerr << "\r\x1b[K"; }
    }
}
