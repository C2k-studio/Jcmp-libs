// busy 0.1.0 -- a spinner for a wait that cannot be drawn by the program itself (it is blocked in a call: the net, a file, a build).   #import <busy>
//   Busy::start("looking up the name");     // on a terminal the program splits in two: this one goes on with the work; the other draws the spinner and the label
//   ... the work that waits ...
//   Busy::done();                            // the spinner is taken away; write the result after this line
// The other process ends when the program ends, with the same exit status. Nothing is drawn (and nothing is split) when the error output is not a terminal, or with NO_COLOR:
// the program runs as it did. Do not write to the screen between start and done (the spinner is on the line). A program that reads the keyboard may do it: the input is the same.
#import <stdlib>
#import <anim>

i64 g_busy_wfd;                         // the write end of the pipe in the process that works; -1 is written to it before it is used
bool g_busy_set;

struct Busy {
    // true when a spinner is drawn (the caller has no need to look at it)
    static bool start(String label) {
        String nc = Env::get("NO_COLOR").or("");
        if !g_busy_set { g_busy_wfd = 0 - 1; g_busy_set = true; }
        if Sys::isatty(2) != 0 || nc != "" || g_busy_wfd >= 0 { return false; }
        char fds[8];
        if Sys::pipe(@fds) < 0 { return false; }
        i32^ f = (i32^)@fds;
        i64 rfd = f[0];
        i64 wfd = f[1];
        i64 pid = Sys::fork();
        if pid < 0 { Sys::close(rfd); Sys::close(wfd); return false; }
        if pid == 0 {                                    // the work goes on here
            Sys::close(rfd);
            g_busy_wfd = wfd;
            return true;
        }
        Sys::close(wfd);                                 // this one draws
        i64 t0 = Time::now_ms();
        bool drawn = true;
        bool ended = false;
        while !ended {
            char pfd[8];
            i64^ q = (i64^)@pfd;
            q[0] = rfd | (1 << 32);
            char ts[16];
            i64^ t = (i64^)@ts;
            t[0] = 0;
            t[1] = 80000000;
            i64 r = Sys::ppoll(@pfd, 1, @ts);
            if r > 0 {
                char b[2];
                i64 n = Sys::read(rfd, @b, 1);
                if n <= 0 { ended = true; }            // the work has ended (or was told: done)
                else { if drawn { jerr << "\r\x1b[K"; drawn = false; } }
            }
            if drawn && !ended {
                i64 now = Time::now_ms() - t0;
                jerr << "\r" << Anim::spinner("braille", now) << " " << label << "\x1b[K";
            }
            if !drawn && !ended {
                // told "done": wait for the end of the work without drawing
                i64 st0 = 0;
                i64 w0 = Sys::wait(pid, @st0);
                Sys::close(rfd);
                Sys::exit((st0 >> 8) & 255);
            }
        }
        if drawn { jerr << "\r\x1b[K"; }
        i64 st = 0;
        Sys::wait(pid, @st);
        Sys::close(rfd);
        Sys::exit((st >> 8) & 255);
        return false;
    }

    // the work is done: the spinner goes (it is no more drawn); what is written next is on a clean line
    static void done() {
        if !g_busy_set || g_busy_wfd < 0 { return; }
        char b[2];
        b[0] = 'd';
        Sys::write(g_busy_wfd, @b, 1);
        Time::sleep_ms(30);                               // the spinner is taken away before the next line is written
        Sys::close(g_busy_wfd);
        g_busy_wfd = 0 - 1;
    }
}
