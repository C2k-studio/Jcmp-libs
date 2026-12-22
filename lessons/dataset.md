# Lesson: a table for a model

1. `#import <dataset>`. Read numbers: `double[] x = Dataset::from_csv(text, true, @rows, @cols, @ok);` (`true`: the first line is a header).
2. Scale the columns so that none is bigger than the others: `double[] z = Dataset::zscore(x, rows, cols);`.
3. Keep some rows to check with: `Split s = Dataset::split(rows, 0.2, 42);` then `Dataset::take_rows(z, cols, s.train)` and `s.test`.
4. Labels as one-hot rows for a network: `Dataset::one_hot(labels, 3)`.
5. Batches: `for b in 0..Dataset::batch_count(rows, 32) { double[] rowsof = Dataset::batch(z, rows, cols, b * 32, 32); }`.
