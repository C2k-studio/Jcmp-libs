# Cases for tests/xtorch_test.jex: numpy computes the forward values of every operation of the graph of xtorch (matmul, add, mul, relu, tanh, sigmoid, gelu (tanh form), silu, layer_norm, rms_norm,
# causal attention, conv2d, maxpool, embed, softmax_ce, mse, Tensor32 softmax / transpose / sums) and of the plain products, from inputs made by the generator of numbers written in the test
# (an LCG: s = (s * 1103515245 + 12345) & 0x7fffffff; value = ((s >> 8) % 2001) / 1000 - 1, the first s is the seed), in double precision.
# Usage: python3 -I tests/lb2b10_xtorch_gen.py > scratch/data_xtorch.txt
import numpy as np, math, sys
def lcg(rows, cols, seed, scale=1.0):
    s = seed; out = []
    for _ in range(rows * cols):
        s = (s * 1103515245 + 12345) & 0x7fffffff
        out.append(((s >> 8) % 2001) / 1000.0 - 1.0)
    return np.array(out).reshape(rows, cols) * scale
def lst(a): return "[" + ", ".join(repr(float(x)) for x in np.asarray(a).reshape(-1)) + "]"
out = []
def case(name, op, shapes, seeds, ints, y, extra=""):
    # shapes: [(r, c)] of the three inputs (None = unused); seeds; ints: the integer arguments; y: expected values
    out.append('    forward_case("%s", %d, %s, %s, %s, %s);' % (name, op, "[" + ",".join("%d,%d" % (s if s else (0, 0)) for s in shapes) + "]", "[" + ",".join(str(x) for x in seeds) + "]", "[" + ",".join(str(x) for x in ints) + "]", lst(y)))
A = lambda sh, sd: lcg(sh[0], sh[1], sd)
# the operations on tables
a = A((3, 4), 11); b = A((4, 5), 12)
case("matmul 3x4 @ 4x5", 0, [(3, 4), (4, 5), None], [11, 12, 0], [0], a @ b)
a = A((5, 6), 21); b = A((1, 6), 22)
case("add with a bias row", 1, [(5, 6), (1, 6), None], [21, 22, 0], [0], a + b)
b = A((5, 6), 23)
case("add of the same shape", 1, [(5, 6), (5, 6), None], [21, 23, 0], [0], a + b)
case("mul", 2, [(5, 6), (5, 6), None], [21, 23, 0], [0], a * b)
a = A((4, 6), 31)
case("relu", 3, [(4, 6), None, None], [31, 0, 0], [0], np.maximum(a, 0))
a = a * 3
case("tanh", 4, [(4, 6), None, None], [0, 0, 0], [0], None) if False else None
def scaled(sd, sc, r=4, c=6): return lcg(r, c, sd, sc)
a = lcg(4, 6, 31)
x3 = a * 3     # the cases below use the same numbers: the test multiplies by the scale (ints[0] / 1000)
case("tanh (inputs x 3)", 4, [(4, 6), None, None], [31, 0, 0], [3000], np.tanh(x3))
case("sigmoid (inputs x 3)", 5, [(4, 6), None, None], [31, 0, 0], [3000], 1 / (1 + np.exp(-x3)))
gelu = lambda v: 0.5 * v * (1 + np.tanh(math.sqrt(2 / math.pi) * (v + 0.044715 * v ** 3)))
case("gelu (inputs x 3)", 6, [(4, 6), None, None], [31, 0, 0], [3000], gelu(x3))
case("silu (inputs x 3)", 7, [(4, 6), None, None], [31, 0, 0], [3000], x3 / (1 + np.exp(-x3)))
x = lcg(3, 8, 41, 2); g = lcg(1, 8, 42) + 1.5; bb = lcg(1, 8, 43)
mu = x.mean(axis=1, keepdims=True); var = ((x - mu) ** 2).mean(axis=1, keepdims=True)
case("layer_norm (inputs x 2, gain + 1.5)", 8, [(3, 8), (1, 8), (1, 8)], [41, 42, 43], [2000, 1500], (x - mu) / np.sqrt(var + 1e-5) * g + bb)
case("rms_norm (inputs x 2, gain + 1.5)", 9, [(3, 8), (1, 8), None], [41, 42, 0], [2000, 1500], x / np.sqrt((x ** 2).mean(axis=1, keepdims=True) + 1e-5) * g)
# attention: 5 positions, width 8, 2 heads, causal
q = lcg(5, 8, 51); k = lcg(5, 8, 52); v = lcg(5, 8, 53)
o = np.zeros((5, 8))
for h in range(2):
    qh, kh, vh = q[:, h * 4:(h + 1) * 4], k[:, h * 4:(h + 1) * 4], v[:, h * 4:(h + 1) * 4]
    sc = qh @ kh.T / math.sqrt(4)
    sc = np.where(np.tril(np.ones((5, 5))) > 0, sc, -1e30)
    e = np.exp(sc - sc.max(axis=1, keepdims=True)); p = e / e.sum(axis=1, keepdims=True)
    o[:, h * 4:(h + 1) * 4] = p @ vh
