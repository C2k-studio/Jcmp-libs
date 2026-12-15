// busy 0.2.0 -- a spinner for a wait that cannot be drawn by the program itself (it is blocked in a call: the net, a file, a build).   #import <busy>
//   Busy::start("looking up the name");     // a helper process draws the spinner and the label on the error output; this program goes on with its work
//   ... the work that waits ...
//   Busy::done();                            // the helper is stopped and the line is cleared; write the result after this line
// It can be used again and again (a program that asks many times). The helper ends by itself when this program ends (even when it is killed). Nothing is drawn, and
// nothing is started, when the error output is not a terminal, or with NO_COLOR: the program runs as it did. Do not write to the screen between start and done.
#import <stdlib>
#import <anim>

i64 g_busy_pid;                         // the helper that draws (0: none)
bool g_busy_set;
i64 g_busy_wfd;                         // the write end of the pipe: its closing (when this program ends) tells the helper to stop

struct Busy {
    // true when the spinner is drawn
    static bool start(String label) {
        if !g_busy_set { g_busy_pid = 0; g_busy_wfd = 0 - 1; g_busy_set = true; }
        String nc = Env::get("NO_COLOR").or("");
        if Sys::isatty(2) != 0 || nc != "" || g_busy_pid > 0 { return false; }
        char fds[8];
        if Sys::pipe(@fds) < 0 { return false; }
        i32^ f = (i32^)@fds;
        i64 rfd = f[0];
        i64 wfd = f[1];
        i64 pid = Sys::fork();
        if pid < 0 { Sys::close(rfd); Sys::close(wfd); return false; }
        if pid == 0 {                                    // the helper: draws until the pipe is closed or it is killed
            Sys::close(wfd);
            i64 t0 = Time::now_ms();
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
                jerr << "\r" << Anim::spinner("braille", now) << " " << label << "\x1b[K";
            }
        }
        Sys::close(rfd);
        g_busy_pid = pid;
        g_busy_wfd = wfd;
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
        jerr << "\r\x1b[K";
    }
}
