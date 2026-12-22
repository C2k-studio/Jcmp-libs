# Data blocks for tests/zipcore_test.jex. Every expected value comes from Python: zipfile writes the archives (stored, deflated, empty file, directory, UTF-8 name, bzip2),
# zlib.crc32 gives the checks, and the ZipCrypto archive is written by the algorithm of APPNOTE.TXT 6.1 (section "Traditional PKWARE Encryption") coded here independently.
# Usage: python3 -I tests/lb2b5_zip_gen.py > scratch/data_zip.txt
import zipfile, io, zlib, struct, sys
def fn(n, b): return 'String %s() { return unhex("%s"); }\n' % (n, b.hex())
text = b"The quick brown fox jumps over the lazy dog. " * 20
files = [("stored.txt", b"hello stored", zipfile.ZIP_STORED), ("deflated.txt", text, zipfile.ZIP_DEFLATED), ("empty.bin", b"", zipfile.ZIP_STORED),
         ("d/", b"", zipfile.ZIP_STORED), ("d/inner.bin", bytes(range(256)), zipfile.ZIP_DEFLATED), ("ไทย.txt", b"thai name", zipfile.ZIP_STORED)]
bio = io.BytesIO()
with zipfile.ZipFile(bio, "w") as z:
    for n, d, m in files:
        zi = zipfile.ZipInfo(n, date_time=(1980, 1, 1, 0, 0, 0)); zi.compress_type = m
        if n.endswith("/"): zi.external_attr = (0o40755 << 16) | 0x10
        z.writestr(zi, d)
s = fn("z_py", bio.getvalue())
for i, (n, d, m) in enumerate(files):
    s += fn("zp_name%d" % i, n.encode()) + fn("zp_data%d" % i, d)
    s += "i64 zp_crc%d() { return %d; }\ni64 zp_method%d() { return %d; }\n" % (i, zlib.crc32(d), i, 0 if n.endswith("/") or m == zipfile.ZIP_STORED else 8)
bz = io.BytesIO()
with zipfile.ZipFile(bz, "w") as z: z.writestr("b.txt", b"bzip2 data " * 10, compress_type=zipfile.ZIP_BZIP2)
s += fn("z_bzip2", bz.getvalue())
# ZipCrypto written by hand
def crc_tab():
    t = []
    for n in range(256):
        c = n
        for _ in range(8): c = (0xEDB88320 ^ (c >> 1)) if c & 1 else c >> 1
        t.append(c)
    return t
T = crc_tab()
def zc_enc(data, pw, check):
    k = [0x12345678, 0x23456789, 0x34567890]
    def upd(b):
        k[0] = T[(k[0] ^ b) & 255] ^ (k[0] >> 8)
        k[1] = ((k[1] + (k[0] & 255)) * 134775813 + 1) & 0xFFFFFFFF
        k[2] = T[(k[2] ^ (k[1] >> 24)) & 255] ^ (k[2] >> 8)
    for ch in pw: upd(ch)
    out = bytearray()
    for p in bytes(range(11)) + bytes([check]) + data:   # header: 11 bytes, then the check byte
        t = (k[2] | 2) & 0xFFFF
        ks = ((t * (t ^ 1)) >> 8) & 255
        out.append(p ^ ks); upd(p)
    return bytes(out)
secret = b"top secret text, top secret text, top secret text"
crc = zlib.crc32(secret); pw = b"pass"
enc = zc_enc(secret, pw, crc >> 24)
name = b"s.txt"
loc = struct.pack("<IHHHHHIIIHH", 0x04034b50, 20, 1, 0, 0, 33, crc, len(enc), len(secret), len(name), 0) + name + enc
cen = struct.pack("<IHHHHHHIIIHHHHHII", 0x02014b50, 788, 20, 1, 0, 0, 33, crc, len(enc), len(secret), len(name), 0, 0, 0, 0, 0x81800000, 0) + name
eocd = struct.pack("<IHHHHIIH", 0x06054b50, 0, 0, 1, 1, len(cen), len(loc), 0)
s += fn("z_crypto", loc + cen + eocd) + fn("z_secret", secret)
s += "i64 z_secret_crc() { return %d; }\n" % crc
# a wrong password that gives another check byte (the library compares only that byte)
wrong = b"wrong"
def check_of(pwd):
    # decrypt our stream with pwd, return the 12th byte
    k = [0x12345678, 0x23456789, 0x34567890]
    def upd(b):
        k[0] = T[(k[0] ^ b) & 255] ^ (k[0] >> 8); k[1] = ((k[1] + (k[0] & 255)) * 134775813 + 1) & 0xFFFFFFFF; k[2] = T[(k[2] ^ (k[1] >> 24)) & 255] ^ (k[2] >> 8)
    for ch in pwd: upd(ch)
    r = []
    for c in enc[:12]:
        t = (k[2] | 2) & 0xFFFF; p = c ^ (((t * (t ^ 1)) >> 8) & 255); upd(p); r.append(p)
    return r[11]
assert check_of(pw) == crc >> 24 and check_of(wrong) != crc >> 24
s += fn("zc_stream", enc) + "i64 zc_check() { return %d; }\n" % (crc >> 24)
# raw deflate by zlib
c = zlib.compressobj(9, zlib.DEFLATED, -15); raw = c.compress(text) + c.flush()
s += fn("raw_text", text) + fn("raw_deflated", raw)
sys.stdout.write(s)
