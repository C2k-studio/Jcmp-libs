#!/usr/bin/env python3
"""<sqlite> stage 1 (the reader) against the real SQLite (Python's sqlite3 module, SQLite 3.x of this machine): databases made here with every shape that the format has -- empty tables, one row, thousands of rows over a tree of
several levels, texts and blobs from 1 byte to 3 MB (overflow chains), every width of integer and the negatives, floats (inf, -0.0, subnormals), NULLs, Unicode, a rowid alias column, columns with types and quoted names, tables that have
no rows after deletes (freelist pages), indexes / views / triggers in the schema, page sizes 512 .. 65536, UTF-16 files, several tables, a table made by VACUUM, AUTOINCREMENT -- are written by Python and read by the library; every row of every
table must be equal, value by value and type by type (a float by its 64 bits). Damaged files (cut short, bad magic, a page number outside the file, a changed page size) must give an error and not stop. Run: python3 -I tests/sqlite_test.py"""
import math, os, random, sqlite3, struct, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="sqlt"); exe = os.path.join(tmp, "probe")
r = subprocess.run([jc, os.path.join(here, "sqlite_probe.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
rnd = random.Random(14); H = lambda b: (b if isinstance(b, bytes) else b.encode()).hex() or "."
paths = []
def mk(name, setup, page=None, enc=None, vacuum=False):
    p = os.path.join(tmp, name + ".db"); con = sqlite3.connect(p)
    if page: con.execute("pragma page_size=%d" % page)
    if enc: con.execute("pragma encoding='%s'" % enc)
    setup(con); con.commit()
    if vacuum: con.execute("vacuum")
    con.close(); paths.append(p); return p
def s_empty(c): c.execute("create table t(a, b)")
def s_one(c): c.execute("create table t(a integer primary key, b text)"); c.execute("insert into t values(1,'x')")
def s_many(c):
    c.execute("create table t(id integer primary key, name text, score real, data blob)")
    c.executemany("insert into t values(?,?,?,?)", [(i, "name %d" % i, i / 7.0, bytes([i % 256]) * (i % 40)) for i in range(1, 6001)])
def s_ints(c):
    c.execute("create table t(a, b)")
    vals = [0, 1, -1, 127, 128, -128, -129, 32767, 32768, -32768, -32769, 8388607, 8388608, -8388608, -8388609, 2147483647, 2147483648, -2147483648, -2147483649, 140737488355327, 140737488355328, -140737488355328, -140737488355329, 9223372036854775807, -9223372036854775808]
    c.executemany("insert into t values(?,?)", [(v, -v if v > -9223372036854775808 else 0) for v in vals])
def s_floats(c):
    c.execute("create table t(a real, b)")
    vals = [0.0, -0.0, 1.5, -1.5, 3.141592653589793, 1e300, -1e300, 5e-324, 2.2250738585072014e-308, float("inf"), float("-inf"), 1e-10, 123456789.123456789]
    c.executemany("insert into t values(?,?)", [(v, v) for v in vals])
def s_text(c):
    c.execute("create table t(a text, b blob)")
    rows = [("", b""), ("a", b"\x00"), ("สวัสดี ครับ", bytes(range(256))), ("日本語 😀", b"\xff" * 5), ("x" * 10, b"y" * 10), ("é" * 100, os.urandom(50))]
    rows += [("t" * n, bytes([n % 251]) * n) for n in (500, 1000, 4000, 4060, 4061, 4096, 5000, 10000, 100000, 1000000)]
    c.executemany("insert into t values(?,?)", rows)
def s_big(c):
    c.execute("create table t(id integer primary key, b blob)"); c.execute("insert into t values(1, ?)", (os.urandom(3_000_000),)); c.execute("insert into t values(2, ?)", (os.urandom(70000),))
def s_nulls(c):
    c.execute("create table t(a, b, c, d)")
    c.executemany("insert into t values(?,?,?,?)", [(None, None, None, None), (1, None, "x", None), (None, 2.5, None, b"b")])
def s_multi(c):
    c.execute("create table a(x integer primary key, y)"); c.execute("create table b(\"weird name\" text, [other] int, `third` real)"); c.execute("create table c(p, q, primary key(p, q))")
    c.execute("create index ia on a(y)"); c.execute("create view v as select x from a"); c.execute("create trigger tr after insert on a begin select 1; end")
    c.executemany("insert into a values(?,?)", [(i * 3, "y%d" % i) for i in range(200)]); c.execute("insert into b values('w', 1, 2.5)"); c.executemany("insert into c values(?,?)", [(i, i * i) for i in range(50)])
def s_deleted(c):
    c.execute("create table t(id integer primary key, b text)"); c.executemany("insert into t values(?,?)", [(i, "row%d" % i * 20) for i in range(1, 3000)]); c.execute("delete from t where id % 3 != 0"); c.execute("create table u(a)"); c.execute("insert into u values(1)")
def s_autoinc(c):
    c.execute("create table t(id integer primary key autoincrement, v text)"); c.executemany("insert into t(v) values(?)", [("v%d" % i,) for i in range(100)]); c.execute("delete from t where id < 50")
def s_rowid_gaps(c):
    c.execute("create table t(a, b)"); c.executemany("insert into t(rowid, a, b) values(?,?,?)", [(r, r, str(r)) for r in (5, 1000, 70000, 2**31, 2**40, 2**62)])
def s_pk(c):
    c.execute("create table a(x integer, y text, primary key(x))"); c.executemany("insert into a values(?,?)", [(i * 2, "v%d" % i) for i in range(1, 30)])
    c.execute("create table b(x int, y text, primary key(x))"); c.executemany("insert into b values(?,?)", [(i, "w%d" % i) for i in range(1, 10)])
    c.execute("create table c(x integer primary key desc, y)"); c.executemany("insert into c values(?,?)", [(i, i) for i in range(1, 10)])
    c.execute("create table d(x integer, y integer, primary key(x, y))"); c.executemany("insert into d values(?,?)", [(i, i * 2) for i in range(1, 10)])
def s_uv(c): c.execute("pragma user_version=42"); c.execute("create table t(a)"); c.execute("insert into t values(1)")
def s_alias_text(c): c.execute("create table t(id integer primary key, name text, flag integer default 1)"); c.executemany("insert into t(name) values(?)", [("n%d" % i,) for i in range(20)]); c.execute("insert into t(id, name) values(-5, 'neg')")
mk("empty", s_empty); mk("one", s_one); mk("many", s_many); mk("ints", s_ints); mk("floats", s_floats); mk("text", s_text); mk("big", s_big); mk("nulls", s_nulls); mk("multi", s_multi); mk("deleted", s_deleted); mk("autoinc", s_autoinc); mk("gaps", s_rowid_gaps); mk("uv", s_uv); mk("pk", s_pk); mk("alias", s_alias_text)
for ps in (512, 1024, 8192, 32768, 65536): mk("many_%d" % ps, s_many, page=ps); mk("text_%d" % ps, s_text, page=ps)
mk("utf16le", s_text, enc="UTF-16le"); mk("utf16be", s_text, enc="UTF-16be"); mk("utf16_multi", s_multi, enc="UTF-16le")
mk("vacuumed", s_deleted, vacuum=True)
n_good = len(paths)
good = open(paths[0], "rb").read(); many = open(paths[2], "rb").read()
def bad(name, data): p = os.path.join(tmp, name + ".db"); open(p, "wb").write(data); paths.append(p)
bad("cut", many[:len(many) // 2]); bad("magic", b"SQLite format 4" + many[15:]); bad("pagesize", many[:16] + struct.pack(">H", 777) + many[18:]); bad("tiny", b"SQLite format 3\0"); bad("empty_file", b""); bad("zeros", b"\0" * 5000)
rootp = bytearray(many); rootp[4096] = 7; bad("bad_page_kind", bytes(rootp)); cp = bytearray(many); cp[4096 + 3:4096 + 5] = b"\xff\xff"; bad("too_many_cells", bytes(cp))
# the expected rows need the type of each value: text and blob are both bytes with text_factory=bytes, so ask typeof
def expected2(p, index):
    con = sqlite3.connect(p); con.text_factory = bytes      # SQLite hands over UTF-8 whatever the encoding of the file
    hdr = open(p, "rb").read(100); ps = struct.unpack(">H", hdr[16:18])[0]; ps = 65536 if ps == 1 else ps; enc = struct.unpack(">I", hdr[56:60])[0] or 1
    uv = struct.unpack(">I", hdr[60:64])[0]; uv -= 2**32 if uv >= 2**31 else 0
    out = ["DB %d ok=true page=%d pages=%d enc=%d uv=%d free=%d" % (index, ps, os.path.getsize(p) // ps, enc, uv, struct.unpack(">I", hdr[36:40])[0])]
    schema = con.execute("select type, name, sql from sqlite_master order by rowid").fetchall()
    for t, nm, sql in schema: out.append("S %s %s %s" % (t.decode(), H(nm), H(sql or b"")))
    for t, nm, sql in schema:
        if t != b"table" or nm.startswith(b"sqlite_"): continue
        q = nm.decode().replace('"', '""')
        cols = [r[1] for r in con.execute('pragma table_info("%s")' % q).fetchall()]
        sel = ", ".join('typeof("%s"), "%s"' % (c.decode().replace('"', '""'), c.decode().replace('"', '""')) for c in cols)
        rows = con.execute('select rowid, %s from "%s" order by rowid' % (sel, q)).fetchall()
        out.append("T %s cols=%s rows=%d err=" % (H(nm), ",".join(H(c) for c in cols), len(rows)))
        for row in rows:
            cells = []
            for i in range(0, len(row) - 1, 2):
                ty, v = row[1 + i].decode(), row[2 + i]
                if ty == "null": cells.append("n")
                elif ty == "integer": cells.append("i%d" % v)
                elif ty == "real": cells.append("f" + struct.pack(">d", v).hex())
                elif ty == "text": cells.append("t" + H(v))
                else: cells.append("b" + H(v))
            out.append("R %d %s" % (row[0], " ".join(cells)))
    return out
got = subprocess.run([exe] + paths, capture_output=True, text=True).stdout.split("\n")
blocks = []; cur = None
for l in got:
    if l.startswith("DB "): cur = [l]; blocks.append(cur)
    elif cur is not None and l: cur.append(l)
n = bad_n = 0
for i in range(n_good):
    want = expected2(paths[i], i); have = blocks[i]; n += 1
    # the schema line of an index / view / trigger and the sqlite_sequence table are compared too
    have = [l.replace("rows=", "rows=") for l in have]
    if have != want:
        bad_n += 1; k = next((j for j in range(min(len(have), len(want))) if have[j] != want[j]), min(len(have), len(want)))
        print("FAIL", os.path.basename(paths[i]), "line", k, "\n got ", (have[k] if k < len(have) else None) and have[k][:160], "\n want", (want[k] if k < len(want) else None) and want[k][:160])
for j in range(n_good, len(paths)):
    n += 1; b = blocks[j]
    # a damaged file must be refused at once (ok=false and a reason) or, when its schema page is whole, must report an error when a table is read: it must never stop the program or give wrong rows silently
    refused = "ok=false" in b[0] and len(b) > 1 and b[1].startswith("ERR ")
    reported = any(l.startswith("T ") and not l.rstrip().endswith("err=") for l in b)
    if not (refused or reported): bad_n += 1; print("FAIL a damaged file must give an error:", os.path.basename(paths[j]), b[:3])
n += 1
if len(blocks) != len(paths): bad_n += 1; print("FAIL not every file was reported:", len(blocks), len(paths))
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad_n, n) if not bad_n else "FAILED %d of %d" % (bad_n, n)); sys.exit(1 if bad_n else 0)
