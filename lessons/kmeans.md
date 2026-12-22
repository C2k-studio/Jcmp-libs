# Lesson: group rows that look alike

1. `#import <kmeans>`; rows in a `double[]`, row by row.
2. `Kmeans m = Kmeans::fit(x, rows, cols, 3, 100);`
3. `m.labels[i]` is the group of row i; `m.predict_one(row)` places a new row.
