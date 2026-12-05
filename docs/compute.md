# `<compute>` — GPU compute that is compiled once and run many times on numbers that stay on the chip

Version 0.1.3 · source: [`libs/compute.j`](../libs/compute.j) · license MPL-2.0

## Install and use

```
jex install compute opengl3        # fetch it (once)
jex list                     # every library; a * marks the ones installed
jex remove compute         # take it away
```

In your program:

```
#import <opengl3>
#import <compute>
```

Build: `jexcmp program.jex -o program`

It uses: [`<opengl3>`](opengl3.md) (installed with the same command above).

## About (the header of the library)

```
compute 0.1.3 -- GPU compute that is compiled once and run many times on numbers that stay on the chip.   #import <opengl3> <compute>   (needs jexcmp -dyn; license: MPL-2.0)
Gl gl = Gl::open(64, 64, 3, 1);
Kernel k = Kernel::make(gl, glsl_source);           // "#version 310 es ... layout(std430, binding = 0) buffer A { float a[]; };  layout(std430, binding = 1) buffer B { float b[]; };"
if !k.ok { jout << k.error << "\n"; return; }
GpuBuffer a = GpuBuffer::make(gl, 0, data);         // binding 0; `data` is a Floats; it is sent once
k.run(gx, gy, gz);                                  // one run = gx * gy * gz groups of the size written in the shader (local_size_x ...); many runs without copying
Floats out = a.read();                              // the numbers come back only when you ask
a.write(more);                                      // send new numbers (same size) when the program changes them
A buffer keeps its number (binding) for the shader; use the bindings 0, 1, 2 ... for several buffers. Compile errors: k.error holds the log of the driver.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `GpuBuffer`

| field | type | what it is |
|---|---|---|
| `gl` | `Gl` |  |
| `id` | `i64` |  |
| `binding` | `i64` |  |
| `n` | `i64` | numbers (4 bytes each) |

| call | gives | what it does |
|---|---|---|
| `GpuBuffer::make(Gl gl, i64 binding, Floats data)` | `GpuBuffer` |  |
| `x.write(Floats data)` | `void` | new numbers of the same count |
| `x.read()` | `Floats` |  |

### struct `Kernel`

| field | type | what it is |
|---|---|---|
| `gl` | `Gl` |  |
| `prog` | `i64` |  |
| `ok` | `bool` |  |
| `error` | `String` |  |

| call | gives | what it does |
|---|---|---|
| `Kernel::make(Gl gl, String src)` | `Kernel` |  |
| `x.run(i64 gx, i64 gy, i64 gz)` | `void` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
