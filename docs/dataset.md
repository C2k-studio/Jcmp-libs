# `<dataset>` — the table of numbers that a model learns from: CSV, scaling, one-hot, split, batches

Version 0.1.0 · source: [`libs/dataset.j`](../libs/dataset.j) · license MPL-2.0

## Install and use

```
jex install dataset        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove dataset         # take it away
```

In your program:

```
#import <dataset>
```

Build: `jexcmp program.jex -o program`

## What it is

A table is a `double[]` of `rows * cols` numbers, row by row. This library reads it from CSV, scales its columns (zscore, minmax), makes one-hot labels, mixes and splits the rows (train and test) and cuts batches.

## The first minute

```
#import <dataset>
bool ok; i64 rows; i64 cols;
double[] x = Dataset::from_csv(text, true, @rows, @cols, @ok);
double[] z = Dataset::zscore(x, rows, cols);
Split s = Dataset::split(rows, 0.2, 42);
```

## The calls you need

| call | what it gives |
|---|---|
| `Dataset::from_csv(text, header, @rows, @cols, @ok)` | the numbers; `ok` false for a bad field or ragged lines |
| `zscore` / `minmax(x, rows, cols)` | scaled columns (a constant column gives 0) |
| `one_hot(labels, classes)` | rows of classes numbers |
| `shuffled(n, seed)` / `split(rows, share, seed)` | a mixed order / `Split` (train, test) |
| `take_rows(x, cols, idx)` / `batch(x, rows, cols, start, size)` / `batch_count(rows, size)` | parts of the table |

## Mistakes that people make

* A table of the wrong size stops the program (`panic`).
* The order of `shuffled` is not the order of numpy: the same seed gives the same order only in this library.
* The test share is rounded **up** (`ceil(share * rows)`), as scikit-learn does.
* A `Split` owns its two lists: use `s.train` and `s.test`, do not pass `s` to a function by value (it is moved).

## Memory

Every call returns a new list; give big tables to the next call without keeping the old ones.

## Cost

One pass over the table for each call; `shuffled` is linear.

## See also

`<metrics>`, `<kmeans>`, `<xtorch>` (`Tensor32::from_list(rows, cols, table)`), `<csvx>` (quoted fields).

## About (the header of the library)

```
dataset 0.1.0 -- the table of numbers that a model learns from: read it from CSV, scale the columns, one-hot labels, mix and split the rows, cut it in batches.   #import <dataset>   (license: MPL-2.0)
  using Dataset;   // the short form: then write the calls without Dataset::   (the full form Dataset::name(...) always works)
  A table is a double[] of rows * cols numbers, row by row (no struct: it goes to <xtorch> Tensor32::from_list(rows, cols, table) or to <kmeans> as it is).
  bool ok; i64 rows; i64 cols;  double[] x = Dataset::from_csv(text, true, @rows, @cols, @ok);     // a CSV of numbers (the first line is a header when true); ok false: a field is not a number
  double[] z = Dataset::zscore(x, rows, cols);   double[] m = Dataset::minmax(x, rows, cols);      // each column: (x - mean) / std (std of the whole column), or (x - min) / (max - min)
  double[] hot = Dataset::one_hot(labels, 3);                                                        // labels: i64[] of 0 .. 2 -> rows * 3 numbers
  Split s = Dataset::split(rows, 0.2, 42);   double[] test = Dataset::take_rows(x, cols, s.test);   // a mixed order of the rows, 20 % (rounded up, as scikit-learn) to test
  double[] b = Dataset::batch(x, rows, cols, 64, 32);                                                // the rows 64 .. 95 (fewer at the end)
The same seed gives the same order (an LCG and a Fisher-Yates mix: not the order of numpy). A column that does not change is 0 after zscore and after minmax (scikit-learn does the same).
The mistakes of the caller (a table of the wrong size, a label outside 0 .. classes - 1, a share outside 0 .. 1) stop the program with a message.
```

## Example

File `examples/dataset.jex`; build and run it:

```
jexcmp examples/dataset.jex -o dataset && ./dataset
```

```jex
// a table of numbers for a model: read it from CSV, scale the columns, split it into rows to learn from and rows to test with
#import <stdlib>
#import <dataset>

fnv main() {
    String csv = "height,weight\n150,50\n160,60\n170,65\n180,80\n";
    bool ok = false;
    i64 rows = 0;
    i64 cols = 0;
    double[] x = Dataset::from_csv(csv, true, @rows, @cols, @ok);
    jout << "ok " << ok << ", " << rows << " rows, " << cols << " columns\n";
    double[] z = Dataset::zscore(x, rows, cols);
    jout << "first row after zscore: " << z[0] << " " << z[1] << "\n";
    double[] m = Dataset::minmax(x, rows, cols);
    jout << "first row after minmax: " << m[0] << " " << m[1] << ", last: " << m[6] << " " << m[7] << "\n";
    Split s = Dataset::split(rows, 0.25, 42);
    jout << "learn from " << s.train.len << " rows, test with " << s.test.len << "\n";
    double[] hot = Dataset::one_hot(Dataset::shuffled(3, 1), 3);
    jout << "one-hot: " << hot.len << " numbers\n";
}
```

Output:

```
ok true, 4 rows, 2 columns
first row after zscore: -1.341641 -1.270171
first row after minmax: 0.000000 0.000000, last: 1.000000 1.000000
learn from 3 rows, test with 1
one-hot: 9 numbers
```
