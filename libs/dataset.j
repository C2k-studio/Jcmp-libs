// dataset 0.1.0 -- the table of numbers that a model learns from: CSV, scaling, one-hot, mix and split, batches.   #import <dataset>   (license: MPL-2.0)
//   using Dataset;   // the short form: then write the calls without Dataset::   (the full form Dataset::name(...) always works)
//   A table is a double[] of rows * cols numbers, row by row (no struct: it goes to <xtorch> Tensor32::from_list(rows, cols, table) or to <kmeans> as it is).
//   bool ok; i64 rows; i64 cols;  double[] x = Dataset::from_csv(text, true, @rows, @cols, @ok);     // a CSV of numbers (the first line is a header when true); ok false: a field is not a number
//   double[] z = Dataset::zscore(x, rows, cols);   double[] m = Dataset::minmax(x, rows, cols);      // each column: (x - mean) / std (std of the whole column), or (x - min) / (max - min)
//   double[] hot = Dataset::one_hot(labels, 3);                                                        // labels: i64[] of 0 .. 2 -> rows * 3 numbers
//   Split s = Dataset::split(rows, 0.2, 42);   double[] test = Dataset::take_rows(x, cols, s.test);   // a mixed order of the rows, 20 % (rounded up, as scikit-learn) to test
//   double[] b = Dataset::batch(x, rows, cols, 64, 32);                                                // the rows 64 .. 95 (fewer at the end)
// The same seed gives the same order (an LCG and a Fisher-Yates mix: not the order of numpy). A column that does not change is 0 after zscore and after minmax (scikit-learn does the same).
// The mistakes of the caller (a table of the wrong size, a label outside 0 .. classes - 1, a share outside 0 .. 1) stop the program with a message.
#import <stdlib>

struct Split {
    i64[] train;                     // the numbers of the rows to learn from
    i64[] test;                      // the numbers of the rows to check with
    void free(self) { self.train.free(); self.test.free(); }
}

struct Dataset {
    static void stop(String m) { Sys::panic(m.c()); }
    static void check_size(double[] x, i64 rows, i64 cols) { if rows < 0 || cols < 1 || x.len != rows * cols { Dataset::stop("Dataset: the table must have rows * cols numbers"); } }

    // a CSV of numbers: rows and cols are set; ok is false when a field is not a number or the lines have different numbers of fields (the table is then empty)
    static double[] from_csv(String text, bool header, i64^ rows, i64^ cols, bool^ ok) {
        double[] out = arr(16);
        rows[0] = 0;
        cols[0] = 0;
        ok[0] = true;
        String[] lines = text.split("\n");
        i64 first = 0;
        if header { first = 1; }
        for i = first < lines.len; i++ {
            String line = lines[i].trim();
            if line.len == 0 { continue; }
            String[] f = line.split(",");
            if cols[0] == 0 { cols[0] = f.len; }
            if f.len != cols[0] { ok[0] = false; out.clear(); rows[0] = 0; cols[0] = 0; return out; }
            for k = 0 < f.len; k++ {
                String cell = f[k].trim();
                if !Dataset::is_number(cell) { ok[0] = false; out.clear(); rows[0] = 0; cols[0] = 0; return out; }
                out.push(cell.to_double());
            }
            rows[0] += 1;
        }
        return out;
    }

    // digits with one optional sign, one optional point, one optional exponent (e or E with a sign): the numbers that a CSV has
    static bool is_number(String s) {
        if s.len == 0 { return false; }
        i64 i = 0;
        if s[0] == '-' || s[0] == '+' { i = 1; }
        i64 digits = 0;
        bool point = false;
        while i < s.len && ((s[i] >= '0' && s[i] <= '9') || (s[i] == '.' && !point)) {
            if s[i] == '.' { point = true; } else { digits += 1; }
            i += 1;
        }
        if digits == 0 { return false; }
        if i < s.len && (s[i] == 'e' || s[i] == 'E') {
            i += 1;
            if i < s.len && (s[i] == '-' || s[i] == '+') { i += 1; }
            i64 ed = 0;
            while i < s.len && s[i] >= '0' && s[i] <= '9' { i += 1; ed += 1; }
            if ed == 0 { return false; }
        }
        return i == s.len;
    }

