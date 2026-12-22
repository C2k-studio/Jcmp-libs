# Makes the case lines of tests/shlex_test.jex with Python's own shlex (split in POSIX mode, quote, join). Usage: python3 -I tests/lb5_shlex_gen.py > cases.txt
import shlex, random
h = lambda b: b.hex() or '.'
fixed = ["", "   ", "a", "a b  c", "  lead and trail  ", "cp 'my file' dest", 'say "hello world"', r'x\ y z', r'"a \"b\" c"', r'"a \n b"', r'"a \\ b"',
         "'a \\ b'", "a'b'\"c\"", "''", '""', "a '' b", "tab\tsep\nnl\rcr", "'unclosed", '"unclosed', "ends\\", '"ends \\', r'\'', r'\"', "$HOME `x` \"$y\"",
         "ก ข 'ค ง'", "café 'naïve'", "a\\\nb", "--opt='v w' -x", "a#b c", "\\\\", "'\\'", '"\\\\"', "a\"b c\"d"]
rnd = random.Random(3)
alpha = ["a", "b", " ", "'", '"', "\\", "\t", "x", "\n", "$", "-", "é"]
rand = ["".join(rnd.choice(alpha) for _ in range(rnd.randrange(0, 9))) for _ in range(120)]
for s in fixed + rand:
    try:
        w = shlex.split(s); ok = 1
    except ValueError:
        # Python stops at the error and gives nothing: only the ok flag is checked for these
        w = []; ok = 0
    print('split %s %d %s' % (h(s.encode()), ok, ",".join(h(x.encode()) for x in w) if w else "-"))
words = ["", "a", "a b", "it's", 'say "hi"', "x\\y", "$HOME", "a;b", "é ü", "tab\t", "new\nline", "-n", "a=b", "/usr/bin/x", "100%", "~", "*.txt", "'", "''", "a_b"]
for w in words: print('quote %s %s' % (h(w.encode()), h(shlex.quote(w).encode())))
for _ in range(100):
    ws = ["".join(rnd.choice(alpha) for _ in range(rnd.randrange(0, 6))) for _ in range(rnd.randrange(0, 5))]
    print('join %s %s' % (",".join(h(x.encode()) for x in ws) if ws else "-", h(shlex.join(ws).encode())))
