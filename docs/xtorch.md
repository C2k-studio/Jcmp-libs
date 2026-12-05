# `<xtorch>` — tensors and small neural networks that train on the phone

Version 0.7.4 · source: [`libs/xtorch.j`](../libs/xtorch.j) · license MPL-2.0

## Install and use

```
jex install xtorch simd        # fetch it (once)
jex list                 # every library; a * marks the ones installed
jex remove xtorch         # take it away
```

In your program:

```
#import <simd>
#import <xtorch>
```

Build: `jexcmp program.jex -o program`

It uses: [`<simd>`](simd.md) (installed with the same command above).

A `Tensor` is a table of numbers; a `Network` is layers of neurons that learn with `fit`, answer with `predict` and keep their weights in a `.jw` text file.

## About (the header of the library)

```
xtorch 0.7.4 -- tensors and small neural networks that train on the phone.   #import <xtorch>   (needs jexcmp 1.1.0.0; license: MPL-2.0)
0.7.2: matmul_fast and Tensor32.matmul use the micro-kernel product nt_gemm (4 x 8 pieces, fmla, packed strips and panels; the order of the sums is fixed, see nt_gemm)
0.2.0: Tensor::matmul_fast(o): float32 + NEON dot products + threads for big tables (see the fast way below)
Gpt m = Gpt::make(256, 64, 64, 4, 2, 1);   m.step(data, starts, lr, decay, clip);   m.write(prompt, n, temp, topk, seed)      // 0.7.0: a GPT that trains on the phone (bottom of this file)
Tensor a = Tensor::zeros(2, 3);   a.set(0, 1, 5.0);   Tensor c = a.matmul(b);   Tensor p = c.relu().softmax();
Network n = Network::make();   n.add(2, 8);   n.add(8, 1);                // layers of neurons: relu between them
n.fit(x, y, 3000, 0.1);   Tensor out = n.predict(x);   n.save("m.jw");   Network m = Network::load("m.jw");
A Tensor is a table of rows x cols numbers (double); the methods return new Tensors. The file .jw is a text file (the weights).
```

## Example

File `examples/xtorch.jex`; build and run it:

```
jexcmp examples/xtorch.jex -o xtorch && ./xtorch
```

```jex
#import <stdlib>
#import <math>
#import <xtorch>
void main() {
    Tensor x = Tensor::zeros(4, 2);                 // 4 examples with 2 numbers each
    Tensor y = Tensor::zeros(4, 1);                 // the answer for each
    x.set(1, 1, 1.0); x.set(2, 0, 1.0); x.set(3, 0, 1.0); x.set(3, 1, 1.0);
    y.set(1, 0, 1.0); y.set(2, 0, 1.0);             // XOR: 0 0 -> 0, 0 1 -> 1, 1 0 -> 1, 1 1 -> 0
    Network n = Network::make();
    n.add(2, 8);                                    // a layer: 2 numbers in, 8 neurons
    n.add(8, 1);
    double loss = n.fit(x, y, 4000, 0.1);           // learn: 4000 rounds, rate 0.1
    Tensor out = n.predict(x);
    cout << (loss < 0.001) << " " << (out.get(1, 0) > 0.5) << " " << (out.get(3, 0) < 0.5) << "\n";
    n.save("xor.jw");                               // the weights go to a text file; Network::load("xor.jw") reads them back
}
```

What it prints:

```
true true true
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Tensor`

| field | type | what it is |
|---|---|---|
| `rows` | `i64` |  |
| `cols` | `i64` |  |
| `d` | `double[]` |  |

| call | gives | what it does |
|---|---|---|
| `Tensor::zeros(i64 rows, i64 cols)` | `Tensor` | a table of rows x cols numbers, all 0 |
| `x.get(i64 r, i64 c)` | `double` | the number at row r, column c |
| `x.set(i64 r, i64 c, double v)` | `void` | put a number at row r, column c |
| `x.matmul(Tensor o)` | `Tensor` | the matrix product with another tensor |
| `x.matmul_fast(Tensor o)` | `Tensor` | the same as matmul, much faster for big tables (pack to float32, dot products, threads); the numbers are float32 inside, so the last digits differ |
| `x.add(Tensor o)` | `Tensor` | add another tensor (one row is added to every row: the bias) |
| `x.transpose()` | `Tensor` | rows and columns exchanged |
| `x.relu()` | `Tensor` | negative numbers become 0 |
| `x.softmax()` | `Tensor` | every row becomes numbers that sum to 1 |

