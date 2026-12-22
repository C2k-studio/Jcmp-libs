# `<kmeans>` — groups the rows of a table into k clusters (Lloyd's method)

Version 0.1.0 · source: [`libs/kmeans.j`](../libs/kmeans.j) · license MPL-2.0

## Install and use

```
jex install kmeans        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove kmeans         # take it away
```

In your program:

```
#import <kmeans>
```

Build: `jexcmp program.jex -o program`

## What it is

K-means clustering with a start that needs no random numbers (the farthest-first rule), so the same table always gives the same answer.

## The first minute

```
#import <kmeans>
Kmeans m = Kmeans::fit(x, rows, cols, 3, 100);
// m.labels[i], m.centers[c * cols + j], m.inertia, m.rounds
i64 c = m.predict_one(row);
```

## The calls you need

| call | what it gives |
|---|---|
| `Kmeans::fit(x, rows, cols, k, max_rounds)` | the model |
| `m.labels` `m.centers` `m.inertia` `m.rounds` | the answer |
| `m.predict_one(row)` / `m.predict(x, rows)` | the nearest middle |

## Mistakes that people make

* Scale the columns first (`<dataset>`): a column in thousands decides everything.
* The start is farthest-first: one far outlier becomes a middle. For noisy data take a bigger `k` or clean the outliers.
* `k` over the number of rows stops the program.
* `m.centers` and `m.labels` are owned by `m`: do not pass `m` to a function by value (it is moved); call its methods.

## Memory

`k * cols` numbers for the middles and `rows` labels.

## Cost

`rows * k * cols` for each round; the start is `rows * k * k * cols`.

## See also

`<dataset>`, `<metrics>`, `<geom>`.

## About (the header of the library)

```
kmeans 0.1.0 -- groups the rows of a table into k clusters by their closeness (Lloyd's method, a start that needs no random numbers).   #import <kmeans>   (license: MPL-2.0)
  using Kmeans;   // the short form: then write the calls without Kmeans::   (the full form Kmeans::name(...) always works)
  double[] x = ...;   // rows * cols numbers, row by row (see <dataset>)
  Kmeans m = Kmeans::fit(x, rows, cols, 3, 100);       // 3 clusters, at most 100 rounds
  m.labels[i] is the cluster of row i;  m.centers[c * cols + j] the middle of cluster c;  m.inertia the sum of the squared distances to the middles;  m.rounds how many rounds it took
  i64 c = m.predict_one(row);    i64[] cs = m.predict(more_x, more_rows);        // the nearest middle (the lowest cluster number on a tie)
The start is "farthest first": the first middle is row 0, each next one is the row that is farthest from the middles chosen so far (the lowest row on a tie): the same table always gives
the same answer, and two rows that are equal never start two clusters when another row is farther. The rounds stop when no row changes its cluster. A cluster that loses all its rows keeps its middle.
Cost: rows * k * cols for each round. The mistakes of the caller (k under 1 or over the rows, a table of the wrong size) stop the program with a message.
```

## Example

File `examples/kmeans.jex`; build and run it:

```
jexcmp examples/kmeans.jex -o kmeans && ./kmeans
```

```jex
// group the rows of a table into clusters
#import <stdlib>
#import <kmeans>

fnv main() {
    double[] x = arr(13);
    x.push(0.0); x.push(0.0);  x.push(0.5); x.push(0.2);  x.push(0.1); x.push(0.4);       // one group near (0, 0)
    x.push(9.0); x.push(9.0);  x.push(9.5); x.push(8.8);  x.push(8.7); x.push(9.3);       // another near (9, 9)
    Kmeans m = Kmeans::fit(x, 6, 2, 2, 100);
    jout << "rounds " << m.rounds << ", inertia " << m.inertia << "\n";
    for i in 0..6 { jout << "row " << i << " -> cluster " << m.labels[i] << "\n"; }
    jout << "middle of cluster 1: " << m.centers[2] << " " << m.centers[3] << "\n";
    double[] p = arr(3);
    p.push(8.0); p.push(8.0);
    jout << "the point (8, 8) is in cluster " << m.predict_one(p) << "\n";
}
```

Output:

```
rounds 2, inertia 0.673333
row 0 -> cluster 0
row 1 -> cluster 0
row 2 -> cluster 0
row 3 -> cluster 1
row 4 -> cluster 1
row 5 -> cluster 1
middle of cluster 1: 9.066667 9.033333
the point (8, 8) is in cluster 1
```
