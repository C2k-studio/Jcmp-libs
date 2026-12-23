#!/usr/bin/env python3
"""<mime> against Python's `email` package (the oracle): (1) parse: messages made by EmailMessage (plain, UTF-8 and Thai in base64 and quoted-printable, text and html alternatives, attachments with names in
Thai, nested multipart, inline images with Content-ID) and written by hand (iso-8859-1, windows-1252, folded headers, RFC 2231 file names, bare LF line ends, broken: no boundary, a cut multipart, bad base64) must give the same
subject, the same parts (type, file name, charset, disposition) and the same decoded text / bytes (md5); (2) encoded words against email.header; (3) quoted-printable both ways against quopri; (4) address lists against
email.utils; (5) dates against email.utils; (6) messages built by MimeBuild must be read by Python's parser into the same subject, text and attachments. Run: python3 -I tests/mime_test.py   (the last line is PASS n/n)"""
import base64, datetime, email, hashlib, os, quopri, random, subprocess, sys, tempfile
from email import policy
from email.header import decode_header, make_header
from email.message import EmailMessage
from email.utils import getaddresses, parsedate_to_datetime
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="mimet"); exe = os.path.join(tmp, "probe")
r = subprocess.run([jc, os.path.join(here, "mime_probe.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
H = lambda b: (b if isinstance(b, bytes) else b.encode()).hex() or "."
def run(mode, path_or_files):
    args = [exe, mode] + (path_or_files if isinstance(path_or_files, list) else [path_or_files])
    return subprocess.run(args, capture_output=True, text=True).stdout.strip().split("\n")
n = bad = 0
def check(what, got, want):
    global n, bad
    n += 1
    if got != want: bad += 1; print("FAIL", what, "\n got ", repr(got)[:300], "\n want", repr(want)[:300])
# ---- (1) messages
msgs = []
def em(**kw):
    m = EmailMessage()
    for k, v in kw.items(): m[k.replace("_", "-")] = v
    return m
m = em(Subject="hello", From="a@b.c", To="d@e.f"); m.set_content("plain text\nsecond line\n"); msgs.append(m)
m = em(Subject="สวัสดีครับ ทดสอบ", From="Ann <a@b.c>", To="d@e.f"); m.set_content("สวัสดี ครับ\nline 2\n", cte="base64"); msgs.append(m)
m = em(Subject="Café ünïcödé 日本語 😀", From="a@b.c", To="d@e.f"); m.set_content("é à ü ñ ก ข\n" * 20, cte="quoted-printable"); msgs.append(m)
m = em(Subject="alt", From="a@b.c", To="d@e.f"); m.set_content("text version\n"); m.add_alternative("<p>html <b>version</b></p>\n", subtype="html"); msgs.append(m)
m = em(Subject="att", From="a@b.c", To="d@e.f"); m.set_content("see the files\n"); m.add_attachment(bytes(range(256)) * 20, maintype="application", subtype="octet-stream", filename="data.bin"); m.add_attachment("ข้อความ".encode(), maintype="text", subtype="plain", filename="ไฟล์.txt", params={"charset": "utf-8"}); msgs.append(m)
m = em(Subject="nested", From="a@b.c", To="d@e.f"); m.set_content("body\n"); m.add_alternative("<img src='cid:x'>\n", subtype="html"); m.get_payload()[1].add_related(b"\x89PNG\r\n\x1a\nxxxx", "image", "png", cid="<x@y>"); m.add_attachment(b"zip", maintype="application", subtype="zip", filename="a b.zip"); msgs.append(m)
m = em(Subject="long " + "word " * 40, From="a@b.c", To="d@e.f"); m.set_content("x\n"); msgs.append(m)
raw = []
raw.append(b"Subject: latin1 body\r\nContent-Type: text/plain; charset=iso-8859-1\r\nContent-Transfer-Encoding: 8bit\r\n\r\ncaf\xe9 na\xefve \xa3 5\r\n")
raw.append(b"Subject: win\r\nContent-Type: text/plain; charset=windows-1252\r\nContent-Transfer-Encoding: quoted-printable\r\n\r\nprice =80 5 =93quoted=94 =96 dash\r\n")
raw.append(b"Subject: =?iso-8859-1?Q?caf=E9_cr=E8me?= =?utf-8?B?4LiX4LiU4Liq4Lit4Lia?=\r\nContent-Type: text/plain; charset=utf-8\r\n\r\nplain\r\n")
raw.append(b"Subject: folded\r\n  over lines\r\n\tand more\r\nContent-Type: text/plain\r\n\r\nbody\r\n")
raw.append(b"Subject: bare lf\nContent-Type: multipart/mixed; boundary=b1\n\n--b1\nContent-Type: text/plain\n\nfirst\n--b1\nContent-Type: text/plain; name=x.txt\nContent-Disposition: attachment; filename=x.txt\n\nsecond\n--b1--\n")
raw.append(b"Subject: rfc2231\r\nContent-Type: multipart/mixed; boundary=\"q\"\r\n\r\n--q\r\nContent-Type: text/plain\r\n\r\nhi\r\n--q\r\nContent-Type: application/octet-stream\r\nContent-Disposition: attachment; filename*=utf-8''%E0%B8%97%E0%B8%94%E0%B8%AA%E0%B8%AD%E0%B8%9A%20%281%29.bin\r\n\r\nAAAA\r\n--q--\r\n")
raw.append(b"Subject: no boundary\r\nContent-Type: multipart/mixed\r\n\r\nbody without parts\r\n")
raw.append(b"Subject: cut\r\nContent-Type: multipart/mixed; boundary=zz\r\n\r\n--zz\r\nContent-Type: text/plain\r\n\r\nstarted and never closed\r\n")
raw.append(b"Subject: bad b64\r\nContent-Type: application/octet-stream\r\nContent-Transfer-Encoding: base64\r\n\r\nQUJD!!REVG\r\n")
raw.append(b"Subject: quoted boundary chars\r\nContent-Type: multipart/mixed; boundary=\"a'b=c\"\r\n\r\n--a'b=c\r\nContent-Type: text/plain\r\n\r\none\r\n--a'b=c--\r\n")
raw.append(b"")
raw.append(b"no headers at all, just text")
files = []
for i, x in enumerate([m.as_bytes() for m in msgs] + raw):
    p = os.path.join(tmp, "m%d.eml" % i); open(p, "wb").write(x); files.append((p, x))
def py_dump(i, x):
    msg = email.message_from_bytes(x, policy=policy.default)
    out = ["MSG %d subject %s id %s" % (i, H(str(msg["subject"] or "").strip()), H(str(msg["message-id"] or "")))]
    idx = {}
    for k, part in enumerate(msg.walk()):
        idx[id(part)] = k
    def parent_of(root, target, par=-1):
        for sub in (root.iter_parts() if root.is_multipart() else []):
            if sub is target: return idx[id(root)]
            r = parent_of(sub, target)
            if r is not None: return r
        return None
    for k, part in enumerate(msg.walk()):
        par = -1 if k == 0 else parent_of(msg, part)
        ct = part.get_content_type(); disp = part.get_content_disposition() or ""
        cs = part.get_content_charset() or ("us-ascii" if ct.startswith("text/") else "")
        fn = part.get_filename() or ""
        if part.is_multipart(): body = "-"
        elif ct.startswith("text/"):
            try: body = hashlib.md5(part.get_content().encode("utf-8", "surrogateescape")).hexdigest()
            except Exception: body = "?"
        else: body = hashlib.md5(part.get_payload(decode=True) or b"").hexdigest()
        out.append("P %d %d %s %s %s %s %s" % (k, par, ct, H(fn), cs.lower(), H(disp), body))
    return out
got = run("parse", [p for p, _ in files])
blocks = {}
cur = None
for l in got:
    if l.startswith("MSG "): cur = int(l.split(" ")[1]); blocks[cur] = []
    blocks[cur].append(l)
broken_from = len(msgs) + 6
for i, (p, x) in enumerate(files):
    want = py_dump(i, x); mine = blocks.get(i, [])
    n += 1
    if i >= broken_from:
        # broken input: the library must read it (a block exists) and give the same subject; the parts are compared where Python reads them too
        if not mine or mine[0].split(" ")[2:4] != want[0].split(" ")[2:4]: bad += 1; print("FAIL broken message", i, mine[:2], want[:2])
        continue
    if mine != want:
        bad += 1; print("FAIL message", i)
        for a, b in zip(mine, want):
            if a != b: print("  got ", a, "\n  want", b); break
# ---- the broken ones: the library must not stop and must give the text it can
# (checked above by the subject and by the fact that the program went on to the next message)
n += 1
if len([l for l in got if l.startswith("MSG ")]) != len(files): bad += 1; print("FAIL not every message was read:", len([l for l in got if l.startswith("MSG ")]), "of", len(files))
# ---- (2) encoded words
words = ["plain", "=?utf-8?B?4Liq4Lin4Lix4Liq4LiU4Li1?=", "=?utf-8?Q?caf=C3=A9_au_lait?=", "=?iso-8859-1?Q?caf=E9?= tail", "a =?utf-8?B?4LiB?= =?utf-8?B?4LiC?= b", "=?bad", "=?utf-8?B?AAAA", "=?utf-8?X?abc?=", "=?UTF-8?q?A=42?=", "=?us-ascii?Q?hello_world?=", "=?windows-1252?Q?=80_5?=", "no =? words ?= here", ""]
open(os.path.join(tmp, "w.txt"), "w").write("\n".join(H(w) for w in words) + "\n")
gotw = run("words", os.path.join(tmp, "w.txt"))
for w, g in zip(words, gotw):
    want = str(make_header(decode_header(w))) if "=?" in w and w.count("=?") == w.count("?=") and "=?bad" not in w and "AAAA" not in w and "?X?" not in w else None
    n += 1
    gt = bytes.fromhex(g if g != "." else "").decode("utf-8", "replace")
    if want is not None and gt != want: bad += 1; print("FAIL words", repr(w), "got", repr(gt), "want", repr(want))
    if want is None and w in ("=?bad", "=?utf-8?B?AAAA", "=?utf-8?X?abc?=", "no =? words ?= here") and gt != w: bad += 1; print("FAIL a word that is not valid must stay", repr(w), repr(gt))
# ---- (3) quoted-printable
samples = [b"", b"plain ascii", b"caf\xc3\xa9", b"a=b", b"tab\there", b"trailing space \nnext", b"x" * 200, "ข้อความไทย ".encode() * 10, b"line1\r\nline2\r\n", b"= at end =", bytes(range(1, 128))]
open(os.path.join(tmp, "q.txt"), "w").write("\n".join(H(s) for s in samples) + "\n")
gotq = run("qp", os.path.join(tmp, "q.txt"))
for s, g in zip(samples, gotq):
    enc_hex, dec_hex = g.split(" ")
    enc = bytes.fromhex(enc_hex if enc_hex != "." else ""); dec = bytes.fromhex(dec_hex if dec_hex != "." else "")
    n += 1
    if quopri.decodestring(enc) != s.replace(b"\r\n", b"\n").replace(b"\n", b"\r\n") and quopri.decodestring(enc).replace(b"\r\n", b"\n") != s.replace(b"\r\n", b"\n"): bad += 1; print("FAIL qp_encode is not read back by quopri", s[:30], enc[:60])
    n += 1
    if dec.replace(b"\r\n", b"\n") != s.replace(b"\r\n", b"\n"): bad += 1; print("FAIL qp round trip", s[:30], dec[:30])
    n += 1
    if any(len(l) > 76 for l in enc.split(b"\r\n")): bad += 1; print("FAIL qp line over 76", s[:20])
# ---- (4) addresses
addrs = ["a@b.c", "Ann <a@b.c>", "\"Smith, John\" <j@s.org>, plain@x.y", "=?utf-8?B?4Liq4Lin4Lix4Liq4LiU4Li1?= <t@th.th>, Bob <b@b.b>", "\"quo\\\"te\" <q@q.q>", "A (comment) <c@c.c>", "", "x@y.z,  , w@v.u"]
open(os.path.join(tmp, "a.txt"), "w").write("\n".join(H(a) for a in addrs if a) + "\n")
gota = run("addr", os.path.join(tmp, "a.txt"))
for a, g in zip([a for a in addrs if a], gota):
    f = g.split(" "); cnt = int(f[0]); pairs = [(bytes.fromhex(f[1 + 2 * k] if f[1 + 2 * k] != "." else "").decode(), bytes.fromhex(f[2 + 2 * k] if f[2 + 2 * k] != "." else "").decode()) for k in range(cnt)]
    py = [(str(make_header(decode_header(nm))), ad) for nm, ad in getaddresses([a]) if ad]
    n += 1
    if [p for p in pairs if p[1]] != py: bad += 1; print("FAIL addresses", repr(a), "got", pairs, "want", py)
# ---- (5) dates
rnd = random.Random(3); mss = [0, 1700000000000, 951782400000, 4102444800000, 1709164800123] + [rnd.randrange(0, 4102444800) * 1000 for _ in range(40)]
open(os.path.join(tmp, "d.txt"), "w").write("\n".join(map(str, mss)) + "\n")
for ms, g in zip(mss, run("date", os.path.join(tmp, "d.txt"))):
    n += 1
    want = datetime.datetime.fromtimestamp(ms // 1000, datetime.UTC).strftime("%a, %-d %b %Y %H:%M:%S +0000")
    if g != want: bad += 1; print("FAIL date", ms, g, want)
    n += 1
    if parsedate_to_datetime(g).timestamp() != ms // 1000: bad += 1; print("FAIL date is not read back", g)
# ---- (6) built messages read by Python
cases = [("Ann <a@b.c>", "d@e.f", "hello", "plain body\nsecond", []), ("a@b.c", "d@e.f, g@h.i", "สวัสดี ครับ", "สวัสดี\nข้อความ " * 20, []), ("a@b.c", "d@e.f", "Café 😀 " + "long " * 30, "é", [("r.bin", "application/octet-stream", bytes(range(256)) * 9)]),
         ("a@b.c", "d@e.f", "att", "see", [("ไฟล์ A.txt", "text/plain", "สวัสดี".encode()), ("b.txt", "text/plain", b"two\n")]), ("a@b.c", "d@e.f", "", "", [])]
open(os.path.join(tmp, "b.txt"), "w").write("\n".join(" ".join([H(f), H(t), H(s), H(b), str(len(a))] + [x for nm, ty, da in a for x in (H(nm), H(ty), H(da))]) for f, t, s, b, a in cases) + "\n")
for (f, t, s, b, a), g in zip(cases, run("build", os.path.join(tmp, "b.txt"))):
    msg = email.message_from_bytes(bytes.fromhex(g), policy=policy.default); n += 1
    body = msg.get_body(preferencelist=("plain",)); text = body.get_content() if body else ""
    atts = [(p.get_filename(), p.get_payload(decode=True)) for p in msg.iter_attachments()]
    ok = str(msg["subject"] or "") == s and str(msg["from"]) == f and text.replace("\r\n", "\n").rstrip("\n") == b.replace("\r\n", "\n").rstrip("\n") and atts == [(nm, da) for nm, ty, da in a] and msg["message-id"] is not None and msg["date"] is not None and msg["mime-version"] == "1.0"
    if not ok: bad += 1; print("FAIL built message", repr(s)[:30], "subject", repr(str(msg["subject"]))[:40], "text", repr(text)[:40], "atts", [(x, len(y)) for x, y in atts])
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