### struct `Dense`

A layer of neurons: y = x @ w + b. forward() remembers x; backward() learns (plain gradient descent) and gives the gradient for the layer before.

| field | type | what it is |
|---|---|---|
| `w` | `Tensor` |  |
| `b` | `Tensor` |  |
| `x` | `Tensor` |  |

| call | gives | what it does |
|---|---|---|
| `Dense::make(i64 inputs, i64 outputs, i64 seed)` | `Dense` | one layer: `inputs` numbers in, `outputs` neurons, random start (seed) |
| `x.forward(Tensor x)` | `Tensor` | the answer of the layer for x |
| `x.backward(Tensor dy, double rate)` | `Tensor` | learn from the error `dy` of the answer (rate = the size of a step); gives the error for the layer before |

### struct `Network`

A network of layers: every layer is Dense, with relu after all of them but the last. Trained by gradient descent on the mean squared error.

| field | type | what it is |
|---|---|---|
| `layers` | `Dense[]` |  |
| `count` | `i64` |  |
| `seed` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `Network::make()` | `Network` | an empty network |
| `x.add(i64 inputs, i64 outputs)` | `void` | add a layer (relu between layers) |
| `x.predict(Tensor x)` | `Tensor` | the answer of the network for x |
| `x.step(Tensor x, Tensor y, double rate)` | `double` | one round of learning on x and y; gives the loss |
| `x.fit(Tensor x, Tensor y, i64 rounds, double rate)` | `double` | many rounds (`rounds`, `rate`); gives the last loss |
| `x.text()` | `String` | the weights as text |
| `x.save(String path)` | `bool` | write the weights to a .jw file |
| `Network::load(String path)` | `Network` | read a network from a .jw file |

### struct `Tensor32`

| field | type | what it is |
|---|---|---|
| `shape` | `i64[]` | 1 to 4 numbers, the last one is the width of a row |
| `d` | `float[]` |  |

| call | gives | what it does |
|---|---|---|
| `Tensor32::make(i64[] shape)` | `Tensor32` |  |
| `Tensor32::zeros(i64 rows, i64 cols)` | `Tensor32` |  |
| `Tensor32::random(i64 rows, i64 cols, i64 seed, double scale)` | `Tensor32` | numbers from -scale to scale (a small generator with the seed: the same seed gives the same numbers) |
| `Tensor32::from_list(i64 rows, i64 cols, double[] v)` | `Tensor32` | from a flat list of numbers, row by row |
| `x.size()` | `i64` |  |
| `x.cols()` | `i64` |  |
| `x.rows()` | `i64` |  |
| `x.get(i64 r, i64 c)` | `double` |  |
| `x.set(i64 r, i64 c, double v)` | `void` |  |
| `x.gather(i64[] idx)` | `Tensor32` | the rows idx[0], idx[1], ... as a new table (a mini-batch) |
| `x.copy()` | `Tensor32` |  |
| `x.reshape(i64[] shape)` | `Tensor32` | the same numbers with another shape (the product must stay the same; a copy) |
| `x.add(Tensor32 o)` | `Tensor32` | a + b: the same shape, or b is one row that is added to every row (the bias) |
| `x.mul(Tensor32 o)` | `Tensor32` |  |
| `x.scale(double k)` | `Tensor32` |  |
| `x.transpose()` | `Tensor32` |  |
| `x.relu()` | `Tensor32` |  |
| `x.softmax()` | `Tensor32` | every row becomes numbers that sum to 1 |
| `x.sum()` | `double` |  |
| `x.mean()` | `double` |  |
| `x.matmul(Tensor32 o)` | `Tensor32` | a @ b. Small tables: three plain loops in the order i, k, j (the inner loop walks both rows). Big tables: packed, dot products, threads (as matmul_fast). |

