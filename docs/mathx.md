# `<mathx>` — whole-number theory, counting and special functions that Math does not have

Version 0.1.0 · source: [`libs/mathx.j`](../libs/mathx.j) · license MPL-2.0

## Install and use

```
jex install mathx        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove mathx         # take it away
```

In your program:

```
#import <mathx>
```

Build: `jexcmp program.jex -o program`

## What it is

What `Math` of the standard library lacks: gcd and lcm, primes (an exact Miller-Rabin test), modular powers and inverses, factorial / comb / perm / fib, the error function, gamma, `log1p`, `expm1`, `asinh` and friends, and the normal distribution with its inverse. Checked against Python `math`, `pow` and `statistics.NormalDist`.

## The first minute

```
#import <mathx>
jout << Mathx::is_prime(1000000007) << " " << Mathx::comb(52, 5) << " " << Mathx::erf(0.5) << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `gcd` `lcm` `isqrt` | whole numbers |
| `is_prime` `next_prime` `prime_factors` | primes |
| `mod_pow(b, e, m)` `mod_inv(a, m)` `mul_mod` | modular maths, m up to 2^62 |
| `factorial` `comb` `perm` `fib` | -1 when the answer does not fit in 63 bits |
| `floor_div` `floor_mod` | rounding down |
| `erf` `erfc` `gamma` `lgamma` `log1p` `expm1` `asinh` `acosh` `atanh` `sinc` `fract` `copysign` | decimals |
| `normal_pdf` `normal_cdf` `normal_quantile` `sigmoid` | the bell curve |

## Mistakes that people make

* A whole-number answer of -1 means "does not fit or a bad argument": `lcm` and `comb` can overflow.
* `gamma` is nan at 0 and at negative whole numbers; `normal_quantile` is nan for p outside 0 .. 1.
* Decimals agree with Python to about 12 digits, not to the last bit.
* `mod_pow` wants m of 1 to 2^62.

## Memory

None kept (`prime_factors` gives a new list: free it).

## Cost

`is_prime` costs 12 modular powers; `prime_factors` is trial division up to the square root (fast up to about 10^12).

## See also

`<stats>`, `<bigint>`, `<complex>`, `<rng>`, the std `Math`.

## About (the header of the library)

```
mathx 0.1.0 -- the maths that Math does not have: whole-number theory (gcd, primes, modular powers), counting (factorial, comb), special functions (erf, gamma), the normal distribution.   #import <mathx>   (license: MPL-2.0)
  using Mathx;   // the short form: then write the calls without Mathx::   (the full form Mathx::name(...) always works)
  Mathx::gcd(12, 18)   Mathx::lcm(4, 6)   Mathx::isqrt(99)   Mathx::is_prime(1000000007)   Mathx::next_prime(100)   Mathx::mod_pow(2, 100, 1000000007)   Mathx::mod_inv(3, 11)
  Mathx::factorial(20)   Mathx::comb(52, 5)   Mathx::perm(10, 3)   Mathx::fib(90)          // whole numbers; -1 when the answer does not fit in 63 bits (factorial over 20, fib over 92 ...)
  Mathx::erf(x)  erfc(x)  gamma(x)  lgamma(x)  log1p(x)  expm1(x)  asinh(x)  acosh(x)  atanh(x)  copysign(x, y)  fract(x)  sinc(x)       // the same as the functions of C and Python
  Mathx::normal_pdf(x, mean, sd)  normal_cdf(x, mean, sd)  normal_quantile(p, mean, sd)  sigmoid(x)            // the bell curve, its running total and its inverse
The whole-number functions are exact (primes by the Miller-Rabin test with the 12 bases that settle every number below 2^64 in the range of i64; powers and products mod m do not overflow, m up to 2^62). The decimals agree
with Python's math module to about 12 digits. A mistake of the caller gives -1 for a whole number or nan for a decimal (gamma of 0 or of a negative whole number is nan; the root of a negative number is nan).
```

## Example

File `examples/mathx.jex`; build and run it:

```
jexcmp examples/mathx.jex -o mathx && ./mathx
```

```jex
// whole-number theory, counting, and special functions that Math does not have
#import <stdlib>
#import <mathx>

fnv main() {
    jout << "gcd(12, 18) = " << Mathx::gcd(12, 18) << ", lcm(4, 6) = " << Mathx::lcm(4, 6) << "\n";
    jout << "1000000007 is prime: " << Mathx::is_prime(1000000007) << ", next prime after 100: " << Mathx::next_prime(100) << "\n";
    jout << "2^100 mod 1000000007 = " << Mathx::mod_pow(2, 100, 1000000007) << "\n";
    jout << "52 choose 5 = " << Mathx::comb(52, 5) << ", 20! = " << Mathx::factorial(20) << ", 21! = " << Mathx::factorial(21) << " (-1: too big)\n";
    jout << "erf(0.5) = " << Mathx::erf(0.5) << ", gamma(5.5) = " << Mathx::gamma(5.5) << "\n";
    jout << "the 97.5% point of the bell curve: " << Mathx::normal_quantile(0.975, 0.0, 1.0) << "\n";
}
```

Output:

```
gcd(12, 18) = 6, lcm(4, 6) = 12
1000000007 is prime: true, next prime after 100: 101
2^100 mod 1000000007 = 976371285
52 choose 5 = 2598960, 20! = 2432902008176640000, 21! = -1 (-1: too big)
erf(0.5) = 0.520500, gamma(5.5) = 52.342778
the 97.5% point of the bell curve: 1.959964
```
