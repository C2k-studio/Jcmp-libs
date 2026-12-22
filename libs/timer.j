// timer 0.1.1 -- a stopwatch and a countdown for games and tools (monotonic time: not changed by the clock of the phone).   #import <timer>   (license: MPL-2.0)
//   using Timer;   // the short form: then write the calls without Timer::   (the full form Timer::name(...) always works)
//   Stopwatch s = Stopwatch::start();   ...   i64 ms = s.ms();   double sec = s.seconds();   s.reset();
//   Countdown c = Countdown::make(1500);        // 1500 ms
//   if c.done() { ... }   i64 left = c.left_ms();   c.restart();
//   Every::  Every e = Every::make(100);  while running { if e.tick() { /* runs once per 100 ms */ } }
#import <stdlib>

struct Stopwatch {
    i64 began;

    static Stopwatch start() {
        Stopwatch s;
        s.began = Time::mono_ns();
        return s;
    }
    i64 ms(self) { return (Time::mono_ns() - self.began) / 1000000; }
    double seconds(self) { return (double)(Time::mono_ns() - self.began) / 1000000000.0; }
    void reset(self) { self.began = Time::mono_ns(); }
}

struct Countdown {
    i64 began;
    i64 length;

    static Countdown make(i64 ms) {
        Countdown c;
        c.began = Time::mono_ns();
        c.length = ms;
        return c;
    }
    i64 left_ms(self) {
        i64 left = self.length - (Time::mono_ns() - self.began) / 1000000;
        if left < 0 { return 0; }
        return left;
    }
    bool done(self) { return self.left_ms() == 0; }
    void restart(self) { self.began = Time::mono_ns(); }
}

struct Every {
    i64 last;
    i64 gap;

    static Every make(i64 ms) {
        Every e;
        e.last = Time::mono_ns();
        e.gap = ms;
        return e;
    }
    // true once each gap; catches up without a burst (the next one is a gap after this one)
    bool tick(self) {
        i64 now = Time::mono_ns();
        if (now - self.last) / 1000000 >= self.gap { self.last = now; return true; }
        return false;
    }
}

// the calls in the style of the other libraries
struct Timer {
    static Stopwatch stopwatch() { return Stopwatch::start(); }
    static Countdown countdown(i64 ms) { return Countdown::make(ms); }
    static Every every(i64 ms) { return Every::make(ms); }
}
