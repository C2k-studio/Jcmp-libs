#!/usr/bin/env python3
"""<cookie>: dates against Python's email.utils (RFC 1123, RFC 850 and asctime forms, 500 random instants), Set-Cookie headers built here from known attributes and read back (the truth is what was put in), and what is refused.
The matching rules and the jar are in tests/cookie_test.jex (RFC 6265 examples). Run: python3 -I tests/cookie_test.py (the last line is PASS n/n)"""
import datetime, email.utils, os, random, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="ckt"); exe = os.path.join(tmp, "cases")
r = subprocess.run([jc, os.path.join(here, "cookie_cases.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
def run(mode, lines):
    p = os.path.join(tmp, "in"); open(p, "w").write("\n".join(lines) + "\n")
    return subprocess.run([exe, mode, p], capture_output=True, text=True, timeout=100).stdout.rstrip("\n").split("\n")
n = bad = 0
def check(what, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", what, str(extra)[:300])
rnd = random.Random(11)
dates = []; want = []
for i in range(500):
    t = rnd.randint(0, 4102444800)
    dt = datetime.datetime.fromtimestamp(t, datetime.timezone.utc)
    form = i % 3
    if form == 0: s = email.utils.format_datetime(dt, usegmt=True)
    elif form == 1: s = dt.strftime("%A, %d-%b-%y %H:%M:%S GMT") if dt.year < 2069 and dt.year >= 1970 else email.utils.format_datetime(dt, usegmt=True)
    else: s = dt.strftime("%a %b %e %H:%M:%S %Y")
    pd = email.utils.parsedate_to_datetime(s)
    if pd.tzinfo is None: pd = pd.replace(tzinfo=datetime.timezone.utc)   # asctime has no zone: GMT is meant
    got_py = pd.timestamp()
    dates.append(s); want.append(int(got_py) * 1000)
got = run("date", dates)
for s, w, g in zip(dates, want, got): check("date " + s, g == str(w), (g, w))
bad_dates = ["", "garbage", "Wed, 32 Oct 2015 07:28:00 GMT", "Wed, 21 Foo 2015 07:28:00 GMT", "Wed, 21 Oct 2015 25:28:00 GMT", "Wed, 21 Oct 1500 07:28:00 GMT", "Wed, 21 Oct 2015"]
for s, g in zip(bad_dates, run("date", ["x" + s] if False else bad_dates)): check("bad date %r" % s, g == "-1", g)
# Set-Cookie headers from known attributes
headers = []; truth = []
for i in range(200):
    name = rnd.choice(["id", "session", "a1", "x_y", "ก"]); value = rnd.choice(["abc", "", "a=b", "x/y+z", "1234567890", "ข"])
    attrs = []; t = dict(ok="true", name=name, value=value, domain="", path="", max_age="-1", expires="-1", secure="false", httponly="false", samesite="")
    if rnd.random() < 0.5: p = rnd.choice(["/", "/a", "/a/b"]); attrs.append(rnd.choice(["Path=", "path=", "PATH="]) + p); t["path"] = p
    if rnd.random() < 0.5: d = rnd.choice(["example.org", ".example.org", "Sub.Example.ORG"]); attrs.append("Domain=" + d); t["domain"] = d.lower()
    if rnd.random() < 0.5: m = rnd.choice([0, 1, 3600, 86400 * 365]); attrs.append("Max-Age=%d" % m); t["max_age"] = str(m)
    if t["max_age"] == "-1" and rnd.random() < 0.3: attrs.append("Max-Age=-5"); t["max_age"] = "-5"
    if rnd.random() < 0.4: e = rnd.randint(0, 2000000000); attrs.append("Expires=" + email.utils.format_datetime(datetime.datetime.fromtimestamp(e, datetime.timezone.utc), usegmt=True)); t["expires"] = str(e * 1000)
    if rnd.random() < 0.5: attrs.append(rnd.choice(["Secure", "secure"])); t["secure"] = "true"
    if rnd.random() < 0.5: attrs.append(rnd.choice(["HttpOnly", "httponly"])); t["httponly"] = "true"
    if rnd.random() < 0.5: s = rnd.choice(["Lax", "Strict", "None", "lax"]); attrs.append("SameSite=" + s); t["samesite"] = s.capitalize()
    rnd.shuffle(attrs)
    headers.append(name + "=" + value + "".join(rnd.choice(["; ", ";", " ; "]) + a for a in attrs)); truth.append(t)
for h, t, g in zip(headers, truth, run("set", headers)):
    f = g.split("|")
    # a value with "=" inside: the first "=" splits the name
    ok = len(f) == 10 and f[0] == t["ok"] and f[1] == t["name"] and f[2] == t["value"] and f[3] == t["domain"] and f[4] == t["path"] and f[5] == t["max_age"] and f[6] == t["expires"] and f[7] == t["secure"] and f[8] == t["httponly"] and f[9] == t["samesite"]
    check("set " + h, ok, (g, t))
for h in ["", "novalue", "=x", ";a=b", "a=b; Max-Age=abc; Expires=junk; Foo=bar; SameSite=weird"]:
    g = run("set", [h])[0] if h else None
    if h == "": continue
    f = g.split("|")
    if h in ("novalue", "=x", ";a=b"): check("refused %r" % h, f[0] == "false", g)
    else: check("junk attributes are ignored", f[0] == "true" and f[5] == "-1" and f[6] == "-1" and f[9] == "", g)
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
