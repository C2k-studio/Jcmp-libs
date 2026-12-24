// stats 0.10.0 -- numbers about a list of numbers (double[]): sum, mean, spread, percentiles, correlation, a fitted line, a histogram.   #import <stats>   (license: MPL-2.0)
//   using Stats;   // the short form: then write the calls without Stats::   (the full form Stats::name(...) always works)
//   double[] xs = arr(3);   xs.push(2.0);   xs.push(4.0);   xs.push(9.0);   double m = Stats::mean(xs);
//   Stats::percentile(xs, 90.0)  Stats::sample_stddev(xs)  Stats::correlation(xs, ys)  Stats::fit_line(xs, ys) ([a, b] of y = a + b x)  Stats::moving_average(xs, 3)  Stats::histogram(xs, 5, 0.0, 10.0)  Stats::mode(xs)  Stats::cumsum(xs)
struct Stats {
    static double sum(double[] xs) {
        double s = 0.0;
        for i = 0 < xs.len; i++ { s += xs[i]; }
        return s;
    }
    static double mean(double[] xs) {
        if xs.len == 0 { return 0.0; }
        return Stats::sum(xs) / (double)xs.len;
    }
    static double min(double[] xs) {
        if xs.len == 0 { return 0.0; }
        double m = xs[0];
        for i = 1 < xs.len; i++ { if xs[i] < m { m = xs[i]; } }
        return m;
    }
    static double max(double[] xs) {
        if xs.len == 0 { return 0.0; }
        double m = xs[0];
        for i = 1 < xs.len; i++ { if xs[i] > m { m = xs[i]; } }
        return m;
    }
    // the variance of the whole list (divided by n)
    static double variance(double[] xs) {
        if xs.len == 0 { return 0.0; }
        double m = Stats::mean(xs);
        double s = 0.0;
        for i = 0 < xs.len; i++ { s += (xs[i] - m) * (xs[i] - m); }
        return s / (double)xs.len;
    }
    static double stddev(double[] xs) { return Math::sqrt(Stats::variance(xs)); }
    // the middle value (the mean of the two middle ones if the number is even)
    static double median(double[] xs) {
        i64 n = xs.len;
        if n == 0 { return 0.0; }
        double[] c = arr(n);
        for i = 0 < n; i++ { c.push(xs[i]); }
        for i = 1 < n; i++ {
            double v = c[i];
            i64 j = i - 1;
            while j >= 0 && c[j] > v {
                c[j + 1] = c[j];
                j -= 1;
            }
            c[j + 1] = v;
        }
        double r = c[n / 2];
        if n % 2 == 0 { r = (c[n / 2 - 1] + c[n / 2]) / 2.0; }
        c.free();
        return r;
    }
    // ---- 0.10.0 ----
    // a sorted copy (the list you give is not changed)
    static double[] sorted(double[] xs) {
        i64 n = xs.len;
        double[] c = arr(n + 1);
        for i = 0 < n; i++ { c.push(xs[i]); }
        for i = 1 < n; i++ {
            double v = c[i];
            i64 j = i - 1;
            while j >= 0 && c[j] > v { c[j + 1] = c[j]; j -= 1; }
            c[j + 1] = v;
        }
        return c;
    }
    // the variance of a sample (divided by n - 1); 0.0 for fewer than 2 numbers
    static double sample_variance(double[] xs) {
        if xs.len < 2 { return 0.0; }
        double m = Stats::mean(xs);
        double s = 0.0;
        for i = 0 < xs.len; i++ { s += (xs[i] - m) * (xs[i] - m); }
        return s / (double)(xs.len - 1);
    }
    static double sample_stddev(double[] xs) { return Math::sqrt(Stats::sample_variance(xs)); }
    // the p-th percentile (p from 0 to 100) with linear steps between the neighbours, the way numpy.percentile does; p outside 0 .. 100 is cut; 0.0 for an empty list
    static double percentile(double[] xs, double p) {
        i64 n = xs.len;
        if n == 0 { return 0.0; }
        if p < 0.0 { p = 0.0; }
        if p > 100.0 { p = 100.0; }
        double[] c = Stats::sorted(xs);
        double pos = p / 100.0 * (double)(n - 1);
        i64 lo = (i64)pos;
        double frac = pos - (double)lo;
        double r = c[lo];
        if lo + 1 < n { r = c[lo] + (c[lo + 1] - c[lo]) * frac; }
        c.free();
        return r;
    }
    // the value that is there most often (the smallest one on a tie); 0.0 for an empty list
    static double mode(double[] xs) {
        i64 n = xs.len;
        if n == 0 { return 0.0; }
        double[] c = Stats::sorted(xs);
        double best = c[0];
        i64 bestn = 0;
        i64 run = 0;
        for i = 0 < n; i++ {
            if i > 0 && c[i] == c[i - 1] { run += 1; } else { run = 1; }
            if run > bestn { bestn = run; best = c[i]; }
        }
        c.free();
        return best;
    }
    // the covariance of two lists of the same length (divided by n); 0.0 when the lengths differ or are 0
    static double covariance(double[] xs, double[] ys) {
        if xs.len != ys.len || xs.len == 0 { return 0.0; }
        double mx = Stats::mean(xs);
        double my = Stats::mean(ys);
        double s = 0.0;
        for i = 0 < xs.len; i++ { s += (xs[i] - mx) * (ys[i] - my); }
        return s / (double)xs.len;
    }
    // Pearson's r, -1 .. 1; 0.0 when a list has no spread, the lengths differ, or there are none
    static double correlation(double[] xs, double[] ys) {
        double sx = Stats::stddev(xs);
        double sy = Stats::stddev(ys);
        if sx == 0.0 || sy == 0.0 { return 0.0; }
        return Stats::covariance(xs, ys) / (sx * sy);
    }
    // the third standardised moment (0 for a symmetric list); 0.0 when there is no spread
    static double skewness(double[] xs) {
        double sd = Stats::stddev(xs);
        if sd == 0.0 { return 0.0; }
        double m = Stats::mean(xs);
        double s = 0.0;
        for i = 0 < xs.len; i++ { double d = (xs[i] - m) / sd; s += d * d * d; }
        return s / (double)xs.len;
    }
    // the running sum: out[i] = xs[0] + .. + xs[i]
    static double[] cumsum(double[] xs) {
        double[] o = arr(xs.len + 1);
        double s = 0.0;
        for i = 0 < xs.len; i++ { s += xs[i]; o.push(s); }
        return o;
    }
    // the mean of each window of `w` neighbours: xs.len - w + 1 numbers; an empty list when w < 1 or w > xs.len
    static double[] moving_average(double[] xs, i64 w) {
        double[] o = arr(xs.len + 1);
        if w < 1 || w > xs.len { return o; }
        for i = 0 < xs.len - w + 1; i++ {
            double s = 0.0;
            for k = 0 < w; k++ { s += xs[i + k]; }
            o.push(s / (double)w);
        }
        return o;
    }
    // how many numbers fall in each of `bins` equal steps from lo up to hi (a number equal to hi goes in the last one; numbers outside lo .. hi are not counted)
    static i64[] histogram(double[] xs, i64 bins, double lo, double hi) {
        i64[] o = arr(bins + 1);
        if bins < 1 || hi <= lo { return o; }
        for b = 0 < bins; b++ { o.push(0); }
        for i = 0 < xs.len; i++ {
            double x = xs[i];
            if x < lo || x > hi { continue; }
            i64 b = (i64)((x - lo) / (hi - lo) * (double)bins);
            if b >= bins { b = bins - 1; }
            o[b] += 1;
        }
        return o;
    }
    // the least squares line y = a + b x: [a, b]; [0, 0] when the lengths differ, there are fewer than 2 points, or x has no spread
    static double[] fit_line(double[] xs, double[] ys) {
        double[] o = arr(2);
        double a = 0.0;
        double b = 0.0;
        if xs.len == ys.len && xs.len >= 2 {
            double vx = Stats::variance(xs);
            if vx > 0.0 {
                b = Stats::covariance(xs, ys) / vx;
                a = Stats::mean(ys) - b * Stats::mean(xs);
            }
        }
        o.push(a);
        o.push(b);
        return o;
    }
}

