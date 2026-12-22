# `<gguf>` — a reader of GGUF model files (the format of llama.cpp): metadata, the tokens, and the tensors as float32

Version 0.2.5 · source: [`libs/gguf.j`](../libs/gguf.j) · license MPL-2.0

## Install and use

```
jex install gguf xtorch simd        # fetch it (once)
jex list                      # every library; a * marks the ones installed
jex remove gguf         # take it away
```

In your program:

```
#import <xtorch>
#import <simd>
#import <gguf>
```

Build: `jexcmp program.jex -o program`

It uses: [`<xtorch>`](xtorch.md), [`<simd>`](simd.md) (installed with the same command above).

## Guide

A reader of GGUF model files (the format of llama.cpp and many model sites). `#import <gguf>` (needs `xtorch`, for `Tensor32`).

```jk
switch Gg::open("model.gguf") {
    Result::Ok(f): {
        cout << f.meta("general.architecture") << " " << f.meta_int("llama.block_count", 0) << "\n";
        for i in 0..f.tensor_count() { cout << f.name(i) << " dims " << f.shape_text(i) << " " << f.type_name(i) << "\n"; }
        bool ok = false;
        Tensor32 w = f.load("token_embd.weight", @ok);      // float32; shape [ne1, ne0] = rows x width; ok is false for a missing name or a type not read
        // f.tokens (the vocabulary), f.merges (BPE merges), f.meta_double(key, fallback)
    }
    Result::Err(e): { cout << e.message << "\n"; }
}
```
* Versions 2 and 3. Metadata of every kind is kept as text (`meta`, `meta_int`, `meta_double`); arrays are skipped except `tokenizer.ggml.tokens` and `tokenizer.ggml.merges`.
* Tensor types read: F32, F16, BF16, Q8_0, Q4_0 (`supported(i)` tells). The others (Q4_K, Q5, Q6 ...) are listed but not loaded yet.
* The header is read into memory (up to 64 MB); a tensor is read from the file only when `load` is called, so a big model costs memory only for the tensors you use.
* Tested on a small file with all four tensor types, a Thai name, arrays, and a file that is not GGUF.
* 0.2.0: `load_mat(i)` gives a `QMat` (int8 values and scales) for Q8_0 / Q4_0 tensors without making float32 first; `load` still gives float32.

## What it is

A reader of GGUF model files (the format of llama.cpp): the metadata, the vocabulary, and the tensors as float32. It reads F32, F16, BF16, Q8_0 and Q4_0; the quantised matrices can be kept as int8 with a scale for every 32 weights (`load_mat`).

## The first minute

```
#import <gguf>
switch Gguf::open("model.gguf") {
    Result::Ok(f): { jout << f.meta("general.architecture") << " " << f.tensor_count() << "\n"; }
    Result::Err(e): { jout << e.message << "\n"; }
}
```

## The calls you need

| call | what it gives |
|---|---|
| `Gguf::open(path)` | `Result<GgufFile, Error>` (the header, up to 64 MB) |
| `f.meta(key)` `f.meta_int` `f.meta_double` | metadata as text / numbers (an array shows as `[array of N]`) |
| `f.tokens` `f.merges` `f.scores` | the vocabulary |
| `f.name(i)` `f.shape_text(i)` `f.type_name(i)` `f.find(name)` | the tensors |
| `f.load(name, @ok)` | a `Tensor32` of floats |
| `f.load_mat(name, @ok)` | a `QMat` (int8 + scales, or floats) |

## Mistakes that people make

* The shape of a loaded tensor is `[ne_last .. ne1, ne0]`, the other way round from the file; a 4 dimension tensor of 1 x 2 x 2 x 2 has 4 rows.
* A type that is not read (Q4_1, Q5, K-quants) loads with `ok = false`: look at `f.supported(i)` first.
* A float64 metadata value is shown as `[double]` and skipped.
* The header of a file is read whole (up to 64 MB): a file with a huge vocabulary needs memory.

## Memory

The header is kept in memory as text; a tensor is read from the file when it is loaded (float32: 4 bytes a number, a Q8_0 matrix: about 1.1 bytes a weight with `load_mat`).

## Cost

`open` reads and parses the header once; `load` reads the bytes of one tensor and converts them (a half float is made by `pow`: slow for millions of numbers).

## About (the header of the library)

