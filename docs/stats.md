# `<stats>` — numbers about a list of numbers

Version 0.9.188 · source: [`libs/stats.j`](../libs/stats.j) · license MPL-2.0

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

## What it is

Numbers about a list of numbers (`double[]`): sum, mean, spread, percentiles, mode, correlation, a fitted line, a histogram, moving averages. Checked against numpy.

## The first minute

```
#import <stats>
double[] xs = arr(3);  xs.push(2.0);  xs.push(4.0);  xs.push(9.0);
jout << Stats::mean(xs) << " " << Stats::percentile(xs, 90.0) << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `sum` `mean` `min` `max` `median` | the basics |
| `variance` `stddev` | of the whole list (divided by n) |
| `sample_variance` `sample_stddev` | divided by n - 1 |
| `percentile(xs, p)` | p from 0 to 100, linear between neighbours (numpy) |
| `mode(xs)` | the commonest, the smallest on a tie |
| `covariance(xs, ys)` `correlation(xs, ys)` | Pearson r |
| `skewness(xs)` | third standardised moment |
| `fit_line(xs, ys)` | `[a, b]` of y = a + b x |
| `moving_average(xs, w)` `cumsum(xs)` `sorted(xs)` | new lists |
| `histogram(xs, bins, lo, hi)` | counts for each step |

## Mistakes that people make

* `variance` divides by n, `sample_variance` by n - 1: pick the one you mean.
* Lists of different lengths give 0.0 for `covariance` and `correlation`, not an error.
* The lists you get back (`sorted`, `cumsum`, `moving_average`, `histogram`) are new: free them.
* An empty list gives 0.0 (an empty list for the list calls).

## Memory

The calls that give a list make a new one; `percentile`, `mode` and `median` make a sorted copy and free it.

## Cost

Sorting is an insertion sort: fine for thousands of numbers, slow for millions.
