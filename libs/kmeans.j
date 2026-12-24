// kmeans 0.1.0 -- groups the rows of a table into k clusters by their closeness (Lloyd's method, a start that needs no random numbers).   #import <kmeans>   (license: MPL-2.0)
//   using Kmeans;   // the short form: then write the calls without Kmeans::   (the full form Kmeans::name(...) always works)
//   double[] x = ...;   // rows * cols numbers, row by row (see <dataset>)
//   Kmeans m = Kmeans::fit(x, rows, cols, 3, 100);       // 3 clusters, at most 100 rounds
//   m.labels[i] is the cluster of row i;  m.centers[c * cols + j] the middle of cluster c;  m.inertia the sum of the squared distances to the middles;  m.rounds how many rounds it took
//   i64 c = m.predict_one(row);    i64[] cs = m.predict(more_x, more_rows);        // the nearest middle (the lowest cluster number on a tie)
// The start is "farthest first": the first middle is row 0, each next one is the row that is farthest from the middles chosen so far (the lowest row on a tie): the same table always gives
// the same answer. The rounds stop when no row changes its cluster. A cluster that loses all its rows keeps its middle.
// Cost: rows * k * cols for each round. The mistakes of the caller (k under 1 or over the rows, a table of the wrong size) stop the program with a message.
#import <stdlib>

struct Kmeans {
    i64 k;
    i64 cols;
    double[] centers;                // k * cols numbers
    i64[] labels;                    // the cluster of each row
    double inertia;
    i64 rounds;

    void free(self) { self.centers.free(); self.labels.free(); }
    static void stop(String m) { Sys::panic(m.c()); }

    // the squared distance of the row r of x to the row c of the middles
    static double dist2(double[] x, i64 r, double[] mid, i64 c, i64 cols) {
        double s = 0.0;
        for j = 0 < cols; j++ { double d = x[r * cols + j] - mid[c * cols + j]; s += d * d; }
        return s;
    }

    static Kmeans fit(double[] x, i64 rows, i64 cols, i64 k, i64 max_rounds) {
        if k < 1 || k > rows { Kmeans::stop("Kmeans: k must be from 1 to the number of rows"); }
        if cols < 1 || x.len != rows * cols { Kmeans::stop("Kmeans: the table must have rows * cols numbers"); }
        Kmeans m;
        m.k = k;
        m.cols = cols;
        m.centers = arr(k * cols + 1);
        m.labels = arr(rows + 1);
        m.inertia = 0.0;
        m.rounds = 0;
        for j = 0 < cols; j++ { m.centers.push(x[j]); }
        // farthest first: the row with the biggest distance to its nearest chosen middle
        for c = 1 < k; c++ {
            i64 best = 0;
            double bd = 0.0 - 1.0;
            for r = 0 < rows; r++ {
                double near = Kmeans::dist2(x, r, m.centers, 0, cols);
                for q = 1 < c; q++ { double d = Kmeans::dist2(x, r, m.centers, q, cols); if d < near { near = d; } }
                if near > bd { bd = near; best = r; }
            }
            for j = 0 < cols; j++ { m.centers.push(x[best * cols + j]); }
        }
        for r = 0 < rows; r++ { m.labels.push(0 - 1); }
        bool changed = true;
        while changed && m.rounds < max_rounds {
            changed = false;
            for r = 0 < rows; r++ {
                i64 best = 0;
                double bd = Kmeans::dist2(x, r, m.centers, 0, cols);
                for c = 1 < k; c++ { double d = Kmeans::dist2(x, r, m.centers, c, cols); if d < bd { bd = d; best = c; } }
                if m.labels[r] != best { m.labels[r] = best; changed = true; }
            }
            // the middles: the mean of the rows of each cluster
            double[] sum = arr(k * cols + 1);
            for i = 0 < k * cols; i++ { sum.push(0.0); }
            i64[] count = arr(k + 1);
            for c = 0 < k; c++ { count.push(0); }
            for r = 0 < rows; r++ {
                count[m.labels[r]] += 1;
                for j = 0 < cols; j++ { sum[m.labels[r] * cols + j] += x[r * cols + j]; }
            }
            for c = 0 < k; c++ {
                if count[c] > 0 { for j = 0 < cols; j++ { m.centers[c * cols + j] = sum[c * cols + j] / (double)count[c]; } }
            }
            m.rounds += 1;
        }
        for r = 0 < rows; r++ { m.inertia += Kmeans::dist2(x, r, m.centers, m.labels[r], cols); }
        return m;
    }

    // the nearest middle to one row (cols numbers)
    i64 predict_one(self, double[] row) {
        if row.len != self.cols { Kmeans::stop("Kmeans: a row must have cols numbers"); }
        i64 best = 0;
        double bd = 0.0;
        for j = 0 < self.cols; j++ { double d = row[j] - self.centers[j]; bd += d * d; }
        for c = 1 < self.k; c++ {
            double s = 0.0;
            for j = 0 < self.cols; j++ { double d = row[j] - self.centers[c * self.cols + j]; s += d * d; }
            if s < bd { bd = s; best = c; }
        }
        return best;
    }

    // the nearest middle to each row of a table
    i64[] predict(self, double[] x, i64 rows) {
        if x.len != rows * self.cols { Kmeans::stop("Kmeans: the table must have rows * cols numbers"); }
        i64[] out = arr(rows + 1);
        for r = 0 < rows; r++ {
            double[] row = arr(self.cols + 1);
            for j = 0 < self.cols; j++ { row.push(x[r * self.cols + j]); }
            out.push(self.predict_one(row));
            row.free();
        }
        return out;
    }
}
