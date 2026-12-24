// metrics 0.1.0 -- numbers that say how good a model is: accuracy, confusion matrix, precision, recall, F1, mean errors, R squared, log loss.   #import <metrics>   (license: MPL-2.0)
//   using Metrics;   // the short form: then write the calls without Metrics::   (the full form Metrics::name(...) always works)
//   double acc = Metrics::accuracy(truth, guess);                 // truth, guess: i64[] of class numbers 0 .. classes - 1; the share that is equal
//   i64[] cm = Metrics::confusion(truth, guess, 3);               // 3 x 3, row = the true class, column = the guess: cm[t * 3 + g]
//   double p = Metrics::precision(cm, 3, 1);  Metrics::recall(cm, 3, 1);  Metrics::f1(cm, 3, 1);  Metrics::macro_f1(cm, 3);
//   double e = Metrics::mse(y, p);  Metrics::mae(y, p);  Metrics::rmse(y, p);  Metrics::r2(y, p);          // y, p: double[]
//   double ll = Metrics::log_loss(truth, probs, 3);               // probs: rows * 3 numbers, row by row; the mean of -ln(p of the true class), p cut to 1e-15 .. 1
//   i64[] g = Metrics::argmax_rows(scores, rows, cols);           // the column of the biggest number in each row (the first on a tie)
// The definitions are those of scikit-learn (the tests are compared with numpy written from them): a share with nothing to divide (a class that was never guessed) is 0.0; r2 of a
// constant y is 1.0 for a perfect guess and 0.0 otherwise. Lists of different lengths, a class outside 0 .. classes - 1 and an empty list stop the program with a message (a mistake of the caller).
#import <stdlib>

struct Metrics {
    // a mistake of the caller: print "panic: text" and stop (Sys::panic; the bare panic() of LANGUAGE.md is not in jexcmp 1.2.49.11)
    static void stop(String m) { Sys::panic(m.c()); }
    static void same_length(i64 a, i64 b) { if a != b { Metrics::stop("Metrics: the two lists have different lengths (" + stg(a) + " and " + stg(b) + ")"); } }

    // the share of the places where the two lists are equal
    static double accuracy(i64[] truth, i64[] guess) {
        Metrics::same_length(truth.len, guess.len);
        if truth.len == 0 { Metrics::stop("Metrics: an empty list"); }
        i64 right = 0;
        for i = 0 < truth.len; i++ { if truth[i] == guess[i] { right += 1; } }
        return (double)right / (double)truth.len;
    }

    // classes x classes counts: row = the true class, column = the guess
    static i64[] confusion(i64[] truth, i64[] guess, i64 classes) {
        Metrics::same_length(truth.len, guess.len);
        if classes < 1 { Metrics::stop("Metrics: classes must be 1 or more"); }
        i64[] cm = arr(classes * classes + 1);
        for i = 0 < classes * classes; i++ { cm.push(0); }
        for i = 0 < truth.len; i++ {
            if truth[i] < 0 || truth[i] >= classes || guess[i] < 0 || guess[i] >= classes { Metrics::stop("Metrics: a class number outside 0 .. " + stg(classes - 1)); }
            cm[truth[i] * classes + guess[i]] += 1;
        }
        return cm;
    }

    // of the ones guessed as class c, the share that is class c (0.0 when nothing was guessed as c)
    static double precision(i64[] cm, i64 classes, i64 c) {
        i64 col = 0;
        for t = 0 < classes; t++ { col += cm[t * classes + c]; }
        if col == 0 { return 0.0; }
        return (double)cm[c * classes + c] / (double)col;
    }

    // of the ones that are class c, the share that was found (0.0 when there is none of class c)
    static double recall(i64[] cm, i64 classes, i64 c) {
        i64 row = 0;
        for g = 0 < classes; g++ { row += cm[c * classes + g]; }
        if row == 0 { return 0.0; }
        return (double)cm[c * classes + c] / (double)row;
    }

    static double f1(i64[] cm, i64 classes, i64 c) {
        double p = Metrics::precision(cm, classes, c);
        double r = Metrics::recall(cm, classes, c);
        if p + r == 0.0 { return 0.0; }
        return 2.0 * p * r / (p + r);
    }

    // the mean of the F1 of every class (the classes count equally)
    static double macro_f1(i64[] cm, i64 classes) {
        double s = 0.0;
        for c = 0 < classes; c++ { s += Metrics::f1(cm, classes, c); }
        return s / (double)classes;
    }

    static double mse(double[] y, double[] p) {
        Metrics::same_length(y.len, p.len);
        if y.len == 0 { Metrics::stop("Metrics: an empty list"); }
        double s = 0.0;
        for i = 0 < y.len; i++ { double d = y[i] - p[i]; s += d * d; }
        return s / (double)y.len;
    }
    static double rmse(double[] y, double[] p) { return Math::sqrt(Metrics::mse(y, p)); }
    static double mae(double[] y, double[] p) {
        Metrics::same_length(y.len, p.len);
        if y.len == 0 { Metrics::stop("Metrics: an empty list"); }
        double s = 0.0;
        for i = 0 < y.len; i++ { double d = y[i] - p[i]; if d < 0.0 { d = 0.0 - d; } s += d; }
        return s / (double)y.len;
    }

    // 1 - (sum of the squared errors) / (sum of the squares round the mean of y)
    static double r2(double[] y, double[] p) {
        Metrics::same_length(y.len, p.len);
        if y.len == 0 { Metrics::stop("Metrics: an empty list"); }
        double mean = 0.0;
        for i = 0 < y.len; i++ { mean += y[i]; }
        mean = mean / (double)y.len;
        double res = 0.0;
        double tot = 0.0;
        for i = 0 < y.len; i++ { double d = y[i] - p[i]; res += d * d; double e = y[i] - mean; tot += e * e; }
        if tot == 0.0 {
            if res == 0.0 { return 1.0; }
            return 0.0;
        }
        return 1.0 - res / tot;
    }

    // the mean of -ln(the probability of the true class); probs has rows * classes numbers
    static double log_loss(i64[] truth, double[] probs, i64 classes) {
        if truth.len == 0 { Metrics::stop("Metrics: an empty list"); }
        if probs.len != truth.len * classes { Metrics::stop("Metrics: probs must have rows * classes numbers"); }
        double s = 0.0;
        for i = 0 < truth.len; i++ {
            if truth[i] < 0 || truth[i] >= classes { Metrics::stop("Metrics: a class number outside 0 .. " + stg(classes - 1)); }
            double p = probs[i * classes + truth[i]];
            if p < 0.000000000000001 { p = 0.000000000000001; }
            if p > 1.0 { p = 1.0; }
            s += 0.0 - Math::log(p);
        }
        return s / (double)truth.len;
    }

    // the column of the biggest number of each row
    static i64[] argmax_rows(double[] scores, i64 rows, i64 cols) {
        if scores.len != rows * cols { Metrics::stop("Metrics: scores must have rows * cols numbers"); }
        i64[] out = arr(rows + 1);
        for r = 0 < rows; r++ {
            i64 best = 0;
            for c = 1 < cols; c++ { if scores[r * cols + c] > scores[r * cols + best] { best = c; } }
            out.push(best);
        }
        return out;
    }
}
