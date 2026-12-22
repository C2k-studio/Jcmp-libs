#!/usr/bin/env python3
"""load_env of <config> with real environment variables: JEXCFG_A_B changes a.b, JEXCFG_C_D changes c-d, a variable that is set but empty counts as set, a variable for a name that has no default is not read,
a lower-case variable name is not read, other variables are not touched. Run: python3 -I tests/config_env_test.py   (the last line is PASS n/n)"""
import os, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env0 = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="cfgenv"); exe = os.path.join(tmp, "probe")
r = subprocess.run([jc, os.path.join(here, "config_probe.jex"), "-o", exe], env=env0, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
def run(extra):
    e = {k: v for k, v in os.environ.items() if not k.startswith("JEXCFG")}; e.update(extra)
    return subprocess.run([exe], env=e, capture_output=True, text=True).stdout
n = bad = 0
def check(what, got, want):
    global n, bad
    n += 1
    if got != want: bad += 1; print("FAIL", what, "\n got ", repr(got), "\n want", repr(want))
base = "a.b = d1  (default)\nc-d = d2  (default)\nplain = d3  (default)\nempty = d4  (default)\n"
check("no variable", run({}), base)
check("a.b from JEXCFG_A_B", run({"JEXCFG_A_B": "x1"}), base.replace("a.b = d1  (default)", "a.b = x1  (env)"))
check("c-d from JEXCFG_C_D (a dash becomes _)", run({"JEXCFG_C_D": "x2"}), base.replace("c-d = d2  (default)", "c-d = x2  (env)"))
check("an empty value counts as set", run({"JEXCFG_EMPTY": ""}), base.replace("empty = d4  (default)", "empty =   (env)"))
check("a name with no default is not read", run({"JEXCFG_OTHER": "z"}), base)
check("lower-case variable names are not read", run({"jexcfg_plain": "z"}), base)
check("another prefix is not read", run({"OTHER_PLAIN": "z"}), base)
check("a value with spaces and an = comes whole", run({"JEXCFG_PLAIN": "a b=c  d"}), base.replace("plain = d3  (default)", "plain = a b=c  d  (env)"))
check("all four", run({"JEXCFG_A_B": "1", "JEXCFG_C_D": "2", "JEXCFG_PLAIN": "3", "JEXCFG_EMPTY": "4"}), "a.b = 1  (env)\nc-d = 2  (env)\nplain = 3  (env)\nempty = 4  (env)\n")
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
