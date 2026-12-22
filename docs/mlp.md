# `<mlp>` — train a small network in a few lines (on top of <xtorch>)

Version 0.1.4 · source: [`libs/mlp.j`](../libs/mlp.j) · license MPL-2.0

## Install and use

```
jex install mlp xtorch        # fetch it (once)
jex list                # every library; a * marks the ones installed
jex remove mlp         # take it away
```

In your program:

```
#import <xtorch>
#import <mlp>
```

Build: `jexcmp program.jex -o program`

It uses: [`<xtorch>`](xtorch.md) (installed with the same command above).

## What it is

A small network trained in a few lines, on top of `<xtorch>`: layers with an activation (relu, tanh, sigmoid, gelu), AdamW, a cosine schedule, classes with softmax cross entropy, save and load.

## The first minute

```
#import <mlp>
i64[] sizes = arr(3); sizes.push(2); sizes.push(16); sizes.push(1);
Mlp net = Mlp::make(sizes, Mlp::TANH(), 1);
net.fit(x, y, 300, 0.01);
Tensor32 p = net.predict(x);
```

## The calls you need

| call | what it does |
|---|---|
| `Mlp::make(sizes, act, seed)` | the net |
| `net.fit(x, y, epochs, lr)` / `net.fit_classes(x, labels, epochs, lr)` | train (returns the last loss; `net.history` has each epoch) |
| `net.predict(x)` / `net.loss_on(x, y)` / `net.accuracy(x, labels)` / `net.classify_row(x, r)` | use it |
| `net.save(path)` / `Mlp::load(path)` | the weights and the `.cfg` line |

## Mistakes that people make

* A `Graph` and a `Tensor32` passed to your own function by value are moved: keep them in globals or call methods.
* The same seed gives the same run; change `net.seed` for another one.
* `Mlp::load` of a missing file gives a net with no layers, not an error.

## Memory

The weights (4 bytes each) and their AdamW moments (two more copies); a batch of 32 rows by default.

## Cost

One epoch is rows / batch steps, each a forward and a backward pass through `<xtorch>` (the matrix products use the NEON micro-kernel).

## About (the header of the library)

```
mlp 0.1.4 -- train a small network in a few lines (on top of <xtorch>).   #import <mlp>
using Mlp;   // the short form: then write the calls without Mlp::   (the full form Mlp::name(...) always works)
int[] sizes = arr(3);  sizes.push(2); sizes.push(16); sizes.push(1);
Mlp net = Mlp::make(sizes, Mlp::TANH(), 1);                  // layers 2 -> 16 -> 1; the activation between them; the seed
net.fit(x, y, 300, 0.01);                                   // x: Tensor32 (rows of inputs), y: Tensor32 (rows of outputs); 300 epochs, learning rate
Tensor32 p = net.predict(x);                                // the outputs
double e = net.loss_on(x, y);                               // the mean squared error
For classes (the last layer gives one number for each class, the labels are 0 .. classes - 1):
Mlp c = Mlp::make(sizes, Mlp::RELU(), 1);   c.fit_classes(x, labels, 100, 0.01);   double a = c.accuracy(x, labels);   int k = c.classify_row(x, 0);
net.save("net.mlp");   Mlp m = Mlp::load("net.mlp");
Settings (change a field before fit): net.batch (rows in a step, 32), net.decay (weight decay of AdamW, 0.0), net.clip (largest gradient norm, 5.0),
net.every (print the loss every this many epochs, 0 = silent, the default), net.cosine (1: the learning rate falls along a cosine to a tenth).
fit returns the last loss; net.history has the loss of every epoch. The rows are shuffled in every epoch.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Mlp`

| field | type | what it is |
|---|---|---|
| `g` | `Graph` |  |
| `layers` | `Linear[]` |  |
| `sizes` | `i64[]` |  |
| `act` | `i64` |  |
| `seed` | `i64` |  |
| `batch` | `i64` |  |
| `decay` | `double` |  |
| `clip` | `double` |  |
| `every` | `i64` |  |
| `cosine` | `i64` |  |
| `history` | `double[]` |  |

| call | gives | what it does |
|---|---|---|
| `Mlp::RELU()` | `i64` |  |
| `Mlp::TANH()` | `i64` |  |
| `Mlp::SIGMOID()` | `i64` |  |
| `Mlp::GELU()` | `i64` |  |
| `Mlp::make(i64[] sizes, i64 act, i64 seed)` | `Mlp` |  |
| `x.forward(i64 x)` | `i64` | the output node for the input node x |
| `x.predict(Tensor32 x)` | `Tensor32` |  |
| `x.loss_on(Tensor32 x, Tensor32 y)` | `double` |  |
| `x.classify_row(Tensor32 x, i64 row)` | `i64` |  |
| `x.accuracy(Tensor32 x, i64[] labels)` | `double` |  |
| `x.rate_at(i64 epoch, i64 epochs, double lr)` | `double` |  |
| `x.fit(Tensor32 x, Tensor32 y, i64 epochs, double lr)` | `double` | mean squared error; y has the outputs of every row |
| `x.fit_classes(Tensor32 x, i64[] labels, i64 epochs, double lr)` | `double` | softmax cross entropy; labels[r] is the class of row r |
| `x.run(Tensor32 x, Tensor32 y, i64[] labels, i64 kind, i64 epochs, double lr)` | `double` |  |
| `x.save(String path)` | `bool` |  |
| `Mlp::load(String path)` | `Mlp` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `null_labels()` | `i64[]` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