### struct `Linear`

the two parameters of a layer (node numbers of the graph that made it)

| field | type | what it is |
|---|---|---|
| `w` | `i64` |  |
| `b` | `i64` |  |

### struct `Graph`

| field | type | what it is |
|---|---|---|
| `val` | `Tensor32[]` | the value of every node |
| `grad` | `Tensor32[]` | its gradient (zeros until backward) |
| `op` | `i64[]` |  |
| `pa` | `i64[]` | the first parent (a node number, -1 for none) |
| `pb` | `i64[]` |  |
| `pc` | `i64[]` | the third parent (attention), -1 for none |
| `iarg` | `i64[]` | a number of the node (attention: the number of heads) |
| `aux` | `i64[]` | whole numbers of the nodes (class numbers, embedding ids), one run per node |
| `aux_off` | `i64[]` | where the run of a node starts in aux |
| `aux_keep` | `i64` | the length of aux at mark() |
| `target` | `Tensor32[]` | the target table of an mse node, the probabilities of softmax_ce / attention, the normalised x of a norm |
| `extra` | `Tensor32[]` | a second table of a node (the 1/sigma of every row of a norm) |
| `count` | `i64` | the nodes now |
| `keep` | `i64` | the nodes before mark(): the parameters |
| `m` | `Tensor32[]` | AdamW: the first and second moments of every parameter (made at the first adamw call) |
| `v` | `Tensor32[]` |  |
| `acc` | `Tensor32[]` | the sum of the gradients of several sequences (a batch), one table per node (made by acc_add) |
| `steps` | `i64` | AdamW steps done |
| `b1t` | `double` | beta1 ^ steps |
| `b2t` | `double` |  |

| call | gives | what it does |
|---|---|---|
| `Graph::make()` | `Graph` |  |
| `x.node(i64 op, i64 a, i64 b, Tensor32 v)` | `i64` |  |
| `x.input(Tensor32 t)` | `i64` |  |
| `x.param(Tensor32 t)` | `i64` |  |
| `x.mark()` | `void` | the nodes made so far are the parameters; clear() goes back to this point |
| `x.clear()` | `void` |  |
| `x.value(i64 n)` | `Tensor32` |  |
| `x.gradient(i64 n)` | `Tensor32` |  |
| `x.matmul(i64 a, i64 b)` | `i64` |  |
| `x.add(i64 a, i64 b)` | `i64` |  |
| `x.mul(i64 a, i64 b)` | `i64` |  |
| `x.relu(i64 a)` | `i64` |  |
| `x.tanh(i64 a)` | `i64` |  |
| `x.sigmoid(i64 a)` | `i64` |  |
| `x.embed(i64 table, i64[] ids)` | `i64` | rows of a table of vectors (token numbers -> vectors): ids has one number per row of the result; the table is a parameter of shape vocab x width |
| `x.gelu(i64 a)` | `i64` | GELU (the tanh form) and SiLU (x times sigmoid x) |
| `x.silu(i64 a)` | `i64` |  |
| `x.layer_norm(i64 a, i64 gain, i64 bias)` | `i64` | every row: (x - mean) / sqrt(variance + 0.00001), then times gain and plus bias (gain and bias: one row each, as parameters) |
| `x.rms_norm(i64 a, i64 gain)` | `i64` | every row: x / sqrt(mean of squares + 0.00001), times gain (the norm of the Llama models: no mean, no bias) |
| `x.attention(i64 q, i64 k, i64 v, i64 heads)` | `i64` | causal self-attention of one sequence: q, k, v have one row per position and the width is split into `heads` equal parts; position i looks at the positions 0..i only: softmax(q.k / sqrt(width of a head)) @ v |
| `x.conv2d(i64 x, i64 w, i64 b, i64 c_in, i64 h, i64 wd, i64 c_out, i64 k, i64 stride, i64 pad)` | `i64` | a convolution over images: x has one image per row, stored as channels x height x width (c_in * h * w numbers); w is a parameter of c_out rows of c_in * k * k numbers; b a parameter of one row of c_out numbers. Square window k, stride, zero padding. The result has c_out * ho * wo numbers per row with ho = (h + 2 pad - k) / stride + 1 (the same for wo). |
| `x.maxpool(i64 x, i64 c, i64 h, i64 wd, i64 k)` | `i64` | the biggest number of every k x k square (stride k) of every channel: c channels of h x wd per row; h and wd should be multiples of k |
| `x.mse(i64 a, Tensor32 target)` | `i64` | the mean of the squares of (a - target): one number |
| `x.softmax_ce(i64 a, i64[] classes)` | `i64` | softmax of every row of a (the scores), then the mean of -log(probability of the right class); classes: one class number per row |
| `x.give(i64 n, Tensor32 g)` | `void` | adds g to the gradient of node n |
| `x.backward(i64 loss)` | `void` | the gradients of everything the node `loss` depends on (loss: a node with one number); the gradients of an earlier step are forgotten |
| `x.linear(i64 inputs, i64 outputs, i64 seed)` | `Linear` | a layer: y = x @ w + b; the two parameters are made now (call it before mark()) |
| `x.apply(Linear l, i64 x)` | `i64` |  |
| `x.clip(double max_norm)` | `double` | the size of the gradient of all parameters (the square root of the sum of squares); when it is above max_norm all gradients are made smaller so that it is max_norm |
| `x.adamw(double lr, double decay)` | `void` | AdamW: the moving averages of the gradient and of its square (beta 0.9 and 0.999), and the weight decay that is taken from the weights themselves |
| `x.save(String path)` | `bool` | the parameters in a text file (numbers with 9 digits); load() puts them back into a graph that has the same parameters (same order and shapes) |
| `x.load(String path)` | `bool` |  |
| `x.acc_add()` | `void` | a batch of several sequences: after each backward() call acc_add() to keep the gradients of the parameters; at the end acc_apply(1 / batch) puts the mean into the gradients, and clip / adamw / sgd work as usual |
| `x.acc_apply(double scale)` | `void` |  |
| `x.sgd(double rate)` | `void` | plain gradient descent on the parameters (the first `keep` nodes that are parameters) |

