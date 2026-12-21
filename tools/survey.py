#!/usr/bin/env python3
# tools/survey.py [--compile COMPILER] -- reads every library of this repository (libs/*.j) and of the compiler (Library/*.j of ~/Jcmp) and writes a survey
# in Markdown to the standard output: what each one is (its own header), its version, size, the structs and the public static functions it really has, what
# it imports, whether it has an example, a test, a doc and a lesson, when it last changed, and (with --compile) whether it builds with the compiler now.
# Nothing is guessed: every cell comes from a file. Run from the root of the repository:  python3 tools/survey.py --compile jexcmp > jex_lib_survey.md
import os, re, subprocess, sys, glob, tempfile
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
args = sys.argv[1:]
compiler = args[args.index("--compile") + 1] if "--compile" in args else None
std_dir = os.environ.get("JEX_STD", os.path.expanduser("~/Jcmp/Library"))
def read(p):
    try: return open(p, errors="replace").read()
    except OSError: return ""
def header(src):
    first = src.split("\n", 1)[0]
    m = re.match(r"//\s*(\S+)\s+(\d+(?:\.\d+)*)\s*(?:--|-|:)?\s*(.*)", first)
    if m: return m.group(1), m.group(2), re.sub(r"\s*#import.*$|\s*\(license:.*\)\s*$", "", m.group(3)).strip()
    return "", "", first.lstrip("/ ").strip()
def api(src):
    structs = re.findall(r"^struct\s+([A-Za-z_][A-Za-z0-9_]*)", src, re.M)
    funcs = re.findall(r"^\s+static\s+[^\n(=]*?\b([A-Za-z_][A-Za-z0-9_]*)\s*\(", src, re.M)
    free = re.findall(r"^(?!struct|enum|//|#|\s)[A-Za-z_][A-Za-z0-9_<>\[\]^ ]*\s+([A-Za-z_][A-Za-z0-9_]*)\s*\([^;{]*\)\s*\{", src, re.M)
    return structs, funcs, free
def imports(src): return sorted(set(re.findall(r"^#import\s+<([A-Za-z0-9_/]+)>", src, re.M)) - {"stdlib"})
def last_change(path):
    try: return subprocess.run(["git", "log", "-1", "--format=%cs", "--", path], cwd=root, capture_output=True, text=True).stdout.strip()
    except OSError: return ""
def builds(name):
    if not compiler: return "-"
    d = tempfile.mkdtemp()
    open(d + "/t.jex", "w").write("#import <stdlib>\n#import <%s>\nfnv main() { }\n" % name)
    env = dict(os.environ, J2K_PATH=os.path.join(root, "libs"))
    r = subprocess.run([compiler, d + "/t.jex", "-o", d + "/t"], capture_output=True, text=True, env=env)
    w = len(re.findall(r"\d+:\d+: warning:", r.stderr)); e = len(re.findall(r"\d+:\d+: error:", r.stderr))
    if r.returncode != 0 or e:
        hdr = read(os.path.join(root, "libs", name + ".j"))[:900]
        if "#target" in hdr: return "needs a #target"
        if "libgame.so" in hdr or "-l -o" in hdr: return "needs the program that defines its functions"
        return "ERROR"
    return "ok, %d warning(s)" % w if w else "ok"
index = {}
for ln in read(os.path.join(root, "index.txt")).split("\n"):
    p = ln.split()
    if len(p) >= 4 and not ln.startswith("#"): index[p[0]] = p[1]
print("| Library | Ver | What it is (its own header) | Lines | Structs | Public functions | Imports | ex | test | doc | lesson | Changed | Builds |")
print("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
tot = 0
for f in sorted(glob.glob(os.path.join(root, "libs", "*.j"))):
    name = os.path.basename(f)[:-2]; src = read(f); n, ver, desc = header(src)
    structs, funcs, free = api(src)
    tests = glob.glob(os.path.join(root, "tests", name + "_*")) + glob.glob(os.path.join(root, "tests", name + ".*"))
    flag = "" if (ver == index.get(name, ver) and n in ("", name)) else " (index %s)" % index.get(name, "?")
    fshow = ", ".join(funcs[:5]) + (" +%d" % (len(funcs) - 5) if len(funcs) > 5 else "")
    if not funcs and free: fshow = ", ".join(free[:4]) + (" +%d (free functions)" % (len(free) - 4) if len(free) > 4 else " (free functions)")
    print("| %s | %s%s | %s | %d | %s | %s | %s | %s | %s | %s | %s | %s | %s |" % (name, ver or "?", flag, (desc or "-")[:90].replace("|", "/"), src.count("\n"),
        ", ".join(structs[:3]) or "-", fshow or "-", ", ".join(imports(src)) or "-",
        "y" if os.path.exists(os.path.join(root, "examples", name + ".jex")) else "-", "y" if tests else "-",
        "y" if os.path.exists(os.path.join(root, "docs", name + ".md")) else "-", "y" if os.path.exists(os.path.join(root, "lessons", name + ".md")) else "-",
        last_change("libs/%s.j" % name), builds(name)))
    tot += 1
print("\n%d libraries in `libs/`.\n" % tot)
print("## The libraries of the compiler (`Library/`, the standard library `std`)\n")
print("| Unit | Lines | Structs | Public static functions |")
print("|---|---|---|---|")
for f in sorted(glob.glob(os.path.join(std_dir, "*.j"))):
    src = read(f); structs, funcs, free = api(src)
    print("| %s | %d | %s | %d static, %d free |" % (os.path.basename(f)[:-2], src.count("\n"), ", ".join(structs[:8]) + (" +%d" % (len(structs) - 8) if len(structs) > 8 else ""), len(funcs), len(free)))