case("attention causal, 5 positions, 2 heads", 10, [(5, 8), (5, 8), (5, 8)], [51, 52, 53], [2], o)
# conv2d: 2 images of 2 channels 5 x 5, 3 filters 3 x 3
def conv(x, w, bias, cin, h, wd, cout, k, stride, pad):
    n = x.shape[0]; ho = (h + 2 * pad - k) // stride + 1; wo = (wd + 2 * pad - k) // stride + 1
    res = np.zeros((n, cout * ho * wo))
    for i in range(n):
        img = np.pad(x[i].reshape(cin, h, wd), ((0, 0), (pad, pad), (pad, pad)))
        for co in range(cout):
            kern = w[co].reshape(cin, k, k)
            for oy in range(ho):
                for ox in range(wo):
                    patch = img[:, oy * stride:oy * stride + k, ox * stride:ox * stride + k]
                    res[i, co * ho * wo + oy * wo + ox] = (patch * kern).sum() + bias[0, co]
    return res
x = lcg(2, 50, 61); w = lcg(3, 18, 62); bias = lcg(1, 3, 63)
case("conv2d 2 x (2 x 5 x 5), 3 filters of 3 x 3, stride 1, pad 1", 11, [(2, 50), (3, 18), (1, 3)], [61, 62, 63], [2, 5, 5, 3, 3, 1, 1], conv(x, w, bias, 2, 5, 5, 3, 3, 1, 1))
case("conv2d stride 2, pad 0", 11, [(2, 50), (3, 18), (1, 3)], [61, 62, 63], [2, 5, 5, 3, 3, 2, 0], conv(x, w, bias, 2, 5, 5, 3, 3, 2, 0))
w1 = lcg(2, 2 * 1 * 1, 64); b1 = lcg(1, 2, 65)
case("conv2d 1 x 1 filters (a mix of the channels)", 11, [(2, 50), (2, 2), (1, 2)], [61, 64, 65], [2, 5, 5, 2, 1, 1, 0], conv(x, w1, b1, 2, 5, 5, 2, 1, 1, 0))
# maxpool: 2 images of 2 channels 4 x 4, k = 2
xm = lcg(2, 32, 71)
pooled = xm.reshape(2, 2, 2, 2, 2, 2).transpose(0, 1, 2, 4, 3, 5).reshape(2, 2, 2, 2, 4).max(axis=4).reshape(2, 8)
case("maxpool 2 x (2 x 4 x 4), k = 2", 12, [(2, 32), None, None], [71, 0, 0], [2, 4, 4, 2], pooled)
# embed: a table of 6 x 4, ids 3 0 3 5
t = lcg(6, 4, 81)
case("embed ids 3 0 3 5", 13, [(6, 4), None, None], [81, 0, 0], [3, 0, 3, 5], t[[3, 0, 3, 5]])
sys.stdout.write("\n".join(out) + "\n")
# the sums of the plain products (the sizes cross the blocks of the micro-kernel: 4 x 8)
prod = []
for (m, k, n) in [(1, 1, 1), (2, 3, 4), (3, 4, 5), (5, 7, 9), (8, 8, 8), (17, 19, 23), (32, 32, 32), (33, 17, 65), (64, 48, 40), (100, 100, 100), (130, 70, 90)]:
    a = lcg(m, k, 100 + m); b = lcg(k, n, 200 + n); c = a @ b
    prod.append("    product_case(%d, %d, %d, %r, %r, %r, %r);" % (m, k, n, float(c.sum()), float((c ** 2).sum()), float(c[0, 0]), float(c[-1, -1])))
sys.stdout.write("// PRODUCTS\n" + "\n".join(prod) + "\n")
# nt_exp and nt_tanh against Python math
pts = [-30.0, -20.0, -10.0, -5.0, -2.0, -1.0, -0.5, -0.1, -0.001, 0.0, 0.001, 0.1, 0.5, 1.0, 2.0, 5.0, 10.0, 20.0, 30.0]
sys.stdout.write("// EXP\n" + "\n".join("    exp_case(%r, %r, %r);" % (p, math.exp(p), math.tanh(p)) for p in pts) + "\n")
# softmax rows, softmax_ce, mse
z = lcg(4, 5, 91, 3); e = np.exp(z - z.max(axis=1, keepdims=True)); sm = e / e.sum(axis=1, keepdims=True)
sys.stdout.write("// SOFTMAX\n" + lst(sm) + "\n")
cls = [2, 0, 4, 1]; ce = float(np.mean([-math.log(sm[i, c]) for i, c in enumerate(cls)]))
sys.stdout.write("// CE\n%r\n" % ce)
t1 = lcg(4, 5, 92); sys.stdout.write("// MSE\n%r\n" % float(((z - t1) ** 2).mean()))