### struct `Sched`

learning-rate schedules: step from 0 to total

| call | gives | what it does |
|---|---|---|
| `Sched::cosine(i64 step, i64 total, i64 warm, double base, double low)` | `double` | grows from 0 to base in `warm` steps, then falls to low along a cosine until `total` |

### struct `Gpt`

| field | type | what it is |
|---|---|---|
| `g` | `Graph` |  |
| `vocab` | `i64` |  |
| `ctx` | `i64` |  |
| `d` | `i64` |  |
| `heads` | `i64` |  |
| `layers` | `i64` |  |
| `emb` | `i64` |  |
| `pos` | `i64` |  |
| `gfin` | `i64` |  |
| `head` | `Linear` |  |
| `wq` | `Linear[]` |  |
| `wk` | `Linear[]` |  |
| `wv` | `Linear[]` |  |
| `wo` | `Linear[]` |  |
| `up` | `Linear[]` |  |
| `down` | `Linear[]` |  |
| `gain1` | `i64[]` |  |
| `gain2` | `i64[]` |  |
| `rng` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `Gpt::make(i64 vocab, i64 ctx, i64 d, i64 heads, i64 layers, i64 seed)` | `Gpt` | a new model with random weights (the same seed gives the same model) |
| `Gpt::bytes(String text)` | `i64[]` | a text as byte numbers |
| `Gpt::text_of(i64[] ids)` | `String` | byte numbers as a text |
| `x.forward(i64[] ids)` | `i64` | the scores of the next token at every position of ids (a node: ids.len rows of vocab numbers) |
| `x.step(i64[] data, i64[] starts, double lr, double decay, double clip)` | `double` | one learning step on a batch: every start in `starts` is the beginning of a sequence of ctx + 1 numbers in data (the first ctx are the input, the next token at every place is the answer). The gradients of the sequences are averaged; clip: the biggest size of the gradient (0 = no clip). Returns the mean loss of the batch. |
| `x.loss_on(i64[] data, i64[] starts)` | `double` | the mean loss on sequences (no learning): for a check on text the model has not seen |
| `x.next_rand()` | `i64` |  |
| `x.next_token(i64[] ids, double temp, i64 top_k)` | `i64` | the next token after the numbers in ids (the last ctx of them are used): temperature 0 = the best; top_k 0 = any |
| `x.write(i64[] prompt, i64 count, double temp, i64 top_k, i64 seed)` | `String` | `count` new tokens after the prompt (byte numbers); the text of the new ones |
| `x.save(String path)` | `bool` | the weights go to `path`, the sizes to `path.cfg` |
| `Gpt::load(String path)` | `Gpt` | a model from a file written by save (a Gpt with vocab 0 when the files cannot be read) |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `nt_exp(double x)` | `double` | exp and tanh in about 15 multiplications (Math::exp and Math::tanh take 100 ns each): exp(x) = (exp(x / 64) by a polynomial of degree 6) ^ 64; the relative error is below 1e-4 for -30 < x < 30. tanh(x) = 1 - 2 / (exp(2x) + 1), with a series near 0 (no cancellation) and 1 beyond 9. |
| `nt_tanh(double x)` | `double` |  |
| `mm_rows(void^ arg)` | `void` |  |
| `nt_kern48(float^ ap, float^ bp, float^ c, i64 k, i64 ldc)` | `void` | the piece: c[r * ldc + j] = the sums over kk of a[kk * 4 + r] * b[kk * 8 + j], r < 4, j < 8 (a function of its own with no calls: every vector stays in a register) |
| `nt_gemm_rows(void^ arg)` | `void` | the strips [gm_range[2 id], gm_range[2 id + 1]) of C; the panel is the outer loop, so that one panel of B (k * 32 bytes) stays in the cache while the strips go by |
| `nt_gemm(float^ a, float^ b, float^ c, i64 m, i64 k, i64 n, i64 threads)` | `void` | c = a x b (c is written); threads = 1 .. 8 (the strips of 4 rows are shared among them) |
| `nt_mm_small(float^ ap, float^ bp, float^ cp, i64 m, i64 k, i64 n)` | `void` | c = a x b for small tables, n a multiple of 4: four columns of two rows at a time stay in registers while k runs (a function of its own with no calls, so that the compiler keeps every vector in a register) |
| `nt_att_scores(float^ q, float^ k, float^ pr, i64 t, i64 w, i64 heads, float sc)` | `void` | ---- attention kernels (dh = the width of a head, a multiple of 4): four numbers at a time, with no calls but the sum of four lanes pr[(h * t + i) * t + j] = (q_i . k_j) * sc for j <= i, in every head |
| `nt_att_out(float^ pr, float^ v, float^ out, i64 t, i64 w, i64 heads)` | `void` | out_i += p_ij * v_j (the probabilities pr are ready) |
| `nt_att_back(i64 t, i64 w, i64 heads, float sc)` | `void` |  |
| `OP_INPUT()` | `i64` | operations of the tape |
| `OP_PARAM()` | `i64` |  |
| `OP_MATMUL()` | `i64` |  |
| `OP_ADD()` | `i64` |  |
| `OP_MUL()` | `i64` |  |
| `OP_RELU()` | `i64` |  |
| `OP_TANH()` | `i64` |  |
| `OP_SIGMOID()` | `i64` |  |
| `OP_MSE()` | `i64` |  |
| `OP_SOFTMAX_CE()` | `i64` |  |
| `OP_EMBED()` | `i64` |  |
| `OP_GELU()` | `i64` |  |
| `OP_SILU()` | `i64` |  |
| `OP_LAYER_NORM()` | `i64` |  |
| `OP_RMS_NORM()` | `i64` |  |
| `OP_ATTENTION()` | `i64` |  |
| `OP_CONV2D()` | `i64` |  |
| `OP_MAXPOOL()` | `i64` |  |
| `shuffled(i64 n, i64 seed)` | `i64[]` | the numbers 0 .. n-1 in a mixed order (the same seed gives the same order): for mini-batches |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
