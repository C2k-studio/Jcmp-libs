# `<llama>` — runs Llama-style language models from GGUF files on the phone (CPU): the forward pass, a SentencePiece tokenizer, sampling

Version 0.2.4 · source: [`libs/llama.j`](../libs/llama.j) · license MPL-2.0

## Install and use

```
jex install llama gguf simd        # fetch it (once)
jex list                     # every library; a * marks the ones installed
jex remove llama         # take it away
```

In your program:

```
#import <gguf>
#import <simd>
#import <llama>
```

Build: `jexcmp program.jex -o program`

It uses: [`<gguf>`](gguf.md), [`<simd>`](simd.md) (installed with the same command above).

## Guide

Runs Llama-style language models from GGUF files on the CPU of the phone. `#import <llama>` (needs `gguf`, `xtorch`).

```jk
switch Lm::load("stories15M-q4_0.gguf") {
    Result::Ok(m): {
        int[] ids = m.encode("Once upon a time");                  // token numbers, the start token first
        String text = m.generate(ids, 60, 0.8, 40, 0.95, 1);       // 60 new tokens: temperature, top-k (0 = off), top-p (1.0 = off), seed
        cout << text << "\n";
    }
    Result::Err(e): { cout << e.message << "\n"; }
}
```
Lower level: `m.reset()`, `Tensor32 logits = m.step(token)` (one token; the cache remembers the earlier ones), `m.sample(logits, temp, top_k, top_p)`, `m.piece(token)` (its text), `m.encode(text)`.

* Architecture `llama`: RMS norm, RoPE, grouped-query attention, SwiGLU, a KV cache; the context is cut at 512 tokens. Tied embeddings are handled.
* Tensors of type F32, F16, BF16, Q8_0 and Q4_0 are read and **dequantised to float32 when loaded** (a 15M model takes about 60 MB; a 1B model would take 4 GB, so only small models fit until the Q4 products are done without dequantising).
* The tokenizer is SentencePiece as llama.cpp does it (the sign ▁ for a space, joins with the best score, byte tokens as a fallback). Models with a BPE tokenizer (Llama 3, Qwen) are not supported yet.
* Speed on a Kirin 990 (one core, NEON): the 260K model writes 60 tokens in about 0.1 s; `stories15M-q4_0` (15M parameters) about 82 tokens per second. The limit is memory bandwidth (float32 weights); keeping the weights quantised in memory is the next step.
* Models to try (small, free): `ggml-org/tiny-llamas` on Hugging Face (`stories260K.gguf`, `stories15M-q4_0.gguf`).
* 0.2.0: Q8_0 and Q4_0 weights stay quantised in memory (int8 plus one scale per block) and the products use `i8x16.dot`; the RoPE tables are made once per step. `stories15M-q4_0` runs at about 120 tokens per second in 55 MB (82 before, 60 MB of float32 before).

## About (the header of the library)

```
llama 0.2.3 -- runs Llama-style language models from GGUF files on the phone (CPU): the forward pass, a SentencePiece tokenizer, sampling.   #import <llama>   (needs <gguf>; license: MPL-2.0)
using Llama;   // the short form: then write the calls without Llama::   (the full form Llama::name(...) always works)
switch Lm::load("stories15M-q4_0.gguf") {
Result::Ok(m): {
int[] ids = m.encode("Once upon a time");              // token numbers (with the start token)
String text = m.generate(ids, 60, 0.8, 40, 0.95, 1);   // 60 new tokens; temperature, top-k (0 = off), top-p (1.0 = off), seed
jout << text << "\n";
}
Result::Err(e): { jout << e.message << "\n"; }
}
Lower level: m.reset(); Tensor32 logits = m.step(token) (one token, the cache remembers the earlier ones); m.piece(token) is its text.
Weights are read as float32 (F32, F16, Q8_0, Q4_0 files are dequantised when loaded: a 15M model takes about 60 MB). The architecture "llama" (RMS norm, RoPE,
grouped-query attention, SwiGLU) is supported; the context is cut at 512 tokens.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Llama`

| field | type | what it is |
|---|---|---|
| `embd` | `i64` |  |
| `layers` | `i64` |  |
| `heads` | `i64` |  |
| `kv_heads` | `i64` |  |
| `hd` | `i64` | the width of a head |
| `ffn` | `i64` |  |
| `vocab` | `i64` |  |
| `ctx` | `i64` |  |
| `eps` | `double` |  |
| `rope_base` | `double` |  |
| `rope_dims` | `i64` |  |
| `tok_emb` | `QMat` |  |
| `out_norm` | `Tensor32` |  |
| `output` | `QMat` |  |
| `wq` | `QMat[]` |  |
| `wk` | `QMat[]` |  |
| `wv` | `QMat[]` |  |
| `wo` | `QMat[]` |  |
| `anorm` | `Tensor32[]` |  |
| `gate` | `QMat[]` |  |
| `down` | `QMat[]` |  |
| `up` | `QMat[]` |  |
| `fnorm` | `Tensor32[]` |  |
| `kc` | `float[]` | the keys and values of the positions done: [layer][position][kv_heads * hd] |
| `vc` | `float[]` |  |
| `pos` | `i64` | the next position |
| `pieces` | `String[]` |  |
| `scores` | `double[]` |  |
| `ids` | `Map<String, i64>` |  |
| `bos` | `i64` |  |
| `eos` | `i64` |  |
| `rng` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `x.reset()` | `void` |  |
| `x.step(i64 token)` | `Tensor32` | one token at the position pos: the scores (logits) of the next token, one row; the position moves on |
| `x.id_of(String piece)` | `i64` | ---- the tokenizer (SentencePiece as llama.cpp does it: spaces become the sign ▁, the pairs with the best score are joined while they are in the vocabulary) |
| `x.encode(String text)` | `i64[]` |  |
| `x.piece(i64 token)` | `String` | the text of a token: ▁ is a space, <0xNN> is one byte |
| `x.next_rand()` | `i64` | ---- choosing the next token from the scores: temperature 0 = the highest; top_k 0 = off; top_p 1.0 = off |
| `x.sample(Tensor32 logits, double temp, i64 top_k, double top_p)` | `i64` |  |
| `x.generate(i64[] prompt, i64 count, double temp, i64 top_k, double top_p, i64 seed)` | `String` | the prompt tokens, then `count` new tokens (it stops at the end token); the text of the new tokens |

### struct `Lm`

| call | gives | what it does |
|---|---|---|
| `Lm::bad(String why)` | `Result<Llama, Error>` |  |
| `Lm::load(String path)` | `Result<Llama, Error>` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `llama_qx(float[] x)` | `void` | x as bytes, a scale for every 32 numbers (like Q8_0): a product with a quantised matrix uses it |
| `llama_qrow(i8^ wp, float^ wsp, i8^ xq, float^ xs, i64 nb)` | `float` | one row of a quantised matrix against the quantised x: nb blocks of 32 weights, two SDOT instructions each (the lanes are added without a call) |
| `llama_mv(QMat m, float[] x)` | `float[]` | y = W x for a matrix W of rows x cols (QMat) and a vector x of cols numbers. A quantised matrix: x is quantised too and every 32 numbers are two SDOT instructions (i8x16 dot); a float matrix: four numbers at a time (NEON), two sums, when cols is a multiple of 8 |
| `llama_row(QMat m, i64 r)` | `float[]` | the row r of a matrix as float numbers (an embedding) |
| `llama_rms(float[] x, Tensor32 gain, double eps)` | `float[]` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
