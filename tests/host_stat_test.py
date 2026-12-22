#!/usr/bin/env python3
"""<host> against Python os.stat: a tree is made with Python (files of several sizes, modes, set times, a folder, links, a missing path), tests/host_probe.jex says what Host::info sees, and the kind,
size, permission bits, modification time and link state must be equal. Run: python3 -I tests/host_stat_test.py   (the last line is PASS n/n)"""
import os, subprocess, sys, tempfile, stat
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="hoststat")
exe = os.path.join(tmp, "probe")
r = subprocess.run([jc, os.path.join(here, "host_probe.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
n = bad = 0
def probe(path): return subprocess.run([exe, path], capture_output=True, text=True).stdout.strip()
def expect(path):
    try: s = os.stat(path)
    except OSError: return "error"
    k = "dir" if stat.S_ISDIR(s.st_mode) else "file" if stat.S_ISREG(s.st_mode) else "other"
    return "%s %d %d %d link=%s" % (k, s.st_size, stat.S_IMODE(s.st_mode), int(s.st_mtime), str(os.path.islink(path)).lower())
paths = []
for i, (size, mode, t) in enumerate([(0, 0o644, 1000000000), (1, 0o600, 1234567890), (4096, 0o755, 1500000000), (100000, 0o400, 1700000000), (7, 0o777, 946684800), (123456, 0o640, 1600000000)]):
    p = os.path.join(tmp, "f%d" % i)
    open(p, "wb").write(b"x" * size); os.chmod(p, mode); os.utime(p, (t, t)); paths.append(p)
d = os.path.join(tmp, "dir"); os.mkdir(d); os.chmod(d, 0o750); os.utime(d, (1400000000, 1400000000)); paths.append(d)
os.symlink(paths[1], os.path.join(tmp, "lnk")); paths.append(os.path.join(tmp, "lnk"))
os.symlink(d, os.path.join(tmp, "lnkdir")); paths.append(os.path.join(tmp, "lnkdir"))
os.symlink("nowhere", os.path.join(tmp, "dangling")); paths.append(os.path.join(tmp, "dangling"))
paths.append(os.path.join(tmp, "missing"))
paths.append("/")
for p in paths:
    n += 1; got = probe(p); want = expect(p)
    if p.endswith("lnkdir") or p.endswith("lnk") or p == "/": pass
    if got != want: bad += 1; print("FAIL", os.path.basename(p), "got", got, "want", want)
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
