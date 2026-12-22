# `<metrics>` — numbers that say how good a model is: accuracy, confusion matrix, precision, recall, F1, mean errors, R squared, log loss

Version 0.1.0 · source: [`libs/metrics.j`](../libs/metrics.j) · license MPL-2.0

## Install and use

```
jex install metrics        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove metrics         # take it away
```

In your program:

```
#import <metrics>
```

Build: `jexcmp program.jex -o program`

## What it is

The scores of a model, with the definitions of scikit-learn: for classes (accuracy, the confusion matrix, precision, recall, F1, macro F1, log loss) and for numbers (mse, mae, rmse, r2).

## The first minute

```
#import <metrics>
i64[] cm = Metrics::confusion(truth, guess, 3);
double f = Metrics::macro_f1(cm, 3);
double e = Metrics::rmse(y, p);
```

## The calls you need

| call | what it gives |
|---|---|
| `Metrics::accuracy(truth, guess)` | the share that is equal |
| `Metrics::confusion(truth, guess, classes)` | classes x classes counts (row = truth) |
| `precision` `recall` `f1(cm, classes, c)` / `macro_f1(cm, classes)` | per class / the mean |
| `mse` `mae` `rmse` `r2(y, p)` | errors of numbers |
| `log_loss(truth, probs, classes)` | the mean of -ln of the true class (cut at 1e-15) |
| `argmax_rows(scores, rows, cols)` | the class that a model picks |

## Mistakes that people make

* Lists of different lengths, an empty list, a class outside `0 .. classes - 1` stop the program (`panic: ...`): they are mistakes of the caller.
* A class that is never guessed has precision 0.0 (and recall 0.0 when it never appears): the macro F1 counts it, as scikit-learn does.
* `r2` of a constant `y` is 1.0 or 0.0, not an error.

## Memory

`confusion` makes `classes * classes` numbers; the rest allocates nothing.

## Cost

Every call is one pass over the lists (`confusion` one pass, `precision` one column).

## See also

`<dataset>` (the table), `<kmeans>`, `<xtorch>` and `<mlp>` (the models).

## About (the header of the library)

```
metrics 0.1.0 -- numbers that say how good a model is: accuracy, confusion matrix, precision, recall, F1, mean errors, R squared, log loss.   #import <metrics>   (license: MPL-2.0)
  using Metrics;   // the short form: then write the calls without Metrics::   (the full form Metrics::name(...) always works)
  double acc = Metrics::accuracy(truth, guess);                 // truth, guess: i64[] of class numbers 0 .. classes - 1; the share that is equal
  i64[] cm = Metrics::confusion(truth, guess, 3);               // 3 x 3, row = the true class, column = the guess: cm[t * 3 + g]
  double p = Metrics::precision(cm, 3, 1);  Metrics::recall(cm, 3, 1);  Metrics::f1(cm, 3, 1);  Metrics::macro_f1(cm, 3);
  double e = Metrics::mse(y, p);  Metrics::mae(y, p);  Metrics::rmse(y, p);  Metrics::r2(y, p);          // y, p: double[]
  double ll = Metrics::log_loss(truth, probs, 3);               // probs: rows * 3 numbers, row by row; the mean of -ln(p of the true class), p cut to 1e-15 .. 1
  i64[] g = Metrics::argmax_rows(scores, rows, cols);           // the column of the biggest number in each row (the first on a tie)
The definitions are those of scikit-learn (the tests are compared with numpy written from them): a share with nothing to divide (a class that was never guessed) is 0.0; r2 of a
constant y is 1.0 for a perfect guess and 0.0 otherwise. Lists of different lengths, a class outside 0 .. classes - 1 and an empty list stop the program with a message (a mistake of the caller).
```

## Example

File `examples/metrics.jex`; build and run it:

```
jexcmp examples/metrics.jex -o metrics && ./metrics
```

```jex
// how good is a model: the confusion matrix, the share of right guesses, precision, recall and F1 of a class
#import <stdlib>
#import <metrics>

fnv main() {
    i64[] truth = arr(6); truth.push(0); truth.push(1); truth.push(2); truth.push(2); truth.push(1); truth.push(0);
    i64[] guess = arr(6); guess.push(0); guess.push(2); guess.push(2); guess.push(2); guess.push(1); guess.push(1);
    jout << "accuracy " << Metrics::accuracy(truth, guess) << "\n";
    i64[] cm = Metrics::confusion(truth, guess, 3);
    for t in 0..3 { jout << cm[t * 3] << " " << cm[t * 3 + 1] << " " << cm[t * 3 + 2] << "\n"; }
    jout << "class 2: precision " << Metrics::precision(cm, 3, 2) << ", recall " << Metrics::recall(cm, 3, 2) << ", f1 " << Metrics::f1(cm, 3, 2) << "\n";
    jout << "macro f1 " << Metrics::macro_f1(cm, 3) << "\n";
}
```

Output:

```
accuracy 0.666667
1 1 0
0 1 1
0 0 2
class 2: precision 0.666667, recall 1.000000, f1 0.800000
macro f1 0.655556
```
