// tween 0.1.1 -- a value that moves from one number to another over a time, along an easing curve.   #import <tween>   (needs ease; license: MPL-2.0)
//   using Tween;   // the short form: then write the calls without Tween::   (the full form Tween::name(...) always works)
//   Tween t = Tween::make(0.0, 100.0, 500);        // from, to, milliseconds
//   t.curve = 2;                                   // 0 linear, 1 slow start, 2 slow end, 3 both, 4 bounce, 5 back, 6 elastic
//   each frame:  t.step(dt_ms);   x = t.value();   if t.done() { ... }
//   t.back_and_forth(true) turns the ends round for ever (a blinking light, a floating coin)
#import <stdlib>
#import <ease>

struct Tween {
    double from;
    double to;
    i64 length;
    i64 at;
    i64 curve;
    bool pingpong;
    bool backwards;

    static Tween make(double from, double to, i64 ms) {
        Tween t;
        t.from = from;
        t.to = to;
        t.length = ms;
        if t.length < 1 { t.length = 1; }
        t.at = 0;
        t.curve = 0;
        t.pingpong = false;
        t.backwards = false;
        return t;
    }
    void back_and_forth(self, bool on) { self.pingpong = on; }
    void restart(self) { self.at = 0; self.backwards = false; }
    void step(self, i64 ms) {
        if !self.pingpong {
            self.at += ms;
            if self.at > self.length { self.at = self.length; }
            return;
        }
        i64 left = ms % (self.length * 2);
        while left > 0 {
            i64 room = self.length - self.at;
            if self.backwards { room = self.at; }
            i64 go = left;
            if go > room { go = room; }
            if self.backwards { self.at -= go; } else { self.at += go; }
            left -= go;
            if self.at >= self.length { self.backwards = true; }
            if self.at <= 0 { self.backwards = false; }
        }
    }
    bool done(self) { return !self.pingpong && self.at >= self.length; }
    double value(self) {
        double t = (double)self.at / (double)self.length;
        double e = t;
        if self.curve == 1 { e = Ease::in_cubic(t); }
        else if self.curve == 2 { e = Ease::out_cubic(t); }
        else if self.curve == 3 { e = Ease::in_out_cubic(t); }
        else if self.curve == 4 { e = Ease::out_bounce(t); }
        else if self.curve == 5 { e = Ease::out_back(t); }
        else if self.curve == 6 { e = Ease::out_elastic(t); }
        return Ease::lerp(self.from, self.to, e);
    }
}
