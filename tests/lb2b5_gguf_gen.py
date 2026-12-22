# Data blocks for tests/gguf_test.jex: a small GGUF v3 file written by hand from the format description of llama.cpp (docs of ggml: gguf.md), and the numbers
# that the library must read back, worked out here in Python (struct 'e' for half floats, the layouts of Q8_0 = half d + 32 int8, Q4_0 = half d + 16 bytes of nibbles:
# the low nibbles are weights 0..15 and the high nibbles weights 16..31, value = (nibble - 8) * d, BF16 = the high 16 bits of a float32).
# Usage: python3 -I tests/lb2b5_gguf_gen.py > scratch/data_gguf.txt
import struct, sys
def S(s): b = s.encode(); return struct.pack("<Q", len(b)) + b
def kv(key, ty, val): return S(key) + struct.pack("<I", ty) + val
def arr(et, items): return struct.pack("<IQ", et, len(items)) + b"".join(items)
meta = [
 kv("general.architecture", 8, S("llama")),
 kv("general.alignment", 4, struct.pack("<I", 32)),
 kv("llama.block_count", 4, struct.pack("<I", 4)),
 kv("k.u8", 0, struct.pack("<B", 200)), kv("k.i8", 1, struct.pack("<b", -128)),
 kv("k.u16", 2, struct.pack("<H", 65535)), kv("k.i16", 3, struct.pack("<h", -2)),
 kv("k.i32", 5, struct.pack("<i", -7)), kv("k.f32", 6, struct.pack("<f", 0.5)), kv("k.bool", 7, b"\x01"),
 kv("k.u64", 10, struct.pack("<Q", 5000000000)), kv("k.i64", 11, struct.pack("<q", -9)), kv("k.f64", 12, struct.pack("<d", 2.5)),
 kv("rope.freq", 6, struct.pack("<f", 10000.0)),
 kv("tokenizer.ggml.tokens", 9, arr(8, [S(t) for t in ["<unk>", "<s>", "a", "ไ", "ab"]])),
 kv("tokenizer.ggml.merges", 9, arr(8, [S("a b"), S("ab c")])),
 kv("tokenizer.ggml.scores", 9, arr(6, [struct.pack("<f", v) for v in (0.0, -1.0, -2.5, 3.25, 0.125)])),
 kv("k.ints", 9, arr(4, [struct.pack("<I", v) for v in (1, 2, 3)])),
]
def half(v): return struct.pack("<e", v)
def hf(b): return struct.unpack("<e", b)[0]
tensors = []   # (name, dims, type, bytes, expected floats)
f32 = [1.0, 2.0, 3.0, 4.0, 5.0, -6.5]
tensors.append(("a.f32", [3, 2], 0, b"".join(struct.pack("<f", v) for v in f32), f32))
f16 = [0.5, -2.0, 1.0, 0.25, 65504.0, 0.0, 6.103515625e-05, 5.960464477539063e-08]
tensors.append(("b.f16", [8], 1, b"".join(half(v) for v in f16), f16))
bf = [1.0, -2.5, 0.15625, 3.0]
tensors.append(("c.bf16", [4], 30, b"".join(struct.pack("<f", v)[2:] for v in bf), bf))
q8 = []; q8e = []
for d, vals in ((0.5, list(range(-16, 16))), (0.0625, [127, -128] + [0] * 30)):
    q8.append(half(d) + bytes((v & 255) for v in vals)); q8e += [v * hf(half(d)) for v in vals]
tensors.append(("d.q8", [32, 2], 8, b"".join(q8), q8e))
nib = [(i * 3) % 16 for i in range(32)]
q4 = half(0.25) + bytes(nib[j] | (nib[j + 16] << 4) for j in range(16))
q4e = [(n - 8) * hf(half(0.25)) for n in nib]
tensors.append(("e.q40", [32, 1], 2, q4, q4e))
tensors.append(("f.q41", [32], 3, bytes(20), []))
tensors.append(("g.f32x4", [2, 2, 2, 1], 0, b"".join(struct.pack("<f", float(i)) for i in range(8)), [float(i) for i in range(8)]))
infos = b""; data = b""; offs = []
for n, dims, ty, raw, e in tensors:
    off = len(data); offs.append(off)
    infos += S(n) + struct.pack("<I", len(dims)) + b"".join(struct.pack("<Q", x) for x in dims) + struct.pack("<IQ", ty, off)
    data += raw + bytes((-len(raw)) % 32)
head = b"GGUF" + struct.pack("<IQQ", 3, len(tensors), len(meta)) + b"".join(meta) + infos
head += bytes((-len(head)) % 32)
gg = head + data
out = 'String gg_file() { return unhex("%s"); }\n' % gg.hex()
def dl(n, v): return "double[] %s() { double[] r = arr(%d); %s return r; }\n" % (n, len(v) + 1, " ".join("r.push(%r);" % x for x in v))
for i, (n, dims, ty, raw, e) in enumerate(tensors): out += dl("gg_want%d" % i, e)
# the int8 weights and the scales that load_mat must keep (Q8_0 and Q4_0)
w8 = [v for d, vals in ((0.5, list(range(-16, 16))), (0.0625, [127, -128] + [0] * 30)) for v in vals]
out += "i64[] gg_q8_ints() { i64[] r = arr(65); %s return r; }\n" % " ".join("r.push(%d);" % v for v in w8)
out += "i64[] gg_q4_ints() { i64[] r = arr(33); %s return r; }\n" % " ".join("r.push(%d);" % (n - 8) for n in nib)
out += "i64 gg_data_start() { return %d; }\n" % len(head)
out += "i64 gg_total() { return %d; }\n" % len(gg)
sys.stdout.write(out)
