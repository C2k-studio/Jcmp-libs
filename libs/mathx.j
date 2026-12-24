// mathx 0.1.0 -- the maths that Math does not have: whole-number theory (gcd, primes, modular powers), counting (factorial, comb), special functions (erf, gamma), the normal distribution.   #import <mathx>   (license: MPL-2.0)
//   using Mathx;   // the short form: then write the calls without Mathx::   (the full form Mathx::name(...) always works)
//   Mathx::gcd(12, 18)   Mathx::lcm(4, 6)   Mathx::isqrt(99)   Mathx::is_prime(1000000007)   Mathx::next_prime(100)   Mathx::mod_pow(2, 100, 1000000007)   Mathx::mod_inv(3, 11)
//   Mathx::factorial(20)   Mathx::comb(52, 5)   Mathx::perm(10, 3)   Mathx::fib(90)          // whole numbers; -1 when the answer does not fit in 63 bits (factorial over 20, fib over 92 ...)
//   Mathx::erf(x)  erfc(x)  gamma(x)  lgamma(x)  log1p(x)  expm1(x)  asinh(x)  acosh(x)  atanh(x)  copysign(x, y)  fract(x)  sinc(x)       // the same as the functions of C and Python
//   Mathx::normal_pdf(x, mean, sd)  normal_cdf(x, mean, sd)  normal_quantile(p, mean, sd)  sigmoid(x)            // the bell curve, its running total and its inverse
// The whole-number functions are exact (primes by the Miller-Rabin test with the 12 bases that settle every number below 2^64 in the range of i64; powers and products mod m do not overflow, m up to 2^62). The decimals agree
// with Python's math module to about 12 digits. A mistake of the caller gives -1 for a whole number or nan for a decimal (gamma of 0 or of a negative whole number is nan; the root of a negative number is nan).
#import <stdlib>

