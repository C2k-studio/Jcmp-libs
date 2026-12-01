# `<complex>` — complex numbers

Version 0.9.187 · source: [`libs/complex.j`](../libs/complex.j) · license MPL-2.0

## Install and use

```
jex install complex        # fetch it (once)
jex list             # every library; a * marks the ones installed
jex remove complex         # take it away
```

In your program:

```
#import <complex>
```

Build: `jexcmp program.jex -o program`

A number `re + im i` with the operators `+ - * /` and `abs`.

## About (the header of the library)

```
cplx: a complex number re + im i. #import <math>   using math::complex;
cplx a = cplx::make(1.0, 2.0);   cplx b = a * a + cplx::make(0.0, 1.0);   double r = b.abs();
```

## Example

File `examples/complex.jex`; build and run it:

```
jexcmp examples/complex.jex -o complex && ./complex
```

```jex
#import <stdlib>
#import <math>
using math::complex;
void main() {
    cplx a = cplx::make(1.0, 2.0);
    cplx b = a * a + cplx::make(0.0, 1.0);     // (1 + 2i)^2 + i = -3 + 5i
    cout << b.re << " " << b.im << "\n";
}
```

What it prints:

```
-3.000000 5.000000
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `cplx`

cplx: a complex number re + im i. #import <math>   using math::complex; cplx a = cplx::make(1.0, 2.0);   cplx b = a * a + cplx::make(0.0, 1.0);   double r = b.abs();

| field | type | what it is |
|---|---|---|
| `re` | `double` |  |
| `im` | `double` |  |

| call | gives | what it does |
|---|---|---|
| `cplx::make(double re, double im)` | `cplx` | the number re + im i |
| `cplx::from_polar(double r, double theta)` | `cplx` | a number from its length r and its angle theta |
| `x.conj()` | `cplx` | the conjugate: re - im i |
| `x.abs()` | `double` | the length |
| `x.arg()` | `double` | the angle |
| `x.exp()` | `cplx` | e to the power of the number |
| `x.powi(i64 n)` | `cplx` | the number to the power of a whole number n |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/J2k-studio/Jexcmp)
