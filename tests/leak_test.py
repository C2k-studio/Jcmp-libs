#!/usr/bin/env python3
"""The examples of the libraries in CLEAN are built with `jexcmp -d` and run: the report "memory blocks never freed" must not appear (LB-4, Q3 of reports/FOR-A.md: a struct that holds a String or an
array has a free(self)). A library is added to CLEAN in the commit that fixes its leak, so the test fails first. Run: python3 -I tests/leak_test.py   (the last line is PASS n/n)"""
import os, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
CLEAN = """shlex textwrap vision camera metrics dataset kmeans collide difflib bpe atomicx threadpool slab fuzzy graph host process app mathx syncx logger errctx config checksum
bigint cpuinfo savedata wav sysinfo oauth pop3 cbor msgpack xml multipart cookie spritebatch fdt""".split()
tmp = tempfile.mkdtemp(prefix="leaks"); n = bad = 0
for name in CLEAN:
    ex = os.path.join(root, "examples", name + ".jex")
    if not os.path.exists(ex): continue
    n += 1
    exe = os.path.join(tmp, name)
    r = subprocess.run([jc, "-d", ex, "-o", exe], env=env, capture_output=True, text=True, cwd=root)
    if r.returncode: bad += 1; print("FAIL", name, "does not build:", r.stdout.strip()[:120]); continue
    try: o = subprocess.run([exe], capture_output=True, text=True, timeout=30, stdin=subprocess.DEVNULL, cwd=root)
    except subprocess.TimeoutExpired: bad += 1; print("FAIL", name, "timeout"); continue
    text = o.stdout + o.stderr
    if "never freed" in text:
        bad += 1; print("FAIL", name, [l for l in text.splitlines() if "never freed" in l or "leak:" in l][:3])
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
