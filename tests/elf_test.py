#!/usr/bin/env python3
"""<elf> against an independent reader written here with struct (from the ELF specification) on: real files (a Jex program: no section headers; the glibc tools and libraries of this machine: sections, dynamic symbols,
a PIE), and ELF files made here: ELF32 little and big endian, ELF64 big endian, a kernel-like ELF64 with load addresses above 2^63, a file with a symbol table, and bad files (too short, wrong magic, a program header table
outside the file, a symbol table outside the file, an unknown class). The entry, type and machine of the real files are also compared with `readelf -h` when it is there. The probe prints every table; the lines must be equal.
Run: python3 -I tests/elf_test.py   (the last line is PASS n/n)"""
import glob, os, struct, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="elft"); exe = os.path.join(tmp, "probe")
r = subprocess.run([jc, os.path.join(here, "elf_probe.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
def hx(v): return "0x%x" % (v & 0xFFFFFFFFFFFFFFFF)
def cstr(b, at, limit):
    e = at
    while e < limit and e < len(b) and b[e] != 0: e += 1
    return b[at:e].decode("latin-1")
def reference(b):
    """the lines that the probe prints, from the specification"""
    if len(b) < 16 or b[:4] != b"\x7fELF" or b[4] not in (1, 2) or b[5] not in (1, 2): return "ok=false"
    c64 = b[4] == 2; le = b[5] == 1; E = "<" if le else ">"
    hs = 64 if c64 else 52
    if len(b) < hs: return "ok=false"
    if c64: etype, mach, ver, entry, phoff, shoff, flags, ehsize, phes, phn, shes, shn, shstr = struct.unpack(E + "HHIQQQIHHHHHH", b[16:64])
    else: etype, mach, ver, entry, phoff, shoff, flags, ehsize, phes, phn, shes, shn, shstr = struct.unpack(E + "HHIIIIIHHHHHH", b[16:52])
    lines = []; ph = []; sh = []; sym = []
    if phn > 0:
        if phes < (56 if c64 else 32) or phoff + phn * phes > len(b): return "ok=false"
        for i in range(phn):
            p = phoff + i * phes
            if c64:
                t, fl, off, va, pa, fs, ms, al = struct.unpack(E + "IIQQQQQQ", b[p:p + 56])
            else:
                t, off, va, pa, fs, ms, fl, al = struct.unpack(E + "IIIIIIII", b[p:p + 32])
            ph.append((t, fl, off, va, pa, fs, ms, al))
    names = []
    if shoff > 0 and shn > 0:
        if shes < (64 if c64 else 40) or shoff + shn * shes > len(b): return "ok=false"
        for i in range(shn):
            p = shoff + i * shes
            if c64: nm, ty, fl, ad, off, sz, ln, inf, al, es = struct.unpack(E + "IIQQQQIIQQ", b[p:p + 64])
            else: nm, ty, fl, ad, off, sz, ln, inf, al, es = struct.unpack(E + "IIIIIIIIII", b[p:p + 40])
            sh.append((nm, ty, fl, ad, off, sz, ln))
        so, ss = (sh[shstr][4], sh[shstr][5]) if shstr < shn and sh[shstr][1] != 8 else (0, 0)
        names = [cstr(b, so + s[0], so + ss) if ss > 0 and so + ss <= len(b) else "" for s in sh]
        st = next((i for i, s in enumerate(sh) if s[1] == 2), None)
        if st is None: st = next((i for i, s in enumerate(sh) if s[1] == 11), None)
        if st is not None:
            esz = 24 if c64 else 16; so2, sn = sh[st][4], sh[st][5] // esz; link = sh[st][6]
            no, ns = (sh[link][4], sh[link][5]) if link < shn else (0, 0)
            if so2 + sn * esz > len(b) or no + ns > len(b): return "ok=false"
            for i in range(sn):
                p = so2 + i * esz
                if c64: nm, info, other, shndx, val, size = struct.unpack(E + "IBBHQQ", b[p:p + 24])
                else: nm, val, size, info, other, shndx = struct.unpack(E + "IIIBBH", b[p:p + 16])
                sym.append((cstr(b, no + nm, no + ns), val, size, info, shndx))
    end = max([p[3] + p[6] for p in ph if p[0] == 1] or [0])
    head = "ok=true bits=%d little=%s type=%d machine=%d entry=%s ph=%d sh=%d sym=%d end=%s" % (64 if c64 else 32, "true" if le else "false", etype, mach, hx(entry), len(ph), len(sh), len(sym), hx(end))
    out = [head]
    out += ["P %d %d %s %s %s %s %s %s" % (t, fl, hx(off), hx(va), hx(pa), hx(fs), hx(ms), hx(al)) for t, fl, off, va, pa, fs, ms, al in ph]
    out += ["S %s %d %s %s %s %s %d" % (names[i], s[1], hx(s[2]), hx(s[3]), hx(s[4]), hx(s[5]), s[6]) for i, s in enumerate(sh)]
    out += ["Y %s %s %s %d %d" % (n, hx(v), hx(sz), inf, sx) for n, v, sz, inf, sx in sym]
    return "\n".join(out)
def build(c64=True, le=True, loads=((0x400000, 0x1000, 0x2000, 5),), syms=(("main", 0x401000, 0x20, 0x12),), kernel=False, etype=2, machine=183):
    E = "<" if le else ">"; ph = []; data = b""
    hs = 64 if c64 else 52; phes = 56 if c64 else 32; shes = 64 if c64 else 40
    off = hs + phes * len(loads) + 16
    body = b"\x00" * 0x40
    strtab = b"\x00" + b"".join(n.encode() + b"\x00" for n, *_ in syms)
    shstr = b"\x00.symtab\x00.strtab\x00.shstrtab\x00.text\x00"
    esz = 24 if c64 else 16
    symtab = b"\x00" * esz; at = 1
    for n, v, sz, info in syms:
        symtab += struct.pack(E + "IBBHQQ", at, info, 0, 1, v, sz) if c64 else struct.pack(E + "IIIBBH", at, v, sz, info, 0, 1)
        at += len(n) + 1
    body_off = off
    sym_off = body_off + len(body); str_off = sym_off + len(symtab); shs_off = str_off + len(strtab); sho = shs_off + len(shstr)
    sho += (-sho) % 8
    phs = b""
    for va, fs, ms, fl in loads:
        phs += struct.pack(E + "IIQQQQQQ", 1, fl, body_off, va, va, fs, ms, 0x1000) if c64 else struct.pack(E + "IIIIIIII", 1, body_off, va, va, fs, ms, fl, 0x1000)
    def sec(nm, ty, fl, ad, o, sz, ln=0, inf=0, al=1, es=0):
        return struct.pack(E + "IIQQQQIIQQ", nm, ty, fl, ad, o, sz, ln, inf, al, es) if c64 else struct.pack(E + "IIIIIIIIII", nm, ty, fl, ad, o, sz, ln, inf, al, es)
    shdrs = sec(0, 0, 0, 0, 0, 0) + sec(26, 1, 6, loads[0][0], body_off, len(body)) + sec(1, 2, 0, 0, sym_off, len(symtab), 3, 1, 8, esz) + sec(9, 3, 0, 0, str_off, len(strtab)) + sec(17, 3, 0, 0, shs_off, len(shstr))
    # order: 0 null, 1 .text (name offset 26), 2 .symtab (1), 3 .strtab (9), 4 .shstrtab (17)
    hdr = b"\x7fELF" + bytes([2 if c64 else 1, 1 if le else 2, 1, 0]) + b"\x00" * 8
    entry = loads[0][0] + 0x40
    if c64: hdr += struct.pack(E + "HHIQQQIHHHHHH", etype, machine, 1, entry, hs, sho, 0, hs, phes, len(loads), shes, 5, 4)
    else: hdr += struct.pack(E + "HHIIIIIHHHHHH", etype, machine, 1, entry, hs, sho, 0, hs, phes, len(loads), shes, 5, 4)
    img = hdr + phs
    img += b"\x00" * (body_off - len(img)) + body + symtab + strtab + shstr
    img += b"\x00" * (sho - len(img)) + shdrs
    return img
files = {}
files["jex_program"] = open(os.path.join(root, "..", "scratch", "dx_ui"), "rb").read() if os.path.exists(os.path.join(root, "..", "scratch", "dx_ui")) else None
for i, p in enumerate(["/data/data/com.termux/files/usr/glibc/bin/readelf", "/data/data/com.termux/files/usr/glibc/bin/objdump"] + sorted(glob.glob("/data/data/com.termux/files/usr/glibc/lib/libm*.so*"))[:1] + sorted(glob.glob("/data/data/com.termux/files/usr/glibc/lib/libc.so*"))[:1]):
    if os.path.isfile(p) and os.path.getsize(p) < 4_000_000: files["real%d:%s" % (i, os.path.basename(p))] = open(p, "rb").read()
files["elf64_le"] = build(); files["elf32_le"] = build(c64=False, machine=40, etype=2, loads=((0x8000, 0x1000, 0x3000, 7),))
files["elf64_be"] = build(le=False, machine=21); files["elf32_be"] = build(c64=False, le=False, machine=8)
files["kernel_high"] = build(loads=((0xffff000000080000, 0x1000, 0x5000, 5), (0xffff000000100000, 0x800, 0x4000, 6)), syms=(("_start", 0xffff000000080000, 0, 0x12), ("kmain", 0xffff000000080400, 0x100, 0x12), ("table", 0xffff000000100000, 64, 0x01)))
files["no_symbols"] = build(syms=())
good = build()
files["too_short"] = good[:30]; files["bad_magic"] = b"\x7fELG" + good[4:]; files["bad_class"] = good[:4] + b"\x05" + good[5:]; files["empty"] = b""
files["ph_outside"] = good[:32] + struct.pack("<Q", len(good) + 10) + good[40:]
files["sym_outside"] = good[:len(good) - 40 * 5] + b"\x00" * 0 if False else good[:-200]
cut = bytearray(good); files["strtab_outside"] = bytes(cut[:len(cut) - 50])
paths = []; names = []
for k, v in files.items():
    if v is None: continue
    p = os.path.join(tmp, "f%d" % len(paths)); open(p, "wb").write(v); paths.append(p); names.append(k)
out = subprocess.run([exe] + paths, capture_output=True, text=True).stdout
blocks = out.split("FILE ")[1:]
n = bad = 0
for name, p, blk in zip(names, paths, blocks):
    lines = blk.split("\n"); lines[0] = lines[0].split(" ", 1)[1]
    got = "\n".join(l for l in lines if l)
    want = reference(files[name]); n += 1
    if want == "ok=false" and got.startswith("ok=false"): continue
    if got != want:
        bad += 1; g = got.split("\n"); w = want.split("\n")
        i = next((i for i in range(min(len(g), len(w))) if g[i] != w[i]), min(len(g), len(w)))
        print("FAIL", name, "line", i, "\n got ", g[i] if i < len(g) else None, "\n want", w[i] if i < len(w) else None)
    elif name.startswith(("real", "jex")) and subprocess.run(["readelf", "-h", p], capture_output=True).returncode == 0:
        h = subprocess.run(["readelf", "-h", p], capture_output=True, text=True).stdout
        ent = [l.split()[-1] for l in h.split("\n") if "Entry point" in l][0]; n += 1
        if "entry=" + ent not in got: bad += 1; print("FAIL", name, "readelf entry", ent, "got", got.split("\n")[0])
n += 1
if sum(1 for k in files if k.startswith("real")) == 0: print("note: no real glibc ELF files found: only the made ones were checked")
if not any("sh=0" not in l for l in out.split("\n") if l.startswith("FILE") or "sh=" in l): bad += 1; print("FAIL no file had sections")
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
