#!/usr/bin/env python3
"""<logger> against Python: Logger::iso against datetime (UTC, leap days, 1969, 2100), and every line of Logger::format must be read back by an independent parser into the fields that were put in:
JSON lines by json.loads, logfmt lines by a small parser written here from the rules in the header of logger.j (quotes, \\" \\\\ \\n \\r \\t \\u00XX). Texts: empty, spaces, quotes, =, backslashes, control characters, Thai, emoji.
Run: python3 -I tests/logger_format_test.py   (the last line is PASS n/n)"""
import datetime, json, os, random, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="logfmt"); exe = os.path.join(tmp, "probe")
r = subprocess.run([jc, os.path.join(here, "logger_probe.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
rnd = random.Random(31)
texts = ["", "hello", "two words", 'say "hi"', "a=b", "back\\slash", "line\nbreak", "tab\there", "cr\rhere", "ctl\x01\x1f", "del\x7f", "สวัสดี", "emoji 😀", "x" * 300, "=", '"', "a b=c d", "café"]
cases = []
times = [0, 1, 999, 86399999, 86400000, 951782400000, 951868800000, 1709164800000, 1709251200000, 4102444800000, 4107542400000, 1766484930123, 1735689599999, 1735689600000, -1, -86400000, -31536000000, 253402300799999]
times += [rnd.randrange(-2 * 10**12, 5 * 10**12) for _ in range(120)]
for t in times:
    nk = rnd.randrange(0, 4)
    cases.append((t, rnd.randrange(0, 4), rnd.choice([0, 1]), rnd.choice(texts), rnd.choice(texts), [(rnd.choice(texts[1:]), rnd.choice(texts)) for _ in range(nk)]))
H = lambda s: s.encode().hex() or "."
path = os.path.join(tmp, "cases.txt")
open(path, "w").write("\n".join("%d %d %d %s %s %d %s" % (t, lv, js, H(nm), H(m), len(kv), " ".join(H(k) + " " + H(v) for k, v in kv)) for t, lv, js, nm, m, kv in cases) + "\n")
out = subprocess.run([exe, path], capture_output=True, text=True).stdout.strip().split("\n")
def parse_logfmt(line):
    i = 0; res = []
    while i < len(line):
        while i < len(line) and line[i] == " ": i += 1
        if i >= len(line): break
        j = line.index("=", i); key = line[i:j]; i = j + 1
        if key.startswith('"'): raise ValueError("quoted key")
        if i < len(line) and line[i] == '"':
            i += 1; v = []
            while line[i] != '"':
                if line[i] == "\\":
                    i += 1; c = line[i]
                    if c == "u":
                        v.append(chr(int(line[i + 1:i + 5], 16))); i += 4
                    else: v.append({"n": "\n", "r": "\r", "t": "\t", '"': '"', "\\": "\\"}[c])
                else: v.append(line[i])
                i += 1
            i += 1; val = "".join(v)
        else:
            j = line.find(" ", i); j = len(line) if j < 0 else j; val = line[i:j]; i = j
        res.append((key, val))
    return res
n = bad = 0
LV = ["debug", "info", "warn", "error"]
for (t, lv, js, nm, m, kv), o in zip(cases, out):
    iso, hx = o.split(" "); line = bytes.fromhex(hx).decode("utf-8", errors="surrogatepass")
    n += 1
    want = datetime.datetime.fromtimestamp(t / 1000, datetime.UTC).strftime("%Y-%m-%dT%H:%M:%S") + ".%03dZ" % (t % 1000) if -62135596800000 <= t <= 253402300799999 else None
    if want and iso != want: bad += 1; print("FAIL iso", t, iso, want)
    n += 1
    try:
        if js:
            d = json.loads(line); got = [(k, v) for k, v in d.items()]
            exp = [("ts", iso), ("level", LV[lv]), ("logger", nm), ("msg", m)] + [(k, v) for k, v in kv]
            # a repeated key keeps the last value in a dict: compare as dict
            ok = d == dict(exp)
        else:
            got = parse_logfmt(line)
            san = lambda k: "".join("_" if (c in " \"=\\" or ord(c) < 32 or ord(c) == 127) else c for c in k) or "_"
            exp = [("ts", iso), ("level", LV[lv]), ("logger", nm), ("msg", m)] + [(san(k), v) for k, v in kv]
            ok = got == exp
    except Exception as e:
        ok = False; got = repr(e)
    if not ok: bad += 1; print("FAIL line", "json" if js else "logfmt", repr(line)[:200], "want", repr((nm, m, kv))[:150])
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
