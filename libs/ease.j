// ease 0.1.1 -- easing curves for animation: how a value moves from 0 to 1 (slow start, slow end, bounce...).   #import <ease>   (license: MPL-2.0)
//   using Ease;   // the short form: then write the calls without Ease::   (the full form Ease::name(...) always works)
//   double v = Ease::out_cubic(t);                 // t runs 0 .. 1 (the time), the answer runs 0 .. 1 (how far)
//   double x = Ease::lerp(10.0, 50.0, v);          // between two values:  10 + (50 - 10) * v
//   double y = Ease::mix(Ease::in_out_quad(t), 0.0, 300.0);
// The names: in_ (slow start), out_ (slow end), in_out_ (both), of linear, quad, cubic, sine, back (a small step back first), bounce, elastic.

#import <stdlib>

struct Ease {
    static double clamp01(double t) {
        if t < 0.0 { return 0.0; }
        if t > 1.0 { return 1.0; }
        return t;
    }
    static double lerp(double a, double b, double t) { return a + (b - a) * t; }
    static double mix(double t, double a, double b) { return a + (b - a) * t; }
    static double linear(double t) { return Ease::clamp01(t); }
    static double in_quad(double t) { double u = Ease::clamp01(t); return u * u; }
    static double out_quad(double t) { double u = Ease::clamp01(t); return 1.0 - (1.0 - u) * (1.0 - u); }
    static double in_out_quad(double t) {
        double u = Ease::clamp01(t);
        if u < 0.5 { return 2.0 * u * u; }
        double v = 0.0 - 2.0 * u + 2.0;
        return 1.0 - v * v / 2.0;
    }
    static double in_cubic(double t) { double u = Ease::clamp01(t); return u * u * u; }
    static double out_cubic(double t) { double u = 1.0 - Ease::clamp01(t); return 1.0 - u * u * u; }
    static double in_out_cubic(double t) {
        double u = Ease::clamp01(t);
        if u < 0.5 { return 4.0 * u * u * u; }
        double v = 0.0 - 2.0 * u + 2.0;
        return 1.0 - v * v * v / 2.0;
    }
    static double in_sine(double t) { return 1.0 - Math::cos(Ease::clamp01(t) * 1.5707963267948966); }
    static double out_sine(double t) { return Math::sin(Ease::clamp01(t) * 1.5707963267948966); }
    static double in_out_sine(double t) { return 0.0 - (Math::cos(3.141592653589793 * Ease::clamp01(t)) - 1.0) / 2.0; }
    static double out_back(double t) {
        double u = Ease::clamp01(t) - 1.0;
        return 1.0 + 2.70158 * u * u * u + 1.70158 * u * u;
    }
    static double out_bounce(double t) {
        double u = Ease::clamp01(t);
        double n = 7.5625;
        double d = 2.75;
        if u < 1.0 / d { return n * u * u; }
        if u < 2.0 / d { u -= 1.5 / d; return n * u * u + 0.75; }
        if u < 2.5 / d { u -= 2.25 / d; return n * u * u + 0.9375; }
        u -= 2.625 / d;
        return n * u * u + 0.984375;
    }
    static double in_bounce(double t) { return 1.0 - Ease::out_bounce(1.0 - Ease::clamp01(t)); }
    static double out_elastic(double t) {
        double u = Ease::clamp01(t);
        if u == 0.0 { return 0.0; }
        if u == 1.0 { return 1.0; }
        return Math::pow(2.0, 0.0 - 10.0 * u) * Math::sin((u * 10.0 - 0.75) * 2.0943951023931953) + 1.0;
    }
}
