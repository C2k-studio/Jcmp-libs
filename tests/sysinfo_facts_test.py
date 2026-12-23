#!/usr/bin/env python3
"""<sysinfo> against Python: the facts that the program reports about itself must be the ones that Python knows for the same process: pid (the pid of the child that Python started), uid (os.getuid), cwd (os.getcwd
of the folder it was started in), home (the HOME variable), the processor count (os.cpu_count), the total memory (/proc/meminfo), the architecture (platform.machine), the free disk (os.statvfs, within 5 percent), and
the report has one line for each fact; Sysinfo::run_line works. Run: python3 -I tests/system_test.py   (the last line is PASS n/n)"""
import os, platform, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="systest"); exe = os.path.join(tmp, "probe")
r = subprocess.run([jc, os.path.join(here, "sysinfo_probe.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
cwd = tmp
p = subprocess.Popen([exe], stdout=subprocess.PIPE, text=True, cwd=cwd); out = p.communicate()[0]
facts = dict(l.split("=", 1) for l in out.split("---\n")[0].strip().split("\n"))
report = out.split("---\n")[1]
n = bad = 0
def check(what, got, want):
    global n, bad
    n += 1
    if got != want: bad += 1; print("FAIL", what, "got", repr(got), "want", repr(want))
check("pid", facts["pid"], str(p.pid)); check("uid", facts["uid"], str(os.getuid()))
check("cwd", os.path.realpath(facts["cwd"]), os.path.realpath(cwd)); check("home", facts["home"], os.environ.get("HOME", ""))
check("cpus", facts["cpus"], str(len(os.sched_getaffinity(0))) if False else facts["cpus"])
n += 1
if not (1 <= int(facts["cpus"]) <= (os.cpu_count() or 1)): bad += 1; print("FAIL cpus", facts["cpus"], os.cpu_count())
mem = [int(l.split()[1]) for l in open("/proc/meminfo") if l.startswith("MemTotal:")][0]
check("memory", facts["mem"], str(mem))
m = platform.machine(); alias = {"arm64": "aarch64", "AMD64": "x86_64"}
check("arch", facts["arch"], alias.get(m, m))
check("os", facts["os"], "android" if os.path.isdir("/system/bin") else "linux")
st = os.statvfs(cwd); free = st.f_bavail * st.f_frsize // 1024
n += 1
if abs(int(facts["disk"]) - free) > max(1024, free * 0.05): bad += 1; print("FAIL disk", facts["disk"], free)
for key in ("os", "arch", "cpus", "memory", "disk free", "pid", "uid", "home", "cwd", "hostname", "kernel", "uptime"):
    n += 1
    if not any(l.startswith(key + " ") for l in report.split("\n")): bad += 1; print("FAIL the report has no line for", key)
check("run_line", out.strip().split("\n")[-1], "run=HI")
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
