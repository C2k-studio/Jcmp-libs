# `<ease>` — easing curves for animation: how a value moves from 0 to 1 (slow start, slow end, bounce...)

Version 0.1.1 · source: [`libs/ease.j`](../libs/ease.j) · license MPL-2.0

## Install and use

```
jex install ease        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove ease         # take it away
```

In your program:

```
#import <ease>
```

Build: `jexcmp program.jex -o program`

## Guide

**How a value moves**

```
double v = Ease::out_cubic(t);              // t runs 0 .. 1 (time); v runs 0 .. 1 (how far)
double x = Ease::lerp(10.0, 50.0, v);       // 10 + (50 - 10) * v
```
Curves: `linear`, `in_quad`, `out_quad`, `in_out_quad`, `in_cubic`, `out_cubic`, `in_out_cubic`, `in_sine`, `out_sine`, `in_out_sine`, `out_back`, `in_bounce`, `out_bounce`, `out_elastic`.
`in_` starts slow, `out_` ends slow. Use them to slide a menu, grow a crop, or make a coin bounce.

## About (the header of the library)

```
ease 0.1.1 -- easing curves for animation: how a value moves from 0 to 1 (slow start, slow end, bounce...).   #import <ease>   (license: MPL-2.0)
using Ease;   // the short form: then write the calls without Ease::   (the full form Ease::name(...) always works)
double v = Ease::out_cubic(t);                 // t runs 0 .. 1 (the time), the answer runs 0 .. 1 (how far)
double x = Ease::lerp(10.0, 50.0, v);          // between two values:  10 + (50 - 10) * v
double y = Ease::mix(Ease::in_out_quad(t), 0.0, 300.0);
The names: in_ (slow start), out_ (slow end), in_out_ (both), of linear, quad, cubic, sine, back (a small step back first), bounce, elastic.
```

## Example

File `examples/ease.jex`; build and run it:

```
jexcmp examples/ease.jex -o ease && ./ease
```

```jex
// easing: how a value moves from 0 to 1 over time
#import <stdlib>
#import <ease>

fnv main() {
    jout << "t     linear  out_cubic  in_out_quad  out_bounce  x (10..50)\n";
    for i in 0..6 {
        double t = (double)i / 5.0;
        jout << t << "  " << Ease::linear(t) << "  " << Ease::out_cubic(t) << "  " << Ease::in_out_quad(t) << "  " << Ease::out_bounce(t) << "  " << Ease::lerp(10.0, 50.0, Ease::out_cubic(t)) << "\n";
    }
}
```

What it prints:

```
t     linear  out_cubic  in_out_quad  out_bounce  x (10..50)
0.000000  0.000000  0.000000  0.000000  0.000000  10.000000
0.200000  0.200000  0.488000  0.080000  0.302500  29.520000
0.400000  0.400000  0.784000  0.320000  0.910000  41.360000
0.600000  0.600000  0.936000  0.680000  0.772500  47.440000
0.800000  0.800000  0.992000  0.920000  0.940000  49.680000
1.000000  1.000000  1.000000  1.000000  1.000000  50.000000
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Ease`

| call | gives | what it does |
|---|---|---|
| `Ease::clamp01(double t)` | `double` | t kept between 0 and 1 |
| `Ease::lerp(double a, double b, double t)` | `double` | the value between a and b at t |
| `Ease::mix(double t, double a, double b)` | `double` | the same with t first |
| `Ease::linear(double t)` | `double` | even speed |
| `Ease::in_quad(double t)` | `double` | slow start |
| `Ease::out_quad(double t)` | `double` | slow end |
| `Ease::in_out_quad(double t)` | `double` | slow start and end |
| `Ease::in_cubic(double t)` | `double` | slower start |
| `Ease::out_cubic(double t)` | `double` | slower end |
| `Ease::in_out_cubic(double t)` | `double` | slower start and end |
| `Ease::in_sine(double t)` | `double` | gentle start |
| `Ease::out_sine(double t)` | `double` | gentle end |
| `Ease::in_out_sine(double t)` | `double` | gentle start and end |
| `Ease::out_back(double t)` | `double` | goes a little past the end and comes back |
| `Ease::out_bounce(double t)` | `double` | bounces at the end |
| `Ease::in_bounce(double t)` | `double` | bounces at the start |
| `Ease::out_elastic(double t)` | `double` | swings around the end like a spring |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
