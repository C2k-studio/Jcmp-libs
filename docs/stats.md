# `<stats>` — numbers about a list of numbers

Version 0.9.187 · source: [`libs/stats.j`](../libs/stats.j) · license MPL-2.0

## Install and use

```
jex install stats        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove stats         # take it away
```

In your program:

```
#import <stats>
```

Build: `jexcmp program.jex -o program`

Sum, mean, minimum, maximum, variance, deviation and median of a `double[]`.

## About (the header of the library)

```
Stats: numbers about a list of numbers (double[]). #import <math>   using math::stats;
double[] xs = arr(3);   xs.push(2.0);   xs.push(4.0);   xs.push(9.0);   double m = Stats::mean(xs);
```

## Example

File `examples/stats.jex`; build and run it:

```
jexcmp examples/stats.jex -o stats && ./stats
```

```jex
#import <stdlib>
#import <math>
using math::stats;
void main() {
    double[] xs = arr(4);
    xs.push(2.0); xs.push(4.0); xs.push(4.0); xs.push(9.0);
    cout << Stats::mean(xs) << " " << Stats::median(xs) << " " << Stats::min(xs) << " " << Stats::max(xs) << "\n";
}
```

What it prints:

```
4.750000 4.000000 2.000000 9.000000
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Stats`

Stats: numbers about a list of numbers (double[]). #import <math>   using math::stats; double[] xs = arr(3);   xs.push(2.0);   xs.push(4.0);   xs.push(9.0);   double m = Stats::mean(xs);

| call | gives | what it does |
|---|---|---|
| `Stats::sum(double[] xs)` | `double` | the sum |
| `Stats::mean(double[] xs)` | `double` | the mean |
| `Stats::min(double[] xs)` | `double` | the smallest |
| `Stats::max(double[] xs)` | `double` | the biggest |
| `Stats::variance(double[] xs)` | `double` | the variance of the whole list (divided by n) |
| `Stats::stddev(double[] xs)` | `double` | the standard deviation |
| `Stats::median(double[] xs)` | `double` | the middle value (the mean of the two middle ones if the number is even) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
