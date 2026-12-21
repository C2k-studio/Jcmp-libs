# `<noise>` — smooth random values for worlds, clouds, water and wobble (value noise; the same seed gives the same world on every phone)

Version 0.1.1 · source: [`libs/noise.j`](../libs/noise.j) · license MPL-2.0

## Install and use

```
jex install noise        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove noise         # take it away
```

In your program:

```
#import <noise>
```

Build: `jexcmp program.jex -o program`

## Guide

**Smooth random values**

```
Noise n = Noise::make(42);
double h = n.at(x * 0.1, y * 0.1);        // 0 .. 1; the same seed gives the same world on every phone
double f = n.fbm(x * 0.05, y * 0.05, 4);  // 4 layers: hills with small bumps
```
For land height, clouds, water and wobble. Test: `t682_noise_glob`.

## About (the header of the library)

```
noise 0.1.1 -- smooth random values for worlds, clouds, water and wobble (value noise; the same seed gives the same world on every phone).   #import <noise>   (license: MPL-2.0)
using Noise;   // the short form: then write the calls without Noise::   (the full form Noise::name(...) always works)
Noise n = Noise::make(42);
double h = n.at(x * 0.1, y * 0.1);           // 0 .. 1; a bigger step between points = a rougher land
double f = n.fbm(x * 0.05, y * 0.05, 4);     // 4 layers added (each finer and weaker): hills with small bumps, 0 .. 1
double w = n.at1(t);                          // a line (time): 0 .. 1, smooth
```

## Example

File `examples/noise.jex`; build and run it:

```
jexcmp examples/noise.jex -o noise && ./noise
```

```jex
// smooth random values: hills for a map, the same on every phone for the same seed
#import <stdlib>
#import <noise>

fnv main() {
    Noise n = Noise::make(42);
    String shade = " .:-=+*#%@";
    for y in 0..8 {
        for x in 0..40 {
            double h = n.fbm((double)x * 0.1, (double)y * 0.2, 3);
            int k = (int)(h * 10.0);
            if k > 9 { k = 9; }
            if k < 0 { k = 0; }
            jout << shade[k];
        }
        jout << "\n";
    }
}
```

What it prints:

```
 .:-==++****++++++++*++=====+***+**####%
:::--==+++++++***++++++====++****######%
-----==+++==++**+++==----==+*######%####
++===========++++==------==+*#%%###%###*
*++++++===========---=====+*#%%%##%%##**
**++======-==+=====---===+*##%%%#####*++
***+==========++==------=+*#########***+
**++===+++++++====------=++*************
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Noise`

| field | type | what it is |
|---|---|---|
| `seed` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `Noise::make(i64 seed)` | `Noise` | noise with a seed |
| `x.lattice(i64 x, i64 y)` | `double` | the random value at a whole point (used inside) |
| `Noise::fade(double t)` | `double` | the smooth step between points (used inside) |
| `x.at(double x, double y)` | `double` | a smooth value 0 .. 1 at a point of the plane |
| `x.at1(double t)` | `double` | the same along one line |
| `x.fbm(double x, double y, i64 layers)` | `double` | several layers added: hills with small bumps |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
