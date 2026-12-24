// obstacle 0.1.1 -- from distance readings decide go / slow / stop (a robot car; no hardware).   #import <obstacle>   (license: MPL-2.0)
//   using Obstacle;   // the short form: then write the calls without Obstacle::   (the full form Obstacle::name(...) always works)
//   needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
//   Obstacle o = Obstacle::make(20, 50, 5, 5);     // stop_cm, slow_cm, window, hysteresis_cm
//   o.feed(Obstacle::us_to_cm(1160));              // 20 cm
//   o.state()                                      // 0 GO, 1 SLOW, 2 STOP
//   Obstacle::steer(30, 80)                        // -1 left, 0 either, 1 right: the freer side
//   us_to_cm is us / 58 (HC-SR04 data sheet: https://cdn.sparkfun.com/datasheets/Sensors/Proximity/HCSR04.pdf).
//   A reading of 0 or less, or above 400, is ignored and counted in the field bad.
//   Stop when the median <= stop_cm; leave STOP only above stop_cm + hysteresis_cm. Slow when the median <= slow_cm (no hysteresis there).
//   With an even number of readings the median is the lower of the two middle ones. With no reading yet the state is STOP.
#import <stdlib>

struct Obstacle {
    i64 stop_cm;
    i64 slow_cm;
    i64 window;
    i64 hyst;
    i64[] last;
    i64 now;
    i64 bad;
    bool stopped;

    static i64 us_to_cm(i64 echo_us) { return echo_us / 58; }

    static Obstacle make(i64 stop_cm, i64 slow_cm, i64 window, i64 hysteresis_cm) {
        Obstacle o;
        o.stop_cm = stop_cm;
        o.slow_cm = slow_cm;
        o.window = window;
        if o.window < 1 { o.window = 1; }
        o.hyst = hysteresis_cm;
        o.last = arr(o.window + 1);
        o.now = 2;
        o.bad = 0;
        o.stopped = false;
        return o;
    }
    void feed(self, i64 cm) {
        if cm <= 0 || cm > 400 { self.bad += 1; return; }
        if self.last.len == self.window {
            for i = 1 < self.last.len; i++ { self.last[i - 1] = self.last[i]; }
            self.last[self.window - 1] = cm;
        } else { self.last.push(cm); }
        i64[] s = arr(self.window + 1);
        for i = 0 < self.last.len; i++ { s.push(self.last[i]); }
        for i = 1 < s.len; i++ {
            i64 v = s[i];
            i64 j = i - 1;
            while j >= 0 && s[j] > v { s[j + 1] = s[j]; j -= 1; }
            s[j + 1] = v;
        }
        i64 med = s[(s.len - 1) / 2];
        if med <= self.stop_cm { self.stopped = true; }
        else if med > self.stop_cm + self.hyst { self.stopped = false; }
        if self.stopped { self.now = 2; }
        else if med <= self.slow_cm { self.now = 1; }
        else { self.now = 0; }
    }
    i64 state(self) { return self.now; }
    void reset(self) {
        self.last.clear();
        self.now = 2;
        self.bad = 0;
        self.stopped = false;
    }
    static i64 steer(i64 left_cm, i64 right_cm) {
        if left_cm > right_cm { return 0 - 1; }
        if right_cm > left_cm { return 1; }
        return 0;
    }
}
