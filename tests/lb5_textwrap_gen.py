# Cases for tests/textwrap_test.jex made with Python's textwrap. Usage: python3 -I tests/lb5_textwrap_gen.py > tests/fixtures/textwrap_cases.txt
# a line: wrap W TEXTHEX LINESHEX,...  |  indent TEXTHEX PREFIXHEX RESULTHEX  |  dedent TEXTHEX RESULTHEX  |  shorten W TEXTHEX RESULTHEX    ("." is the empty text, "-" no lines)
import textwrap, random
h = lambda s: s.encode().hex() or '.'
texts = ["", "a", "the quick brown fox jumps over the lazy dog", "   leading and trailing   ", "one\ntwo\n\nthree", "a  b   c    d",
         "supercalifragilisticexpialidocious word", "x" * 25, "ab cd ef gh ij kl mn op", "tab\tsep\tcols", "line one\r\nline two", "word " * 30,
         "a-b-c-d very-long-hyphenated-compound-word here", "Hello  world, this is a long sentence to cut.", "   ", "\n\n", "a\n", "I am. You are. We were."]
rnd = random.Random(5)
words = ["a", "bb", "ccc", "dddd", "eeeee", "ffffffff", "g" * 12, "x-y", "é"]
for _ in range(80):
    texts.append("".join(rnd.choice(words) + rnd.choice([" ", " ", "  ", "\n", "\t", ""]) for _ in range(rnd.randrange(1, 14))))
tw = lambda **k: textwrap.TextWrapper(expand_tabs=False, break_on_hyphens=False, **k)
for t in texts:
    if "é" in t: continue            # the width counts bytes: ASCII only here
    for w in (1, 2, 5, 10, 20, 40):
        l = tw(width=w).wrap(t)
        print('wrap %d %s %s' % (w, h(t), ",".join(h(x) for x in l) if l else "-"))
dd = ["", "a", "  a\n  b", "   a\n    b\n", "\ta\n\t\tb", "  a\n\tb", "  a\n\n  b", "  a\n   \n  b", "    x\n  y\n      z\n", "a\n  b", "\n  a\n  b\n", "  a  \n  b  ", "   \n   ", " \t a\n \t b", "  a\n b\n   c"]
for t in dd: print('dedent %s %s' % (h(t), h(textwrap.dedent(t))))
ii = [("", "> "), ("a", "> "), ("a\nb", "> "), ("a\n\nb", "  "), ("a\n   \nb\n", "# "), ("a\n", ">"), ("\n\n", "x"), ("  a\n b\n", "--")]
for t, p in ii: print('indent %s %s %s' % (h(t), h(p), h(textwrap.indent(t, p))))
st = ["Hello world", "Hello  world, this is a long sentence", "  lots   of   blanks   here  ", "one", "supercalifragilistic word", "a b c d e f g h i j", "x" * 30, "", "ab cd"]
for t in st:
    for w in (5, 6, 7, 8, 10, 12, 16, 20, 40):
        try: r = textwrap.shorten(t, w)
        except ValueError: continue
        print('shorten %d %s %s' % (w, h(t), h(r)))
