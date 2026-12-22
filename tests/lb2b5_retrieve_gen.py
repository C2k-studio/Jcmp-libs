# Makes tests/retrieve_test.jex from tests/retrieve_test.tpl (the expected passages, order and BM25 scores come from this independent Python
# implementation of the rules in the header of retrieve.j: terms, passages, idf = ln((N - df + 0.5) / (df + 0.5) + 1), k1 = 1.5, b = 0.75).
# Usage: python3 -I tests/lb2b5_retrieve_gen.py > tests/retrieve_test.jex
import math, sys
docs = [("lang.md", "# Files\nOpen a file with Fs::open and read the file text.\n\nClose the file after reading.\n# Loops\nA for loop runs a block many times.\nThe loop ends at the last number."),
        ("net.md", "# Network\nA socket connects to a server and sends bytes.\n\nThe server answers with bytes."),
        ("thai.md", "# ไทย\nการเปิดไฟล์ในภาษา\n\nลูปทำซ้ำ"),
        ("mix.txt", "File_name_2 and FILE name\n\nx")]
def terms(text):
    out = []; word = ""; run = []
    def flush():
        nonlocal run
        if len(run) == 1: out.append(run[0])
        else:
            for k in range(len(run) - 1): out.append(run[k] + run[k + 1])
        run = []
    for ch in text + "\0":
        c = ord(ch)
        al = ch.isascii() and (ch.isalnum() or ch == "_") and c != 0
        if al:
            flush(); word += ch.lower()
        elif c >= 128:
            if word: out.append(word); word = ""
            run.append(ch)
        else:
            if word: out.append(word); word = ""
            flush()
    return out
def passages(doc, text):
    ps = []; cur = ""
    def add():
        nonlocal cur
        if len(cur) >= 3: ps.append((doc, cur))
        cur = ""
    for line in text.split("\n"):
        blank = line.strip() == ""; head = line[:1] == "#"
        if (blank or head) and cur: add()
        if not blank: cur = cur + "\n" + line if cur else line
    if cur: add()
    return ps
P = [p for d, t in docs for p in passages(d, t)]
T = [terms(t) for d, t in P]
N = len(P); avg = sum(len(t) for t in T) / N
df = {}
for t in T:
    for w in set(t): df[w] = df.get(w, 0) + 1
def search(q, k):
    sc = [0.0] * N
    for w in terms(q):
        if w not in df: continue
        idf = math.log((N - df[w] + 0.5) / (df[w] + 0.5) + 1)
        for p in range(N):
            tf = T[p].count(w)
            if tf: sc[p] += idf * tf * 2.5 / (tf + 1.5 * (0.25 + 0.75 * len(T[p]) / avg))
    res = []
    for _ in range(k):
        b = -1; bs = 0.0
        for p in range(N):
            if sc[p] > bs: bs = sc[p]; b = p
        if b < 0: break
        res.append((b, bs)); sc[b] = 0.0
    return res
queries = [("open a file", 3), ("file", 5), ("loop", 2), ("socket server bytes", 3), ("nothing_here", 3), ("", 3), ("file_name_2", 2), ("FILE", 1), ("ไฟล์", 2), ("เปิดไฟล์", 3), ("ลูป", 1), ("loop loop", 1), ("the", 4), ("file", 0)]
h = lambda s: s.encode().hex()
tpl = open("tests/retrieve_test.tpl").read()
d = "".join('    r.add("%s", unhex("%s"));\n' % (n, h(t)) for n, t in docs)
q = ""
for text, k in queries:
    res = search(text, k)
    q += '    case_search("%s", %d, %d, "%s", "%s");\n' % (h(text), k, len(res), ",".join(str(b) for b, s in res), ",".join(repr(s) for b, s in res))
ps = "".join('    check_text("passage %d text", r.ptext[%d], unhex("%s"));\n    check_text("passage %d doc", r.pname[%d], "%s");\n' % (i, i, h(t), i, i, d_) for i, (d_, t) in enumerate(P))
sys.stdout.write(tpl.replace("@@DOCS@@", d).replace("@@QUERIES@@", q).replace("@@PASSAGES@@", ps).replace("@@NP@@", str(N)).replace("@@NTERMS@@", str(len(df))).replace("@@AVG@@", repr(avg)))
