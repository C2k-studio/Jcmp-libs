# `<npu>` — the NPU of the phone through NNAPI: layers with FIXED weights: NpuLinear, NpuConv2d, and a whole network as one model (NpuNet)

Version 0.3.1 · source: [`libs/npu.j`](../libs/npu.j) · license MPL-2.0

## Install and use

```
jex install npu native        # fetch it (once)
jex list                # every library; a * marks the ones installed
jex remove npu         # take it away
```

In your program:

```
#import <native>
#import <npu>
```

Build: `jexcmp program.jex -o program`

It uses: [`<native>`](native.md) (installed with the same command above).

## Guide

Layers with **fixed weights** on the NPU of the phone, through NNAPI. `#import <npu>`.

| call | gives | what it does |
|---|---|---|
| `Npu::available()` | `bool` | NNAPI is there and has a device that is not the reference CPU |
| `NpuLinear::make(w, bias, m, k, n)` | `NpuLinear` | makes and compiles the model for `y = x * W^T + bias`: `w` is `n x k` numbers (row `i` = the weights of output `i`), `bias` is `n` numbers or `null`, `x` has `m` rows. About 70 ms |
| `l.ok`, `l.code` | | false and the NNAPI error (or -1: no NPU) when it did not work |
| `l.run(x, y)` | `bool` | `x`: `m x k` floats, `y`: `m x n` floats |
| `l.destroy()` | | free the model |

```
#import <npu>
int main() {
    if !Npu::available() { jout << "no NPU\n"; return 0; }
    // w: 256 x 256 floats, x: 64 x 256, y: 64 x 256 (filled by you)
    NpuLinear l = NpuLinear::make(w, null, 64, 256, 256);
    l.run(x, y);
    l.destroy();
    return 0;
}
```
Measured on a Kirin 990: 512 x 512 x 512 in 8.5 ms (the NEON CPU 37 ms, the GPU 15 ms); 256 in 4.6 ms; a call costs about 3 ms, so the NPU pays from about 8 rows and not for one row at a time. **Inference only**: the weights must be constants of the model (NNAPI refuses weights that are an input, error 4), so a model whose weights change at every step (training) cannot use it. The numbers are computed in half precision: values above 65504 overflow and about 3 decimal digits are good. Bigger than 512 was not tried. Without an NPU the program goes on with the CPU: `available()` is false.

### A convolution: `NpuConv2d` (0.2.0)

| call | gives | what it does |
|---|---|---|
| `NpuConv2d::make(filters, bias, shape)` | `NpuConv2d` | `filters`: `out_ch x kernel x kernel x in_ch` floats (the last runs fastest); `bias`: `out_ch` floats or `null`; `shape`: an `NpuShape` |
| `c.ok`, `c.code` | | false and the NNAPI error (-1: no NPU, -2: a shape that cannot be) |
| `c.out_h`, `c.out_w`, `c.out_count` | | the size of the result |
| `c.run(x, y)` | `bool` | `x`: `h x w x in_ch` floats, `y`: `out_h x out_w x out_ch` floats |
| `c.destroy()` | | free the model |

`NpuShape` has `h`, `w`, `in_ch`, `out_ch`, `kernel`, `stride`, `same` (widen with zeros so that the result has `h / stride` rows, rounded up) and `relu`.

```
#import <npu>
int main() {
    NpuShape s;
    s.h = 128; s.w = 128; s.in_ch = 3; s.out_ch = 16; s.kernel = 3; s.stride = 1; s.same = true; s.relu = true;
    NpuConv2d c = NpuConv2d::make(filters, null, s);
    if c.ok { c.run(picture, result); c.destroy(); }
    return 0;
}
```
Measured on a Kirin 990 (3 x 3 filters, the plain CPU loop is not vectorised): 128 x 128, 3 -> 16 channels: NPU 7 ms, CPU 40 ms; 16 -> 32: NPU 11 ms, CPU 313 ms. At 32 x 32 both take about 1.4 ms.

### A whole network: `NpuNet` (0.3.0)

