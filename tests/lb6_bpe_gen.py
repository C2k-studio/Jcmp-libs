# Cases for tests/bpe_test.jex: a naive Python version of byte pair encoding written from the description in the head of bpe.j (counts with Counter, the pair that occurs most, the smallest pair on a tie,
# a left to right merge), on training texts of several kinds, and the ids that it gives to probe texts. A line: case TRAINHEX MERGES NMERGES MERGELIST PROBEHEX IDS
# Usage: python3 -I tests/lb6_bpe_gen.py > tests/fixtures/bpe_cases.txt
import random, sys
from collections import Counter
def train(text, merges):
    seq = list(text.encode()); out = []
    while len(out) < merges and len(seq) >= 2:
        c = Counter(zip(seq, seq[1:]))
        best = min(c, key=lambda p: (-c[p], p))
        if c[best] < 2: break
        out.append(best); new = 255 + len(out); s = []; i = 0
        while i < len(seq):
            if i + 1 < len(seq) and (seq[i], seq[i + 1]) == best: s.append(new); i += 2
            else: s.append(seq[i]); i += 1
        seq = s
    return out
def encode(text, merges):
    seq = list(text.encode())
    for k, (a, b) in enumerate(merges):
        s = []; i = 0
        while i < len(seq):
            if i + 1 < len(seq) and (seq[i], seq[i + 1]) == (a, b): s.append(256 + k); i += 2
            else: s.append(seq[i]); i += 1
        seq = s
    return seq
hx = lambda s: s.encode().hex() or "."
rnd = random.Random(9)
texts = ["low lower lowest low low newer newest", "aaaa aaaa aaaa", "abababababab", "abc", "", "a", "the quick brown fox jumps over the lazy dog. " * 6, "สวัสดีครับ สวัสดีครับ ขอบคุณครับ สวัสดี", "x" * 40, "line one\nline two\nline three\nline one\n", "abcabcabcabcabc"]
alpha = "abcd e"
texts.append("".join(rnd.choice(alpha) for _ in range(300)))
texts.append("".join(rnd.choice("ab") for _ in range(200)))
probes = ["lowest", "hello world", "", "aaaa", "ababab", "the lazy dog", "สวัสดี", "newer low", "zzz", "x" * 10, "café"]
for t in texts:
    for merges in (0, 3, 10, 60):
        m = train(t, merges)
        for p in probes[:5] if merges not in (10, 60) else probes:
            print("case", hx(t), merges, len(m), ",".join("%d:%d" % x for x in m) or "-", hx(p), ",".join(map(str, encode(p, m))) or "-")
