# `<xtorchgpu>` — the matrix product of <xtorch> on the GPU (a compute shader, tiles of 16 x 16)

Version 0.1.0 · source: [`libs/xtorchgpu.j`](../libs/xtorchgpu.j) · license MPL-2.0

## Install and use

```
jex install xtorchgpu xtorch opengl3 compute        # fetch it (once)
jex list                                      # every library; a * marks the ones installed
jex remove xtorchgpu         # take it away
```

In your program:

```
#import <xtorch>
#import <opengl3>
#import <compute>
#import <xtorchgpu>
```

Build: `jexcmp program.jex -o program`

It uses: [`<xtorch>`](xtorch.md), [`<opengl3>`](opengl3.md), [`<compute>`](compute.md) (installed with the same command above).

## Guide

The matrix product of `<xtorch>` on the GPU. `#import <xtorchgpu>`.

| call | gives | what it does |
|---|---|---|
| `XtorchGpu::enable(min_work)` | `bool` | from now on `Tensor32.matmul` sends a product with `m * k * n >= min_work` to the GPU; false when there is no GPU |
| `XtorchGpu::disable()` | `void` | back to the CPU |

`Graph.matmul`, `Linear` and `Gpt` all call `Tensor32.matmul`, so one `enable` is enough.

```
#import <xtorch>
#import <xtorchgpu>
int main() {
    XtorchGpu::enable(16000000);          // from 256 x 256 x 256 up
    // ... train as before ...
    return 0;
}
```

Measured on a Kirin 990 (square tables): 128: CPU 1.0 ms, GPU 0.6-1.2 ms; 256: 5.5 / 3.6 ms; 512: 37 / 15 ms. The small models of `Gpt` (d 64) stay on the CPU with this limit. The numbers are float32 on both sides; the last digits of a sum may differ. The shader works on any shape (tiles of 16 x 16, edges padded with zeros). A buffer is sent for each product; keeping the weights on the chip is the next step.

## About (the header of the library)

```
xtorchgpu 0.1.0 -- the matrix product of <xtorch> on the GPU (a compute shader, tiles of 16 x 16).   #import <xtorchgpu>
XtorchGpu::enable(16000000);  // from now on Tensor32.matmul (and so Graph.matmul, Linear, Gpt) uses the GPU for products with m * k * n >= 16000000
XtorchGpu::disable();         // back to the CPU
The limit is in multiply-adds (m * k * n). On a Kirin 990 the GPU wins from about 256 x 256 x 256 (16.7 million; 1.5 times faster, 2.4 times at 512);
below that sending the numbers costs more than the product. If there is no GPU (or no GL), enable returns false
and the CPU is used as before. The numbers are float32 on both sides; the last digits of a sum may differ from the CPU.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `XtorchGpu`

| call | gives | what it does |
|---|---|---|
| `XtorchGpu::enable(i64 min_work)` | `bool` |  |
| `XtorchGpu::disable()` | `void` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `ng_matmul(float^ a, float^ b, float^ c, i64 m, i64 k, i64 n)` | `i64` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/J2k-studio/Jexcmp)