```
gguf 0.2.4 -- a reader of GGUF model files (the format of llama.cpp): metadata, the tokens, and the tensors as float32.   #import <gguf>   (needs <xtorch>, <simd>; license: MPL-2.0)
switch Gg::open("model.gguf") {
Result::Ok(f): {
jout << f.meta("general.architecture") << " " << f.meta_int("llama.block_count", 0) << "\n";
for i in 0..f.tensor_count() { jout << f.name(i) << " " << f.shape_text(i) << " type " << f.type_name(i) << "\n"; }
Tensor32 w = f.load("token_embd.weight");          // dequantised to float32; shape = [ne1, ne0] (rows, row width)
}
Result::Err(e): { jout << e.message << "\n"; }
}
Types read: F32, F16, Q8_0, Q4_0 (the ones small models use); other tensor types are listed but load() gives an Error text via ok=false.
f.tokens (the vocabulary), f.merges (BPE merges, if the file has them). The whole header is read into memory (up to 64 MB); a tensor is read from the file when it is loaded.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `GgReader`

| field | type | what it is |
|---|---|---|
| `b` | `String` |  |
| `p` | `i64` |  |
| `bad` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `x.u8()` | `i64` |  |
| `x.u32()` | `i64` |  |
| `x.u64()` | `i64` |  |
| `x.str()` | `String` |  |

### struct `QMat`

a matrix of a model: quantised tensors (Q8_0, Q4_0) are kept as bytes (int8, one byte per weight) with a scale for every 32 weights, so a product with them moves a quarter of the memory of float32 and can use the int8 dot product (i8x16.dot); other types are float32 in `f`

| field | type | what it is |
|---|---|---|
| `quant` | `i64` | 1: wq / ws hold the weights; 0: f holds them |
| `f` | `Tensor32` |  |
| `rows` | `i64` |  |
| `cols` | `i64` |  |
| `wq` | `i64` | the address of rows * cols int8 weights (row after row) |
| `ws` | `i64` | the address of rows * cols / 32 float scales |

### struct `GgufFile`

| field | type | what it is |
|---|---|---|
| `path` | `String` |  |
| `version` | `i64` |  |
| `align` | `i64` |  |
| `data_start` | `i64` |  |
| `keys` | `String[]` | the metadata: names ... |
| `vals` | `String[]` | ... and values as text (an array shows as "[array of N]") |
| `tokens` | `String[]` | tokenizer.ggml.tokens |
| `merges` | `String[]` | tokenizer.ggml.merges |
| `scores` | `double[]` | tokenizer.ggml.scores (the score of every token, for the SentencePiece merges) |
| `t_names` | `String[]` |  |
| `t_type` | `i64[]` |  |
| `t_off` | `i64[]` |  |
| `t_dims` | `i64[]` | 4 numbers per tensor (ne0 first; unused ones are 1) |
| `t_nd` | `i64[]` |  |

| call | gives | what it does |
|---|---|---|
| `x.meta(String key)` | `String` |  |
| `x.meta_int(String key, i64 fallback)` | `i64` |  |
| `x.meta_double(String key, double fallback)` | `double` |  |
| `x.tensor_count()` | `i64` |  |
| `x.name(i64 i)` | `String` |  |
| `x.find(String name)` | `i64` |  |
| `x.type_name(i64 i)` | `String` |  |
| `x.shape_text(i64 i)` | `String` | the dimensions as text, the widest-varying first as GGUF writes them: "4096 32000" |
| `x.elements(i64 i)` | `i64` |  |
| `x.supported(i64 i)` | `bool` |  |
| `x.load_at(i64 i, bool^ ok)` | `Tensor32` | the numbers of the tensor i as float32. The shape is [ne_last .. ne1, ne0] (one dimension: [1, ne0]); ok is false for a type that is not read |
| `x.load_mat(String name, bool^ ok)` | `QMat` | a weight matrix: Q8_0 and Q4_0 stay as int8 + scales (Q4_0 is widened to one byte per weight), the other types become float32 |
| `x.load(String name, bool^ ok)` | `Tensor32` | by name; a missing name or an unsupported type gives a 1 x 1 table with ok false |

### struct `Gg`

| call | gives | what it does |
|---|---|---|
| `Gg::bad(String why)` | `Result<GgufFile, Error>` |  |
| `Gg::open(String path)` | `Result<GgufFile, Error>` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `gg_half(i64 h)` | `double` | a half precision number (16 bits) as a double |
| `gg_f32(i64 bits)` | `float` | the four bytes of a float32 (as an int) as a float |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