    // every column (x - mean) / std; std is of the whole column (divide by rows); a column that does not change gives 0
    static double[] zscore(double[] x, i64 rows, i64 cols) {
        Dataset::check_size(x, rows, cols);
        double[] out = arr(rows * cols + 1);
        for i = 0 < rows * cols; i++ { out.push(0.0); }
        for c = 0 < cols; c++ {
            double mean = 0.0;
            for r = 0 < rows; r++ { mean += x[r * cols + c]; }
            if rows > 0 { mean = mean / (double)rows; }
            double var = 0.0;
            for r = 0 < rows; r++ { double d = x[r * cols + c] - mean; var += d * d; }
            if rows > 0 { var = var / (double)rows; }
            double sd = Math::sqrt(var);
            if sd < 0.0000000000000001 { sd = 1.0; }
            for r = 0 < rows; r++ { out[r * cols + c] = (x[r * cols + c] - mean) / sd; }
        }
        return out;
    }

    // every column (x - min) / (max - min); a column that does not change gives 0
    static double[] minmax(double[] x, i64 rows, i64 cols) {
        Dataset::check_size(x, rows, cols);
        double[] out = arr(rows * cols + 1);
        for i = 0 < rows * cols; i++ { out.push(0.0); }
        for c = 0 < cols; c++ {
            double lo = 0.0;
            double hi = 0.0;
            for r = 0 < rows; r++ {
                double v = x[r * cols + c];
                if r == 0 || v < lo { lo = v; }
                if r == 0 || v > hi { hi = v; }
            }
            double span = hi - lo;
            if span == 0.0 { span = 1.0; }
            for r = 0 < rows; r++ { out[r * cols + c] = (x[r * cols + c] - lo) / span; }
        }
        return out;
    }

    // labels 0 .. classes - 1 as rows of classes numbers (1.0 at the label, 0.0 elsewhere)
    static double[] one_hot(i64[] labels, i64 classes) {
        if classes < 1 { Dataset::stop("Dataset: classes must be 1 or more"); }
        double[] out = arr(labels.len * classes + 1);
        for i = 0 < labels.len; i++ {
            if labels[i] < 0 || labels[i] >= classes { Dataset::stop("Dataset: a label outside 0 .. " + stg(classes - 1)); }
            for c = 0 < classes; c++ { if c == labels[i] { out.push(1.0); } else { out.push(0.0); } }
        }
        return out;
    }

    // the numbers 0 .. n - 1 in a mixed order (Fisher-Yates with a simple generator): the same seed, the same order
    static i64[] shuffled(i64 n, i64 seed) {
        i64[] a = arr(n + 1);
        for i = 0 < n; i++ { a.push(i); }
        i64 s = seed * 2654435761 + 12345;
        i64 i = n - 1;
        while i > 0 {
            s = (s * 1103515245 + 12345) & 2147483647;
            i64 j = (s >> 8) % (i + 1);
            i64 t = a[i];
            a[i] = a[j];
            a[j] = t;
            i -= 1;
        }
        return a;
    }

    // a mixed order of the rows, the first ceil(rows * test_share) to test and the others to learn from (test_share from 0.0 to 1.0)
    static Split split(i64 rows, double test_share, i64 seed) {
        if test_share < 0.0 || test_share > 1.0 || rows < 0 { Dataset::stop("Dataset: the test share must be from 0.0 to 1.0"); }
        i64[] order = Dataset::shuffled(rows, seed);
        i64 nt = (i64)Math::ceil(test_share * (double)rows - 0.000000001);
        if nt < 0 { nt = 0; }
        if nt > rows { nt = rows; }
        Split s;
        s.test = arr(nt + 1);
        s.train = arr(rows - nt + 1);
        for i = 0 < rows; i++ { if i < nt { s.test.push(order[i]); } else { s.train.push(order[i]); } }
        return s;
    }

    // the rows idx[0], idx[1] ... as a new table
    static double[] take_rows(double[] x, i64 cols, i64[] idx) {
        double[] out = arr(idx.len * cols + 1);
        for i = 0 < idx.len; i++ {
            if (idx[i] + 1) * cols > x.len || idx[i] < 0 { Dataset::stop("Dataset: a row number outside the table"); }
            for c = 0 < cols; c++ { out.push(x[idx[i] * cols + c]); }
        }
        return out;
    }

    // the rows start .. start + size - 1 (fewer at the end of the table; none past it)
    static double[] batch(double[] x, i64 rows, i64 cols, i64 start, i64 size) {
        Dataset::check_size(x, rows, cols);
        double[] out = arr(16);
        for r = start < start + size; r++ {
            if r < 0 || r >= rows { continue; }
            for c = 0 < cols; c++ { out.push(x[r * cols + c]); }
        }
        return out;
    }

    // how many batches of `size` rows: the last may be smaller
    static i64 batch_count(i64 rows, i64 size) {
        if size < 1 { Dataset::stop("Dataset: a batch has 1 row or more"); }
        return (rows + size - 1) / size;
    }
}