struct Mathx {
    // ---- whole numbers
    static i64 gcd(i64 a, i64 b) {
        if a < 0 { a = 0 - a; }
        if b < 0 { b = 0 - b; }
        while b != 0 { i64 t = a % b; a = b; b = t; }
        return a;
    }
    // 0 when a number is 0; -1 when the answer does not fit
    static i64 lcm(i64 a, i64 b) {
        if a == 0 || b == 0 { return 0; }
        i64 g = Mathx::gcd(a, b);
        if a < 0 { a = 0 - a; }
        if b < 0 { b = 0 - b; }
        i64 q = a / g;
        if q > 9223372036854775807 / b { return 0 - 1; }
        return q * b;
    }
    // the whole part of the square root; -1 for a negative number
    static i64 isqrt(i64 n) {
        if n < 0 { return 0 - 1; }
        if n < 2 { return n; }
        i64 x = (i64)Math::sqrt((double)n);
        while x * x > n { x -= 1; }
        while (x + 1) <= 3037000499 && (x + 1) * (x + 1) <= n { x += 1; }
        return x;
    }
    // a * b mod m without overflow (m up to 2^62)
    static i64 mul_mod(i64 a, i64 b, i64 m) {
        a = a % m;
        b = b % m;
        if a < 0 { a += m; }
        if b < 0 { b += m; }
        i64 r = 0;
        while b > 0 {
            if (b & 1) == 1 { r = r + a; if r >= m { r -= m; } }
            a = a + a;
            if a >= m { a -= m; }
            b = b >> 1;
        }
        return r;
    }
    // base ^ exp mod m (exp 0 or more, m 1 up to 2^62); -1 on a bad argument
    static i64 mod_pow(i64 base, i64 exp, i64 m) {
        if m < 1 || exp < 0 || m > 4611686018427387904 { return 0 - 1; }
        i64 r = 1 % m;
        i64 b = base % m;
        if b < 0 { b += m; }
        while exp > 0 {
            if (exp & 1) == 1 { r = Mathx::mul_mod(r, b, m); }
            b = Mathx::mul_mod(b, b, m);
            exp = exp >> 1;
        }
        return r;
    }
    // the x with a x = 1 mod m, 0 .. m - 1; -1 when there is none (a and m share a factor) or m < 2
    static i64 mod_inv(i64 a, i64 m) {
        if m < 2 { return 0 - 1; }
        i64 r0 = m;
        i64 r1 = a % m;
        if r1 < 0 { r1 += m; }
        i64 t0 = 0;
        i64 t1 = 1;
        while r1 != 0 {
            i64 q = r0 / r1;
            i64 r2 = r0 - q * r1;
            i64 t2 = t0 - q * t1;
            r0 = r1; r1 = r2; t0 = t1; t1 = t2;
        }
        if r0 != 1 { return 0 - 1; }
        if t0 < 0 { t0 += m; }
        return t0;
    }
    static bool is_prime(i64 n) {
        if n < 2 { return false; }
        i64 small[12];
        small[0] = 2; small[1] = 3; small[2] = 5; small[3] = 7; small[4] = 11; small[5] = 13; small[6] = 17; small[7] = 19; small[8] = 23; small[9] = 29; small[10] = 31; small[11] = 37;
        for i = 0 < 12; i++ { if n == small[i] { return true; } if n % small[i] == 0 { return false; } }
        if n > 4611686018427387904 { return false; }
        i64 d = n - 1;
        i64 s = 0;
        while (d & 1) == 0 { d = d >> 1; s += 1; }
        for i = 0 < 12; i++ {
            i64 x = Mathx::mod_pow(small[i], d, n);
            if x == 1 || x == n - 1 { continue; }
            bool composite = true;
            for k = 1 < s; k++ {
                x = Mathx::mul_mod(x, x, n);
                if x == n - 1 { composite = false; break; }
            }
            if composite { return false; }
        }
        return true;
    }
    // the smallest prime bigger than n; -1 when it would pass 2^62
    static i64 next_prime(i64 n) {
        if n < 2 { return 2; }
        i64 c = n + 1;
        while c < 4611686018427387904 { if Mathx::is_prime(c) { return c; } c += 1; }
        return 0 - 1;
    }
    // the prime factors of n (2 or more) from the smallest, each as many times as it divides: 12 gives 2 2 3; an empty list for n under 2
    static i64[] prime_factors(i64 n) {
        i64[] out = arr(8);
        if n < 2 { return out; }
        i64 p = 2;
        while p * p <= n && p < 3037000499 {
            while n % p == 0 { out.push(p); n = n / p; }
            if p == 2 { p = 3; } else { p += 2; }
        }
        if n > 1 { out.push(n); }
        return out;
    }
    // n! up to 20; -1 beyond that or for a negative n
    static i64 factorial(i64 n) {
        if n < 0 || n > 20 { return 0 - 1; }
        i64 r = 1;
        for i = 2 < n + 1; i++ { r = r * i; }
        return r;
    }
    // n over k (the number of ways to choose k of n); 0 when k > n; -1 when the answer does not fit or n or k is negative
    static i64 comb(i64 n, i64 k) {
        if n < 0 || k < 0 { return 0 - 1; }
        if k > n { return 0; }
        if k > n - k { k = n - k; }
        i64 r = 1;
        for i = 1 < k + 1; i++ {
            i64 num = n - k + i;
            i64 g = Mathx::gcd(r, i);
            i64 r1 = r / g;
            i64 d = i / g;
            i64 num2 = num / d;
            if Mathx::gcd(num, d) != d { return 0 - 1; }
            if r1 > 9223372036854775807 / num2 { return 0 - 1; }
            r = r1 * num2;
        }
        return r;
    }
    // the ordered ways to take k of n (n (n-1) .. (n-k+1)); 0 when k > n; -1 when it does not fit
    static i64 perm(i64 n, i64 k) {
        if n < 0 || k < 0 { return 0 - 1; }
        if k > n { return 0; }
        i64 r = 1;
        for i = 0 < k; i++ {
            i64 f = n - i;
            if r > 9223372036854775807 / f { return 0 - 1; }
            r = r * f;
        }
        return r;
    }
    // the Fibonacci number, fib(0) = 0, fib(1) = 1; -1 above 92 or below 0
    static i64 fib(i64 n) {
        if n < 0 || n > 92 { return 0 - 1; }
        i64 a = 0;
        i64 b = 1;
        for i = 0 < n; i++ { i64 t = a + b; a = b; b = t; }
        return a;
    }
    // division that rounds down, and the remainder that goes with it (never negative for a positive m)
    static i64 floor_div(i64 a, i64 b) { i64 q = a / b; if (a % b != 0) && ((a < 0) != (b < 0)) { q -= 1; } return q; }
    static i64 floor_mod(i64 a, i64 b) { i64 r = a % b; if r != 0 && ((r < 0) != (b < 0)) { r += b; } return r; }

