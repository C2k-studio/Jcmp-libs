#!/usr/bin/env python3
"""<multipart>: the parser against bodies built here from known parts (the truth is what was put in: names, file names, types and exact bytes, random binary data that contains near-misses of the boundary, CRLF, empty data), against the layouts of
browsers (a preamble, an epilogue, spaces after a boundary, a part with no header, folded headers, filename*=UTF-8'', quotes with backslashes), and the builder against Python's email parser. Run: python3 -I tests/multipart_test.py (the last line is PASS n/n)"""
import os, random, subprocess, sys, tempfile
from email import policy
from email.parser import BytesParser
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="mpt"); exe = os.path.join(tmp, "cases")
r = subprocess.run([jc, os.path.join(here, "multipart_cases.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
n = bad = 0
def check(what, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", what, str(extra)[:300])
def parse(ct, body):
    open(os.path.join(tmp, "ct"), "wb").write(ct.encode()); open(os.path.join(tmp, "body"), "wb").write(body)
    out = subprocess.run([exe, "parse", os.path.join(tmp, "ct"), os.path.join(tmp, "body")], capture_output=True, timeout=60).stdout.decode()
    if out.startswith("ERROR"): return out.strip()
    return [tuple(l.split("|")) for l in out.split("\n") if l]
def expect(parts):  # parts: (name, filename, ctype, data)
    return [(nm, fn, ct, d.hex()) for nm, fn, ct, d in parts]
rnd = random.Random(7)
def build(parts, b, preamble=b"", epilogue=b"", after=b""):
    out = preamble
    for nm, fn, ct, d in parts:
        out += b"--" + b + after + b"\r\n"
        disp = 'form-data; name="%s"' % nm + ('; filename="%s"' % fn if fn else "")
        out += b"Content-Disposition: " + disp.encode() + b"\r\n" + (b"Content-Type: " + ct.encode() + b"\r\n" if fn or ct != "text/plain" else b"") + b"\r\n" + d + b"\r\n"
    return out + b"--" + b + b"--" + epilogue
# 1. random truths
for i in range(120):
    b = b"----Boundary" + str(i).encode() + b"x"
    parts = []
    for j in range(rnd.randint(0, 5)):
        data = bytes(rnd.randint(0, 255) for _ in range(rnd.choice([0, 1, 5, 40, 300])))
        for junk in (b"\r\n--" + b[:-1], b"--" + b, b"\r\n--", b"\r", b"\n", b"\r\n\r\n"):
            if rnd.random() < 0.4: k = rnd.randint(0, len(data)); data = data[:k] + junk + data[k:]
        while b"\r\n--" + b in b"\r\n" + data: data = (b"\r\n" + data).replace(b"\r\n--" + b, b"\r\n-")[2:]   # the blank line before the data counts as a line break
        nm = rnd.choice(["a", "title", "ก", "x y", "f_1"]); fn = rnd.choice(["", "", "p.png", "ข.txt", "a b.bin"]); ct = "image/png" if fn else "text/plain"
        parts.append((nm, fn, ct, data))
    body = build(parts, b, rnd.choice([b"", b"preamble\r\n"]), rnd.choice([b"", b"\r\nepilogue"]), rnd.choice([b"", b"  ", b"\t"]))
    got = parse("multipart/form-data; boundary=" + b.decode(), body)
    check("random %d" % i, got == expect(parts), (got, expect(parts)) if got != expect(parts) else "")
# 2. layouts
b = b"AaB03x"
sample = b'--AaB03x\r\nContent-Disposition: form-data; name="a"\r\n\r\nvalue\r\n--AaB03x--\r\n'
check("a simple field", parse('multipart/form-data; boundary=AaB03x', sample) == [("a", "", "text/plain", b"value".hex())])
check("boundary in quotes, other case of the word", parse('Multipart/Form-Data; Boundary="AaB03x"', sample) == [("a", "", "text/plain", b"value".hex())])
check("a part with no header at all", parse("multipart/form-data; boundary=B", b"--B\r\n\r\nraw\r\n--B--") == [("", "", "text/plain", b"raw".hex())])
check("an empty part", parse("multipart/form-data; boundary=B", b'--B\r\nContent-Disposition: form-data; name="e"\r\n\r\n\r\n--B--') == [("e", "", "text/plain", "")])
check("folded Content-Disposition", parse("multipart/form-data; boundary=B", b'--B\r\nContent-Disposition: form-data;\r\n name="folded"; filename="f.txt"\r\n\r\nZ\r\n--B--') == [("folded", "f.txt", "text/plain", b"Z".hex())])
check("filename*= (RFC 5987)", parse("multipart/form-data; boundary=B", b"--B\r\nContent-Disposition: form-data; name=\"f\"; filename*=UTF-8''%E0%B8%81.txt\r\n\r\nZ\r\n--B--")[0][1].encode("latin1", "replace") != b"" and parse("multipart/form-data; boundary=B", b"--B\r\nContent-Disposition: form-data; name=\"f\"; filename*=UTF-8''%E0%B8%81.txt\r\n\r\nZ\r\n--B--")[0][1] == "ก.txt")
check("a quote with a backslash in a name", parse("multipart/form-data; boundary=B", b'--B\r\nContent-Disposition: form-data; name="a\\"b"\r\n\r\nZ\r\n--B--')[0][0] == 'a"b')
check("a part type is read", parse("multipart/form-data; boundary=B", b'--B\r\nContent-Disposition: form-data; name="a"\r\nContent-Type: application/json\r\n\r\n{}\r\n--B--')[0][2] == "application/json")
check("no multipart type", isinstance(parse("text/plain", b"x"), str))
check("no boundary", isinstance(parse("multipart/form-data", b"x"), str))
check("no first boundary", isinstance(parse("multipart/form-data; boundary=B", b"nothing here"), str))
check("no closing boundary", isinstance(parse("multipart/form-data; boundary=B", b'--B\r\nContent-Disposition: form-data; name="a"\r\n\r\nvalue'), str))
check("a header that never ends", isinstance(parse("multipart/form-data; boundary=B", b'--B\r\nContent-Disposition: form-data; name="a"'), str))
check("only the closing boundary: no parts", parse("multipart/form-data; boundary=B", b"--B--\r\n") == [])
# 3. our builder, read by Python's email parser
for k in range(20):
    parts = [("title", "", "", bytes(rnd.randint(32, 126) for _ in range(rnd.randint(0, 20)))), ("pic", "a.bin", "application/octet-stream", bytes(rnd.randint(0, 255) for _ in range(rnd.randint(0, 200))))]
    spec = "\n".join(("f|%s|%s" % (nm, d.hex())) if not fn else ("u|%s|%s|%s|%s" % (nm, fn, ct, d.hex())) for nm, fn, ct, d in parts)
    open(os.path.join(tmp, "spec"), "w").write(spec)
    out = subprocess.run([exe, "build", os.path.join(tmp, "spec")], capture_output=True, timeout=60).stdout.decode().split("\n")
    ct = out[0][3:]; body = bytes.fromhex(out[1][5:])
    msg = BytesParser(policy=policy.HTTP).parsebytes(b"Content-Type: " + ct.encode() + b"\r\n\r\n" + body)
    got = [(p.get_param("name", header="content-disposition"), p.get_filename() or "", p.get_payload(decode=True)) for p in msg.iter_parts()]
    check("builder %d read by Python" % k, got == [(nm, fn, d) for nm, fn, ct2, d in parts], got)
    check("and by us", parse(ct, body) == [(nm, fn, ct2 or "text/plain", d.hex()) for nm, fn, ct2, d in parts])
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
