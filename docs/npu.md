# npu 0.3.0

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

## A convolution: `NpuConv2d` (0.2.0)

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

## A whole network: `NpuNet` (0.3.0)

`NpuNet net = NpuNet::make(h, w, ch);` the picture that goes in is tensor 0. Each layer takes tensor numbers and gives the number of its result.
Layers: `conv(x, filters, bias, out_ch, k, step, pad)`, `depthwise(x, filters, bias, k, step, pad)`, `pool2(x)`, `upsample2(x)`, `add(a, b)`,
`relu(x)`, `sigmoid(x)`. Name the results with `output(t)`, build with `finish()`, run with `run(x, y)`: the results come one after another in `y`
(`out_total` numbers, result `k` starts at `out_at(k)`). When something fails, `code` is not 0. The weights are not copied: keep them until `destroy()`.