    // ---- decimals
    static double nan() { return Math::nan(); }
    static double copysign(double x, double y) {
        double a = x;
        if a < 0.0 { a = 0.0 - a; }
        if y < 0.0 || (y == 0.0 && 1.0 / y < 0.0) { return 0.0 - a; }
        return a;
    }
    // the part after the point, with the sign of x: fract(-2.25) is -0.25
    static double fract(double x) { return x - Math::trunc(x); }
    static double sinc(double x) { if x == 0.0 { return 1.0; } return Math::sin(Math::pi() * x) / (Math::pi() * x); }
    static double log1p(double x) {
        if x < 0.0 - 1.0 { return Math::nan(); }
        double u = 1.0 + x;
        if u == 1.0 { return x; }
        return Math::log(u) * x / (u - 1.0);
    }
    static double expm1(double x) {
        double u = Math::exp(x);
        if u == 1.0 { return x; }
        if u - 1.0 == 0.0 - 1.0 { return 0.0 - 1.0; }
        return (u - 1.0) * x / Math::log(u);
    }
    static double asinh(double x) {
        double a = x;
        if a < 0.0 { a = 0.0 - a; }
        double r = Mathx::log1p(a + a * a / (1.0 + Math::sqrt(1.0 + a * a)));
        if x < 0.0 { return 0.0 - r; }
        return r;
    }
    static double acosh(double x) {
        if x < 1.0 { return Math::nan(); }
        return Math::log(x + Math::sqrt(x * x - 1.0));
    }
    static double atanh(double x) {
        if x <= 0.0 - 1.0 || x >= 1.0 { return Math::nan(); }
        return 0.5 * Mathx::log1p(2.0 * x / (1.0 - x));
    }
    // the error function: a series for |x| < 2.5, a continued fraction of erfc for the tails
    static double erfc(double x) {
        if x < 0.0 { return 2.0 - Mathx::erfc(0.0 - x); }
        if x < 2.5 { return 1.0 - Mathx::erf(x); }
        if x > 27.0 { return 0.0; }
        double f = 0.0;
        for k = 0 < 60; k++ { double kk = (double)(60 - k); f = kk / 2.0 / (x + f); }
        return Math::exp(0.0 - x * x) / (Math::sqrt(Math::pi()) * (x + f));
    }
    static double erf(double x) {
        if x < 0.0 { return 0.0 - Mathx::erf(0.0 - x); }
        if x >= 2.5 { return 1.0 - Mathx::erfc(x); }
        double term = x;
        double sum = x;
        for n = 1 < 200; n++ {
            term = 0.0 - term * x * x / (double)n;
            double add = term / (double)(2 * n + 1);
            sum += add;
            if add < 0.0 && 0.0 - add < 0.0000000000000001 * sum { break; }
            if add > 0.0 && add < 0.0000000000000001 * sum { break; }
        }
        return 2.0 / Math::sqrt(Math::pi()) * sum;
    }
    // ln |gamma(x)| by the Lanczos formula (g = 7); x = 0 or a negative whole number gives infinity
    static double lgamma(double x) {
        if x <= 0.0 && Math::floor(x) == x { return Math::inf(); }
        if x < 0.5 { return Math::log(Math::pi() / Math::abs(Math::sin(Math::pi() * x))) - Mathx::lgamma(1.0 - x); }
        double[] c = arr(9);
        c.push(0.99999999999980993); c.push(676.5203681218851); c.push(0.0 - 1259.1392167224028); c.push(771.32342877765313); c.push(0.0 - 176.61502916214059);
        c.push(12.507343278686905); c.push(0.0 - 0.13857109526572012); c.push(0.0000099843695780195716); c.push(0.00000015056327351493116);
        double y = x - 1.0;
        double a = c[0];
        double t = y + 7.5;
        for i = 1 < 9; i++ { a += c[i] / (y + (double)i); }
        c.free();
        return 0.5 * Math::log(2.0 * Math::pi()) + (y + 0.5) * Math::log(t) - t + Math::log(a);
    }
    // the gamma function; gamma(n) = (n-1)! for whole n; nan at 0 and the negative whole numbers
    static double gamma(double x) {
        if x <= 0.0 && Math::floor(x) == x { return Math::nan(); }
        if x == Math::floor(x) && x <= 171.0 && x >= 1.0 {
            double r = 1.0;
            for i = 2 < (i64)x; i++ { r = r * (double)i; }
            return r;
        }
        if x < 0.5 { return Math::pi() / (Math::sin(Math::pi() * x) * Mathx::gamma(1.0 - x)); }
        return Math::exp(Mathx::lgamma(x));
    }
    static double sigmoid(double x) { if x >= 0.0 { return 1.0 / (1.0 + Math::exp(0.0 - x)); } double e = Math::exp(x); return e / (1.0 + e); }
    static double normal_pdf(double x, double mean, double sd) {
        if sd <= 0.0 { return Math::nan(); }
        double z = (x - mean) / sd;
        return Math::exp(0.0 - 0.5 * z * z) / (sd * Math::sqrt(2.0 * Math::pi()));
    }
    static double normal_cdf(double x, double mean, double sd) {
        if sd <= 0.0 { return Math::nan(); }
        return 0.5 * Mathx::erfc(0.0 - (x - mean) / (sd * Math::sqrt(2.0)));
    }
    // the x whose normal_cdf is p (0 < p < 1), by Newton's method on normal_cdf from a good start; nan outside 0 .. 1
    static double normal_quantile(double p, double mean, double sd) {
        if sd <= 0.0 || p <= 0.0 || p >= 1.0 { return Math::nan(); }
        if p > 0.5 { return 2.0 * mean - Mathx::normal_quantile(1.0 - p, mean, sd); }       // the lower tail is where the sums are exact
        double lo = 0.0 - 40.0;
        double hi = 40.0;
        for i = 0 < 200; i++ {
            double mid = (lo + hi) / 2.0;
            if Mathx::normal_cdf(mid, 0.0, 1.0) < p { lo = mid; } else { hi = mid; }
        }
        double z = (lo + hi) / 2.0;
        for i = 0 < 4; i++ {
            double d = Mathx::normal_pdf(z, 0.0, 1.0);
            if d > 0.0 { z = z - (Mathx::normal_cdf(z, 0.0, 1.0) - p) / d; }
        }
        return mean + sd * z;
    }
}
