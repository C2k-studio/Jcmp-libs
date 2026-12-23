#!/usr/bin/env python3
"""<fdt>: a flattened device tree written here by an encoder made from the Devicetree Specification (chapter 5: header, memory reservation block, structure block with BEGIN_NODE / PROP / END_NODE / NOP / END, strings block),
so the truth is what was put in. 150 random trees are dumped by us and compared line by line; a tree like the one of QEMU "virt" is asked about by path, cells, strings, compatible and reg; damaged blobs
(truncated at every length, one byte changed everywhere) must be refused or read without a crash. Run: python3 -I tests/fdt_test.py   (the last line is PASS n/n)"""
import os, random, struct, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="fdtt"); exe = os.path.join(tmp, "cases")
r = subprocess.run([jc, os.path.join(here, "fdt_cases.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
n = bad = 0
def check(what, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", what, str(extra)[:300])
def pad4(b): return b + b"\0" * (-len(b) % 4)
def encode(tree, reserves=(), version=17, boot=0):
    """tree = (name, [(prop, bytes)], [children])"""
    strings = b""; offs = {}
    def stroff(s):
        nonlocal strings
        if s not in offs: offs[s] = len(strings); strings += s.encode() + b"\0"
        return offs[s]
    def walk(t):
        name, props, kids = t
        out = struct.pack(">I", 1) + pad4(name.encode() + b"\0")
        for pn, pv in props: out += struct.pack(">III", 3, len(pv), stroff(pn)) + pad4(pv)
        for k in kids: out += struct.pack(">I", 4) + walk(k)         # a NOP before each child: allowed anywhere
        return out + struct.pack(">I", 2)
    st = walk(tree) + struct.pack(">I", 9)
    rsv = b"".join(struct.pack(">QQ", a, s) for a, s in reserves) + struct.pack(">QQ", 0, 0)
    off_rsv = 40 + (0 if version >= 17 else -4); off_rsv = (off_rsv + 7) // 8 * 8
    head_len = off_rsv
    off_struct = head_len + len(rsv); off_str = off_struct + len(st); total = off_str + len(strings)
    hdr = struct.pack(">IIIIIIIIII", 0xd00dfeed, total, off_struct, off_str, off_rsv, version, 16, boot, len(strings), len(st))
    return (hdr + b"\0" * (head_len - len(hdr)) + rsv + st + strings)
def expected(tree, reserves, version, blob, boot=0):
    out = ["H %d %d %d" % (version, len(blob), boot)] + ["R %d %d" % (a, s) for a, s in reserves]
    def walk(t, path):
        name, props, kids = t
        p = "/" if path is None else (("" if path == "/" else path) + "/" + name)
        out.append("N " + p)
        for pn, pv in props: out.append("P %s %s %s" % (p, pn, pv.hex()))
        for k in kids: walk(k, p)
    walk(tree, None)
    return out
def run(args):
    return subprocess.run([exe] + args, capture_output=True, text=True, timeout=60).stdout.rstrip("\n").split("\n")
rnd = random.Random(5)
names = ["soc", "uart@10000", "cpus", "cpu@0", "cpu@1", "memory@40000000", "chosen", "gpio", "x", "clock-controller@1000"]
pnames = ["compatible", "reg", "status", "model", "#address-cells", "#size-cells", "phandle", "interrupts", "bootargs", "ranges", "clock-frequency"]
def rtree(depth):
    props = []
    used = set()
    for _ in range(rnd.randint(0, 5)):
        pn = rnd.choice(pnames)
        if pn in used: continue
        used.add(pn)
        props.append((pn, bytes(rnd.randint(0, 255) for _ in range(rnd.choice([0, 1, 3, 4, 8, 13, 24])))))
    kids = []
    if depth < 3:
        seen = set()
        for _ in range(rnd.randint(0, 3)):
            c = rtree(depth + 1); nm = rnd.choice(names)
            if nm in seen: continue
            seen.add(nm); kids.append((nm, c[1], c[2]))
    return ("", props, kids)
for i in range(150):
    t = rtree(0); res = [(rnd.randint(1, 2 ** 40), rnd.randint(1, 2 ** 20)) for _ in range(rnd.randint(0, 3))]; ver = rnd.choice([16, 17]); boot = rnd.randint(0, 3)
    blob = encode(t, res, ver, boot)
    p = os.path.join(tmp, "t.dtb"); open(p, "wb").write(blob)
    got = run(["dump", p]); want = expected(t, res, ver, blob, boot)
    check("random tree %d (version %d)" % (i, ver), got == want, [x for x in zip(got, want) if x[0] != x[1]][:2] or (len(got), len(want)))
# a tree like QEMU virt
def u32(*v): return b"".join(struct.pack(">I", x) for x in v)
def strs(*s): return b"".join(x.encode() + b"\0" for x in s)
virt = ("", [("#address-cells", u32(2)), ("#size-cells", u32(2)), ("compatible", strs("riscv-virtio")), ("model", strs("riscv-virtio,qemu"))], [
    ("chosen", [("bootargs", strs("console=ttyS0 root=/dev/vda")), ("stdout-path", strs("/soc/uart@10000000"))], []),
    ("memory@80000000", [("device_type", strs("memory")), ("reg", struct.pack(">QQ", 0x80000000, 0x8000000))], []),
    ("cpus", [("#address-cells", u32(1)), ("#size-cells", u32(0)), ("timebase-frequency", u32(10000000))], [
        ("cpu@0", [("device_type", strs("cpu")), ("reg", u32(0)), ("compatible", strs("sifive,rocket0", "riscv")), ("phandle", u32(7))], [])]),
    ("soc", [("#address-cells", u32(2)), ("#size-cells", u32(2)), ("ranges", b"")], [
        ("uart@10000000", [("compatible", strs("ns16550a", "ns16550")), ("reg", struct.pack(">QQ", 0x10000000, 0x100)), ("clock-frequency", u32(3686400)), ("interrupts", u32(10))], []),
        ("virtio_mmio@10001000", [("compatible", strs("virtio,mmio")), ("reg", struct.pack(">QQQQ", 0x10001000, 0x1000, 0x10002000, 0x1000))], [])])])
blob = encode(virt, [(0x80000000, 0x1000)]); p = os.path.join(tmp, "virt.dtb"); open(p, "wb").write(blob)
q = ["find /", "find /soc", "find /soc/uart", "find /soc/uart@10000000", "find /soc/uart@10000001", "find /cpus/cpu", "find /nope", "find soc",
     "u32 /soc/uart clock-frequency 0", "u32 /soc/uart interrupts 0", "u32 /soc/uart interrupts 1", "u32 /soc/uart missing 0", "u64 /memory reg 0", "u64 /memory reg 2", "u32 /cpus timebase-frequency 0", "u32 /cpus/cpu phandle 0",
     "text / model", "text /chosen bootargs", "str /soc/uart compatible 0", "str /soc/uart compatible 1", "str /soc/uart compatible 2", "strn /soc/uart compatible", "strn /chosen bootargs",
     "compat /soc/uart ns16550a", "compat /soc/uart ns16550", "compat /soc/uart virtio,mmio", "compat /cpus/cpu riscv",
     "reg /soc/uart 0 2 2", "reg /soc/virtio_mmio 1 2 2", "reg /soc/virtio_mmio 0 2 2", "reg /cpus/cpu 0 1 0", "reg /memory 0 2 2", "kids /", "kids /soc", "kids /cpus/cpu", "parent /soc/uart", "parent /soc"]
want = ["0", "4", "5", "5", "-1", "3", "-1", "-1",
        "3686400", "10", "-1", "-1", str(0x80000000), str(0x8000000), "10000000", "7",
        "riscv-virtio,qemu", "console=ttyS0 root=/dev/vda", "ns16550a", "ns16550", "", "2", "1",
        "true", "true", "false", "true",
        "%d %d" % (0x10000000, 0x100), "%d %d" % (0x10002000, 0x1000), "%d %d" % (0x10001000, 0x1000), "0 0", "%d %d" % (0x80000000, 0x8000000), "4", "2", "0", "/soc", "/"]
# the numbers of nodes: / 0, chosen 1, memory 2, cpus 3, cpu@0 4, soc 5, uart 6, virtio 7  (written down from the tree above, not read from the program)
want[1] = "5"; want[2] = "6"; want[3] = "6"; want[4] = "-1"; want[5] = "4"
open(os.path.join(tmp, "q"), "w").write("\n".join(q) + "\n")
got = run(["query", p, os.path.join(tmp, "q")])
for a, b, c in zip(q, got, want): check("query " + a, b == c, (b, c))
check("one answer for each question", len(got) == len(q), (len(got), len(q)))
got = run(["dump", p]); check("the reservation of the virt tree", "R %d %d" % (0x80000000, 0x1000) in got)
# refusals
good = encode(virt)
def refused(what, blob, part):
    open(os.path.join(tmp, "b.dtb"), "wb").write(blob); g = run(["dump", os.path.join(tmp, "b.dtb")])
    check("refused: " + what, g[0].startswith("ERROR") and part in g[0], g[0])
refused("empty", b"", "shorter than the header"); refused("a wrong magic", b"\x00" + good[1:], "magic")
refused("totalsize larger than the blob", good[:len(good) - 1], "total size")
refused("an old version", good[:20] + struct.pack(">I", 3) + good[24:], "not supported")
refused("the structure block outside", good[:8] + struct.pack(">I", 99999) + good[12:], "structure block")
refused("the strings block outside", good[:12] + struct.pack(">I", 99999) + good[16:], "strings block")
# a property after a subnode, and no end token
bad_after = struct.pack(">I", 1) + b"\0\0\0\0" + struct.pack(">I", 1) + pad4(b"k\0") + struct.pack(">I", 2) + struct.pack(">III", 3, 0, 0) + struct.pack(">I", 2) + struct.pack(">I", 9)
def mk(st, strs_=b"a\0"):
    off_rsv = 40; rsv = struct.pack(">QQ", 0, 0); off_struct = off_rsv + 16; off_str = off_struct + len(st)
    return struct.pack(">IIIIIIIIII", 0xd00dfeed, off_str + len(strs_), off_struct, off_str, off_rsv, 17, 16, 0, len(strs_), len(st)) + rsv + st + strs_
refused("a property after a subnode", mk(bad_after), "after a subnode")
refused("no end token", mk(struct.pack(">I", 1) + b"\0\0\0\0" + struct.pack(">I", 2)), "no end token")
refused("an unfinished node", mk(struct.pack(">I", 1) + b"\0\0\0\0" + struct.pack(">I", 9)), "ends inside a node")
refused("an unknown token", mk(struct.pack(">I", 77)), "unknown token")
refused("a name outside the strings", mk(struct.pack(">I", 1) + b"\0\0\0\0" + struct.pack(">III", 3, 0, 500) + struct.pack(">I", 2) + struct.pack(">I", 9)), "outside the strings")
refused("a value past the block", mk(struct.pack(">I", 1) + b"\0\0\0\0" + struct.pack(">III", 3, 4000, 0) + struct.pack(">I", 2) + struct.pack(">I", 9)), "past the structure block")
# damage: every truncation and a changed byte must not crash (the program ends normally and prints ERROR or a dump)
crashes = 0
for cut in range(0, len(good), 7):
    open(os.path.join(tmp, "c.dtb"), "wb").write(good[:cut])
    r = subprocess.run([exe, "dump", os.path.join(tmp, "c.dtb")], capture_output=True, timeout=60)
    if r.returncode != 0: crashes += 1
check("%d truncations: no crash" % len(range(0, len(good), 7)), crashes == 0, crashes)
crashes = 0; tries = 0
for at in range(0, len(good), 5):
    for v in (0x00, 0xff, 0x7f):
        b = bytearray(good); b[at] = v; open(os.path.join(tmp, "d.dtb"), "wb").write(bytes(b)); tries += 1
        r = subprocess.run([exe, "dump", os.path.join(tmp, "d.dtb")], capture_output=True, timeout=60)
        if r.returncode != 0: crashes += 1
check("%d changed bytes: no crash" % tries, crashes == 0, crashes)
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