`NpuNet net = NpuNet::make(h, w, ch);` the picture that goes in is tensor 0. Each layer takes tensor numbers and gives the number of its result.
Layers: `conv(x, filters, bias, out_ch, k, step, pad)`, `depthwise(x, filters, bias, k, step, pad)`, `pool2(x)`, `upsample2(x)`, `add(a, b)`,
`relu(x)`, `sigmoid(x)`. Name the results with `output(t)`, build with `finish()`, run with `run(x, y)`: the results come one after another in `y`
(`out_total` numbers, result `k` starts at `out_at(k)`). When something fails, `code` is not 0. The weights are not copied: keep them until `destroy()`.

## About (the header of the library)

```
npu 0.3.1 -- the NPU of the phone through NNAPI: layers with FIXED weights: NpuLinear, NpuConv2d, and a whole network as one model (NpuNet).   #import <npu>   (a program that uses it is built like one that uses <native>)
using Npu;   // the short form: then write the calls without Npu::   (the full form Npu::name(...) always works)
if Npu::available() {
NpuLinear l = NpuLinear::make(w, bias, 64, 256, 256);   // w: 256 x 256 numbers (row i = the weights of output i), bias: 256 numbers or null; 64 rows of x at a time
l.run(x, y);                                            // x: 64 x 256, y: 64 x 256 (float32 in, float32 out)
l.destroy();
}
What was measured on a Kirin 990 (docs/design/26): one product of 512 x 512 x 512 in 8.8 ms (our NEON CPU 37 ms, the GPU 15 ms), 256 in 4.6 ms (CPU 5.5, GPU 3.6),
128 in 3.2 ms (CPU 1.0; a call costs about 3 ms, so for one row at a time (m = 1) the CPU wins; from 8 rows the NPU is level or faster). Making the model for a weight matrix takes about 70 ms (measured with 256 x 256 and 512 x 512), so use it for inference
(the weights stay) and not for training (the weights change at every step). The NPU computes in half precision: numbers above 65504 overflow and the digits are about 3.
The weights must be constants of the model: NNAPI on this phone refuses a model whose weights are an input (error 4). Biggest size tried: 512; 1024 was too slow.
Without NNAPI or without an NPU device `available()` is false and `make` gives a layer with ok = false: the program goes on with the CPU.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `NpuLinear`

| field | type | what it is |
|---|---|---|
| `ok` | `bool` |  |
| `code` | `i64` | 0 when it worked, else the NNAPI error of the step that failed (or -1: no NPU) |
| `model` | `i64` |  |
| `comp` | `i64` |  |
| `m` | `i64` |  |
| `k` | `i64` |  |
| `n` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `NpuLinear::make(float^ w, float^ bias, i64 m, i64 k, i64 n)` | `NpuLinear` | w: n x k numbers (row-major), bias: n numbers or null; x has m rows |
| `x.run(float^ x, float^ y)` | `bool` | y (m x n) = x (m x k) * W^T + bias; false when the NPU says no |
| `x.destroy()` | `void` |  |

### struct `NpuShape`

the shape of a convolution: one picture of h x w points with in_ch numbers each; out_ch filters of kernel x kernel; a step of stride points. same: the picture is widened with zeros so that the result has h / stride (rounded up) rows; else only the places where the filter fits. relu: numbers below zero become zero.

| field | type | what it is |
|---|---|---|
| `h` | `i64` |  |
| `w` | `i64` |  |
| `in_ch` | `i64` |  |
| `out_ch` | `i64` |  |
| `kernel` | `i64` |  |
| `stride` | `i64` |  |
| `same` | `bool` |  |
| `relu` | `bool` |  |

### struct `NpuConv2d`

| field | type | what it is |
|---|---|---|
| `ok` | `bool` |  |
| `code` | `i64` | 0 when it worked, else the NNAPI error (-1: no NPU, -2: a shape that cannot be) |
| `model` | `i64` |  |
| `comp` | `i64` |  |
| `in_count` | `i64` | numbers of the input: h * w * in_ch |
| `out_count` | `i64` | numbers of the output: out_h * out_w * out_ch |
| `out_h` | `i64` |  |
| `out_w` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `NpuConv2d::make(float^ f, float^ bias, NpuShape s)` | `NpuConv2d` | f: the filters, out_ch x kernel x kernel x in_ch numbers (the last runs fastest); bias: out_ch numbers or null |
| `x.run(float^ x, float^ y)` | `bool` | x: in_count numbers (row by row, point by point, channel by channel); y: out_count numbers in the same order; false when the NPU says no |
| `x.destroy()` | `void` |  |

### struct `NpuNet`

---------------------------------------------------------------- a whole network as one model on the NPU NpuNet net = NpuNet::make(h, w, ch);  the picture that goes in is tensor 0.  Each layer takes tensor numbers and gives the number of its result (-1: it could not be made; the net stays refused).  net.output(t) names a result; net.finish() builds it; net.run(x, y) gives the outputs one after another in y (net.out_total numbers; output k starts at net.out_at(k)).  Pictures are h x w x ch, the channel runs fastest.  The weights and biases are NOT copied: keep them until destroy().

| field | type | what it is |
|---|---|---|
| `ok` | `bool` | finished and compiled |
| `code` | `i64` | 0, or the NNAPI error of the step that failed (-1: no NPU, -2: a layer that cannot be) |
| `model` | `i64` |  |
| `comp` | `i64` |  |
| `operands` | `i64` | how many operands the model has |
| `in_total` | `i64` |  |
| `out_total` | `i64` |  |
| `t_op` | `i64[]` | of each tensor: its operand, and its size |
| `t_h` | `i64[]` |  |
| `t_w` | `i64[]` |  |
| `t_c` | `i64[]` |  |
| `outs` | `i64[]` | the tensors that are results |

| call | gives | what it does |
|---|---|---|
| `NpuNet::make(i64 h, i64 w, i64 ch)` | `NpuNet` |  |
| `x.tensor(i64 h, i64 w, i64 ch)` | `i64` | a new picture-sized operand; the tensor number |
| `x.number(i64 v)` | `i64` | a number of 32 bits, as an operand |
| `x.constant(float^ data, i64 d0, i64 d1, i64 d2, i64 d3)` | `i64` | filters (four sizes) or a bias (one size: d1 = d2 = d3 = 0) that stay |
| `x.operation(i64 kind, i64[] ins, i64 result)` | `void` | the operation kind with the operands ins and the one result operand |
| `x.good(i64 t)` | `bool` |  |
| `x.conv(i64 x, float^ filters, float^ bias, i64 out_ch, i64 k, i64 step, i64 pad)` | `i64` | out_ch filters of k x k over all channels (filters: out_ch x k x k x in_ch), a step, zeros of width pad around; bias: out_ch numbers |
| `x.depthwise(i64 x, float^ filters, float^ bias, i64 k, i64 step, i64 pad)` | `i64` | one filter of k x k for each channel (filters: 1 x k x k x ch) |
| `x.pool2(i64 x)` | `i64` | the largest of every 2 x 2 points: half as large |
| `x.copy(i64 x)` | `i64` | the same numbers as a new tensor (a joining of one): NNAPI on this phone refuses an operation that takes one tensor twice |
| `x.upsample2(i64 x)` | `i64` | twice as large, every point four times: four copies side by side in the channels, then the channels spread over 2 x 2 |
| `x.add(i64 a, i64 other)` | `i64` |  |
| `x.each(i64 x, i64 kind)` | `i64` | an operation of one tensor: 19 relu, 14 sigmoid |
| `x.relu(i64 x)` | `i64` |  |
| `x.sigmoid(i64 x)` | `i64` |  |
| `x.output(i64 x)` | `void` | name a result (a copy of it: a result that another layer reads too would be refused) |
| `x.out_at(i64 k)` | `i64` | where output k starts in the numbers that run gives |
| `x.finish()` | `bool` |  |
| `x.run(float^ x, float^ y)` | `bool` | x: in_total numbers; y: out_total numbers; false when the NPU says no |
| `x.destroy()` | `void` |  |

### struct `Npu`

| call | gives | what it does |
|---|---|---|
| `Npu::available()` | `bool` | true when NNAPI has a device that is not the reference CPU |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `npu_init()` | `void` | find NNAPI and the NPU device once |
| `npu_type(i64 type, i64 d0, i64 d1)` | `i64` | the type of an operand: type 3 is a tensor of float32, 1 a number of 32 bits (a scalar has no dimensions) |
| `npu_type4(i64 t, i64 d0, i64 d1, i64 d2, i64 d3)` | `void` | the type of a tensor of float32 with four dimensions, written into t (48 bytes of the caller) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
