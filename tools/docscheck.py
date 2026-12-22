#!/usr/bin/env python3
"""docscheck: every library must have a page docs/NAME.md with the 7 headings, a row in docs/README.md, a lesson lessons/NAME.md, an example examples/NAME.jex and a test (tests/NAME_test.* or
tests/NAME_*_test.*). Old gaps are listed in tools/docscheck-baseline.txt (one "NAME: what" for each); a gap that is NOT in the baseline is a new problem and makes --check fail.
Usage: python3 -I tools/docscheck.py [--check | --baseline | --report]   (default: print every gap)"""
import os, sys
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
H = ["What it is", "The first minute", "The calls you need", "Mistakes that people make", "Memory", "Cost", "See also"]
def gaps():
    out = []
    readme = open(os.path.join(root, "docs/README.md")).read()
    tests = os.listdir(os.path.join(root, "tests"))
    for f in sorted(os.listdir(os.path.join(root, "libs"))):
        if not f.endswith(".j"): continue
        n = f[:-2]
        d = os.path.join(root, "docs", n + ".md")
        if not os.path.exists(d): out.append("%s: no doc page" % n)
        else:
            t = open(d).read()
            m = [h for h in H if "## " + h not in t]
            if m: out.append("%s: headings missing (%s)" % (n, ", ".join(m)))
        if "`<%s>`" % n not in readme: out.append("%s: not in docs/README.md" % n)
        if not os.path.exists(os.path.join(root, "lessons", n + ".md")): out.append("%s: no lesson" % n)
        if not os.path.exists(os.path.join(root, "examples", n + ".jex")): out.append("%s: no example" % n)
        if not any(t.startswith(n + "_") and "test" in t for t in tests): out.append("%s: no test" % n)
    return out
base_path = os.path.join(root, "tools", "docscheck-baseline.txt")
g = gaps()
mode = sys.argv[1] if len(sys.argv) > 1 else ""
if mode == "--baseline":
    open(base_path, "w").write("\n".join(sorted(set(x.split(" (")[0] for x in g))) + "\n"); print("docscheck: baseline of %d gaps written" % len(g))
elif mode == "--check":
    base = set(x for x in open(base_path).read().split("\n") if x) if os.path.exists(base_path) else set()
    new = [x for x in g if x.split(" (")[0] not in base]
    for x in new: print("docscheck: NEW gap:", x)
    gone = [b for b in base if b and b not in set(x.split(" (")[0] for x in g)]
    if gone: print("docscheck: %d old gaps are fixed: run tools/docscheck.py --baseline to shorten the baseline" % len(gone))
    print("docscheck: ok (%d old gaps, %d new)" % (len(base) - len(gone), len(new)) if not new else "docscheck: %d new problem(s)" % len(new))
    sys.exit(1 if new else 0)
else:
    for x in g: print(x)
    print("%d gaps" % len(g))
