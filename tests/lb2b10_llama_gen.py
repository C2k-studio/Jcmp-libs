# Data for tests/llama_test.jex (the parts of llama that need no model file): a small SentencePiece-style vocabulary made by BPE merges of a corpus (score = minus the number of the merge),
# the tokens of some texts by a reference tokenizer written here from the rule of SentencePiece / llama.cpp (every character is a symbol; the pair of neighbours whose joined text is in the
# vocabulary with the best score is merged, the leftmost on a tie; until no pair is left; a symbol that is not in the vocabulary becomes its bytes <0xNN>), xorshift64 numbers
# (Marsaglia 2003, shifts 13, 7, 17) for the seed of the library, and the quantisation of 32 floats (scale amax / 127, q = round half away from zero of x * 127 / amax) in float32.
# Usage: python3 -I tests/lb2b10_llama_gen.py > scratch/data_llama.txt
import numpy as np, sys
U = "▁"
corpus = ["hello world", "hello there", "world of words", "hello hello world"]
text = U + (" " + "").join(corpus).replace(" ", U)
# BPE training
words = [list(U + c.replace(" ", U)) for c in corpus]
merges = []
for step in range(14):
    counts = {}
    for w in words:
        for a, b in zip(w, w[1:]): counts[(a, b)] = counts.get((a, b), 0) + 1
    if not counts: break
    best = max(sorted(counts), key=lambda k: counts[k])
    merges.append(best)
    for i, w in enumerate(words):
        out = []; j = 0
        while j < len(w):
            if j + 1 < len(w) and (w[j], w[j + 1]) == best: out.append(w[j] + w[j + 1]); j += 2
            else: out.append(w[j]); j += 1
        words[i] = out
chars = sorted(set(ch for c in corpus for ch in c.replace(" ", U)) | {U})
pieces = ["<unk>", "<s>", "</s>"] + ["<0x%02X>" % b for b in range(256)] + chars
scores = [0.0, 0.0, 0.0] + [0.0] * 256 + [-100.0] * len(chars)
for i, (a, b) in enumerate(merges):
    pieces.append(a + b); scores.append(-float(i + 1))
ids = {p: i for i, p in enumerate(pieces)}
def encode(t):
    s = U + t.replace(" ", U)
    sym = list(s)
    while True:
        best = None
        for j in range(len(sym) - 1):
            p = sym[j] + sym[j + 1]
            if p in ids and (best is None or scores[ids[p]] > best[0]): best = (scores[ids[p]], j)
        if best is None: break
        j = best[1]; sym[j:j + 2] = [sym[j] + sym[j + 1]]
    out = [1]
    for x in sym:
        if x in ids: out.append(ids[x])
        else: out += [ids["<0x%02X>" % b] for b in x.encode()]
    return out
texts = ["hello world", "hello", "world hello", "word", "worlds", "hello there world of words", "", "  hello", "xyz", "héllo", "ก", "hhhh", "ld", "hello hello hello"]
sys.stdout.write("String[] pieces_list() { String[] p = arr(%d); %s return p; }\n" % (len(pieces) + 1, " ".join('p.push(unhex("%s"));' % x.encode().hex() for x in pieces)))
sys.stdout.write("double[] scores_list() { double[] s = arr(%d); %s return s; }\n" % (len(scores) + 1, " ".join("s.push(%r);" % x for x in scores)))
for t in texts:
    sys.stdout.write('    encode_case("%s", "%s");\n' % (t.encode().hex() or ".", ",".join(str(i) for i in encode(t))))
# the pieces that get a space: piece(id) of the ids of the vocabulary (the first merges)
sys.stdout.write("// PIECES\n" + "\n".join("    piece_case(%d, \"%s\");" % (ids[p], p.replace(U, " ").encode().hex() or ".") for p in pieces[259 + len(chars):] [:8]) + "\n")
# xorshift64
def xs(x):
    M = (1 << 64) - 1
    x ^= (x << 13) & M; x ^= x >> 7; x ^= (x << 17) & M
    return x
x = 88172645463325252; seq = []
for _ in range(8):
    x = xs(x); seq.append(x & 0x7FFFFFFF)
sys.stdout.write("// XORSHIFT\n" + ", ".join(str(v) for v in seq) + "\n")
# quantisation of 64 floats (2 blocks), float32
def lcg(n, seed):
    s = seed; out = []
    for _ in range(n):
        s = (s * 1103515245 + 12345) & 0x7fffffff
        out.append(((s >> 8) % 2001) / 1000.0 - 1.0)
    return out
xv = np.array(lcg(64, 5), dtype=np.float32) * np.float32(3.0)
xv[40] = np.float32(0.0)
xv[:32] *= np.float32(0.5)
q = []; sc = []
for b in range(2):
    blk = xv[b * 32:(b + 1) * 32]; amax = np.float32(np.abs(blk).max()); inv = np.float32(127.0) / amax
    sc.append(float(amax / np.float32(127.0)))
    for v in blk:
        t = np.float32(v * inv)
        q.append(int(np.floor(t + np.float32(0.5))) if t >= 0 else -int(np.floor(np.float32(0.5) - t)))
sys.stdout.write("// QX\n%s\n%s\n%s\n" % (", ".join(repr(float(v)) for v in xv), ", ".join(str(v) for v in q), ", ".join(repr(v) for v in sc)))
# rms
xr = np.array(lcg(10, 9)) * 2.0; g = np.array(lcg(10, 10)) + 1.5
y = xr / np.sqrt((xr ** 2).mean() + 1e-5) * g
sys.stdout.write("// RMS\n%s\n%s\n%s\n" % (", ".join(repr(float(v)) for v in xr), ", ".join(repr(float(v)) for v in g), ", ".join(repr(float(v)) for v in y)))
