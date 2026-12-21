#!/usr/bin/env python3
"""stylecheck.py: the call style and the teaching of the libraries (docs/LIBRARY-STYLE.md).
python3 tools/stylecheck.py [NAME ...]   : the problems of each library, and a summary
python3 tools/stylecheck.py --baseline    : write tools/stylecheck-baseline.txt (the problems of today)
python3 tools/stylecheck.py --check       : fail when a library has a problem that is not in the baseline
"""
import os, re, sys
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
libs = os.path.join(root, "libs")
HEADINGS = ["What it is", "The first minute", "The calls you need", "Mistakes that people make", "Memory", "Cost", "See also"]
SKIP = {"example"}

def camel(n):
    return "".join(p.capitalize() for p in re.split(r"[_]", n))

def check(name):
    p = os.path.join(libs, name + ".j")
    src = open(p, encoding="utf-8").read()
    lines = src.splitlines()
    out = []
    first = lines[0] if lines else ""
    if not re.match(r"^// %s \d+\.\d+\.\d+ -- .+#import <%s>" % (re.escape(name), re.escape(name)), first):
        out.append("first-line")
    if not re.search(r"^\s*//.*\busing %s\s*;" % camel(name), "\n".join(lines[:16]), re.M):
        out.append("no-using-line")            # the header must show the short form: using Name;   (docs/LIBRARY-STYLE.md, the one rule)
    if not re.search(r"^struct %s\b" % camel(name), src, re.M | re.I):
        out.append("struct-%s" % camel(name))
    pref = [m for m in re.findall(r"^[A-Za-z0-9_<>\^\[\], ]+? (%s_[a-z0-9_]+)\(" % re.escape(name), src, re.M)]
    if pref:
        out.append("prefixed-functions(%d)" % len(pref))
    if not os.path.exists(os.path.join(root, "examples", name + ".jex")):
        out.append("no-example")
    if not os.path.exists(os.path.join(root, "tests", name + "_test.jex")):
        out.append("no-test")
    small = len(lines) <= 150
    d = os.path.join(root, "docs", name + ".md")
    if small:
        pass
    elif not os.path.exists(d):
        out.append("no-doc")
    else:
        t = open(d, encoding="utf-8").read()
        miss = [h for h in HEADINGS if not re.search(r"^#+ .*%s" % re.escape(h), t, re.M | re.I)]
        if miss:
            out.append("doc-headings(%d missing)" % len(miss))
    if not small and not os.path.exists(os.path.join(root, "lessons", name + ".md")):
        out.append("no-lesson")
    return out

def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    names = args or sorted(f[:-2] for f in os.listdir(libs) if f.endswith(".j"))
    names = [n for n in names if n not in SKIP]
    res = {n: check(n) for n in names}
    base_path = os.path.join(root, "tools", "stylecheck-baseline.txt")
    if "--baseline" in sys.argv:
        with open(base_path, "w") as f:
            for n in names:
                for p in res[n]:
                    f.write("%s %s\n" % (n, p))
        print("baseline written: %d lines" % sum(len(v) for v in res.values()))
        return 0
    if "--check" in sys.argv:
        base = set(open(base_path).read().split("\n")) if os.path.exists(base_path) else set()
        bad = [(n, p) for n in names for p in res[n] if "%s %s" % (n, p) not in base]
        for n, p in bad:
            print("stylecheck: %s: %s (not in the baseline)" % (n, p))
        print("stylecheck: ok" if not bad else "stylecheck: %d new problem(s)" % len(bad))
        return 1 if bad else 0
    kinds = {}
    for n in names:
        print("%-12s %s" % (n, " ".join(res[n]) or "ok"))
        for p in res[n]:
            k = re.sub(r"\(.*\)", "", p)
            kinds[k] = kinds.get(k, 0) + 1
    print("\n%d libraries, %d without a problem" % (len(names), sum(1 for n in names if not res[n])))
    for k in sorted(kinds, key=lambda x: -kinds[x]):
        print("  %-26s %d" % (k, kinds[k]))
    return 0

sys.exit(main())
