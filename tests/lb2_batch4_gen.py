# Makes the data blocks (hex strings inside small Jex functions) of the tests wav_test, deflate_test, png_test, jpeg_test (LB-2 batch 4).
# Every expected value comes from Python's own tools (zlib, gzip, wave, struct, Pillow), never from the Jex libraries.
# Usage: python3 -I tests/lb2_batch4_gen.py OUTDIR   -> OUTDIR/data_deflate.txt data_wav.txt data_png.txt data_jpeg.txt
import sys, zlib, gzip, io, struct, wave, random, math, os
out = sys.argv[1]
def hx(b): return b.hex()
def fn(name, b): return 'String %s() { return unhex("%s"); }\n' % (name, hx(b))
def raw(d): c = zlib.compressobj(level=d[1], wbits=-15); return c.compress(d[0]) + c.flush()

# ---------------------------------------------------------------- deflate
text = (b"The quick brown fox jumps over the lazy dog. Pack my box with five dozen liquor jugs. "
        b"How vexingly quick daft zebras jump! " * 12 + b"Sphinx of black quartz, judge my vow.")
rnd = random.Random(7)
noise = bytes(rnd.randrange(256) for _ in range(300))
cases = [("e", b"", 6), ("a", b"a", 6), ("hello", b"hello hello hello hello", 6), ("a1000", b"a" * 1000, 6),
         ("stored", noise, 0), ("text", text, 9), ("bytes", bytes(range(256)) * 4, 6), ("ab300", b"ab" * 300, 6)]
s = ""
for n, d, lvl in cases:
    s += fn("dz_%s_plain" % n, d) + fn("dz_%s_raw" % n, raw((d, lvl)))
crcs = [b"", b"a", b"123456789", b"hello hello hello hello", bytes(range(256)), b"a" * 1000]
for i, d in enumerate(crcs): s += "i64 crc_want_%d() { return %d; }\n" % (i, zlib.crc32(d))
gz = gzip.compress(b"hello hello hello hello", mtime=0)
s += fn("gz_hello", gz)
bio = io.BytesIO(); g = gzip.GzipFile(filename="x.txt", mode="wb", fileobj=bio, mtime=0); g.write(text); g.close()
s += fn("gz_named_text", bio.getvalue())
s += fn("gz_empty", gzip.compress(b"", mtime=0))
open(os.path.join(out, "data_deflate.txt"), "w").write(s)

# ---------------------------------------------------------------- wav
def wavbytes(ch, rate, width, frames_raw):
    b = io.BytesIO(); w = wave.open(b, "wb"); w.setnchannels(ch); w.setsampwidth(width); w.setframerate(rate); w.writeframes(frames_raw); w.close(); return b.getvalue()
def dl(name, vals): return "double[] %s() { double[] r = arr(%d); %s return r; }\n" % (name, len(vals) + 1, " ".join("r.push(%r);" % v for v in vals))
s = ""
v16 = [0, 1, -1, 32767, -32768, 16384, -16384, 1000]
s += fn("w16_mono", wavbytes(1, 8000, 2, struct.pack("<%dh" % len(v16), *v16))) + dl("w16_mono_want", [v / 32768 for v in v16])
st = [(100, -100), (32767, -32768), (0, 8192)]
s += fn("w16_stereo", wavbytes(2, 44100, 2, b"".join(struct.pack("<hh", *p) for p in st))) + dl("w16_stereo_want", [x / 32768 for p in st for x in p])
v8 = [0, 128, 255, 64, 192]
s += fn("w8_mono", wavbytes(1, 11025, 1, bytes(v8))) + dl("w8_want", [(v - 128) / 128 for v in v8])
v24 = [0, 4194304, -4194304, 8388607, -8388608]
s += fn("w24_mono", wavbytes(1, 48000, 3, b"".join(struct.pack("<i", v)[:3] for v in v24))) + dl("w24_want", [v / 8388608 for v in v24])
v32 = [0, 1073741824, -1073741824, 2147483647, -2147483648]
s += fn("w32_mono", wavbytes(1, 48000, 4, struct.pack("<5i", *v32))) + dl("w32_want", [v / 2147483648 for v in v32])
def floatwav(fmt, bits, fmtchar, vals, rate=8000, ch=1):
    data = struct.pack("<%d%s" % (len(vals), fmtchar), *vals); bps = bits // 8
    f = struct.pack("<HHIIHH", fmt, ch, rate, rate * ch * bps, ch * bps, bits)
    return b"RIFF" + struct.pack("<I", 4 + 8 + 16 + 8 + len(data)) + b"WAVE" + b"fmt " + struct.pack("<I", 16) + f + b"data" + struct.pack("<I", len(data)) + data
f32 = [0.0, 0.5, -0.25, 1.0, -1.0, 0.125]
s += fn("w_f32", floatwav(3, 32, "f", f32)) + dl("w_f32_want", f32)
f64 = [0.0, 0.5, -0.25, 1.0]
s += fn("w_f64", floatwav(3, 64, "d", f64)) + dl("w_f64_want", f64)
# a LIST chunk (odd length 5, with its pad byte) in front of the data, as many tools write
base = wavbytes(1, 8000, 2, struct.pack("<3h", 5, -5, 300))
lst = b"LIST" + struct.pack("<I", 5) + b"abcde" + b"\0"
s += fn("w_list_chunk", base[:36] + lst + base[36:]) + dl("w_list_want", [5 / 32768, -5 / 32768, 300 / 32768])
# the extensible header: fmt chunk of 40 bytes, tag 0xFFFE, sub format 1
fm = struct.pack("<HHIIHH", 0xFFFE, 1, 8000, 16000, 2, 16) + struct.pack("<HHI", 22, 16, 4) + struct.pack("<H", 1) + bytes(14)
d = struct.pack("<2h", 7, -7)
s += fn("w_ext", b"RIFF" + struct.pack("<I", 4 + 8 + 40 + 8 + 4) + b"WAVE" + b"fmt " + struct.pack("<I", 40) + fm + b"data" + struct.pack("<I", 4) + d)
s += dl("w_ext_want", [7 / 32768, -7 / 32768])
# a data chunk that says 1000 bytes while only 6 follow (a cut file)
cut = bytearray(wavbytes(1, 8000, 2, struct.pack("<3h", 1, 2, 3))); cut[40:44] = struct.pack("<I", 1000)
s += fn("w_cut", bytes(cut)) + dl("w_cut_want", [1 / 32768, 2 / 32768, 3 / 32768])
s += fn("w_3ch", wavbytes(3, 8000, 2, struct.pack("<3h", 1, 2, 3)))
s += fn("w_adpcm", floatwav(2, 16, "h", [1, 2]))
s += fn("w_rate0", wavbytes(1, 100, 2, struct.pack("<2h", 1, 2)))
# what the encoder must write: the file of Python's wave for the 16 bit values q = floor(v * 32767 + 0.5) (clipped to -1..1) of these samples (no value is a tie)
enc = [0.0, 0.25, -0.25, 1.0, -1.0, 2.0, -3.0, 0.1234567, -0.7654321, 0.999]
q = [math.floor(max(-1.0, min(1.0, v)) * 32767 + 0.5) for v in enc]
s += dl("enc_in", enc) + fn("enc_mono_want", wavbytes(1, 22050, 2, struct.pack("<10h", *q)))
q2 = q[:8]
s += fn("enc_stereo_want", wavbytes(2, 8000, 2, struct.pack("<8h", *q2)))
open(os.path.join(out, "data_wav.txt"), "w").write(s)

# ---------------------------------------------------------------- png (our own chunk writer, so every field is set by hand)
def chunk(t, d): return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
SIG = b"\x89PNG\r\n\x1a\n"
def paeth(a, b, c):
    p = a + b - c; pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
    return a if pa <= pb and pa <= pc else (b if pb <= pc else c)
def filt(rows, bpp, ftypes):
    out = bytearray(); prev = bytes(len(rows[0]))
    for r, f in zip(rows, ftypes):
        out.append(f)
        for i, x in enumerate(r):
            a = r[i - bpp] if i >= bpp else 0; b = prev[i]; c = prev[i - bpp] if i >= bpp else 0
            pr = [0, a, b, (a + b) // 2, paeth(a, b, c)][f]
            out.append((x - pr) & 255)
        prev = r
    return bytes(out)
def png(w, h, depth, ctype, rows, ftypes=None, extra=b"", inter=0, bpp=None):
    ch = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ctype]; bpp = bpp or max(1, ch * depth // 8)
    ftypes = ftypes or [0] * h
    ih = struct.pack(">IIBBBBB", w, h, depth, ctype, 0, 0, inter)
    return SIG + chunk(b"IHDR", ih) + extra + chunk(b"IDAT", zlib.compress(filt(rows, bpp, ftypes))) + chunk(b"IEND", b"")
s = ""
# P1 grey 8 bit 3x2
s += fn("p_grey8", png(3, 2, 8, 0, [bytes([0, 128, 255]), bytes([10, 20, 30])]))
# P2 rgb 2x2, P3 rgba with Sub filter
s += fn("p_rgb8", png(2, 2, 8, 2, [bytes([255, 0, 0, 0, 255, 0]), bytes([0, 0, 255, 255, 255, 255])]))
s += fn("p_rgba8", png(2, 2, 8, 6, [bytes([1, 2, 3, 4, 250, 251, 252, 253]), bytes([0, 0, 0, 0, 9, 8, 7, 6])], [1, 1]))
# P4 the five filters: the same 4x5 rgb picture written with every filter type for its rows (Paeth, Average, Up, Sub, None, and a mixed order)
pic = [bytes((x * 37 + y * 11 + k * 5) & 255 for x in range(4) for k in range(3)) for y in range(5)]
for f in range(5): s += fn("p_filter%d" % f, png(4, 5, 8, 2, pic, [f] * 5))
s += fn("p_filter_mixed", png(4, 5, 8, 2, pic, [0, 1, 2, 3, 4]))
s += "String p_filter_want() { return unhex(\"%s\"); }\n" % hx(bytes(c for r in pic for x in range(4) for c in (r[x * 3], r[x * 3 + 1], r[x * 3 + 2], 255)))
# P5 palette 4 bit 4x2, with tRNS for the first 2 entries
pal = [(255, 0, 0), (0, 255, 0), (0, 0, 255), (10, 20, 30)]
plte = chunk(b"PLTE", bytes(c for p in pal for c in p)) + chunk(b"tRNS", bytes([0, 128]))
s += fn("p_pal4", png(4, 2, 4, 3, [bytes([0x01, 0x23]), bytes([0x32, 0x10])], extra=plte))
# P6 grey 1, 2, 4 bit
s += fn("p_grey1", png(8, 1, 1, 0, [bytes([0b10110001])]))
s += fn("p_grey2", png(4, 1, 2, 0, [bytes([0b00011011])]))
s += fn("p_grey4", png(2, 1, 4, 0, [bytes([0x0F])]))
# P7 grey 16 bit, rgb 16 bit
s += fn("p_grey16", png(2, 1, 16, 0, [bytes([0x12, 0x34, 0xFF, 0xFF])], bpp=2))
s += fn("p_rgb16", png(1, 1, 16, 2, [bytes([0xAB, 0xCD, 0x01, 0x02, 0xFE, 0x00])], bpp=6))
# P9 grey + alpha
s += fn("p_ga8", png(2, 1, 8, 4, [bytes([100, 200, 50, 0])]))
# P10 grey with tRNS key 7 ; P11 rgb with tRNS key (1,2,3)
s += fn("p_grey_key", png(3, 1, 8, 0, [bytes([6, 7, 8])], extra=chunk(b"tRNS", bytes([0, 7]))))
s += fn("p_rgb_key", png(2, 1, 8, 2, [bytes([1, 2, 3, 1, 2, 4])], extra=chunk(b"tRNS", bytes([0, 1, 0, 2, 0, 3]))))
# P12 interlaced (the flag only: Adam7 is refused)
s += fn("p_interlaced", png(2, 2, 8, 0, [bytes([1, 2]), bytes([3, 4])], inter=1))
# Pillow as an independent encoder: its own filters, its own deflate
try:
    from PIL import Image
    import itertools
    def pil(mode, size, fill, **kw):
        im = Image.new(mode, size)
        im.putdata([fill(i % size[0], i // size[0]) for i in range(size[0] * size[1])])
        b = io.BytesIO(); im.save(b, "PNG", **kw); return im, b.getvalue()
    im, b = pil("RGBA", (13, 9), lambda x, y: ((x * 19) & 255, (y * 29) & 255, (x * y * 3) & 255, (255 - x * 7) & 255))
    s += fn("pil_rgba", b) + "i64 pil_rgba_w() { return 13; }\n" + fn("pil_rgba_want", im.tobytes())
    im, b = pil("RGB", (16, 16), lambda x, y: (x * 16, y * 16, (x + y) * 8))
    s += fn("pil_rgb", b) + fn("pil_rgb_want", im.convert("RGBA").tobytes())
    im, b = pil("L", (11, 7), lambda x, y: (x * 23 + y * 5) & 255)
    s += fn("pil_grey", b) + fn("pil_grey_want", im.convert("RGBA").tobytes())
    im, b = pil("P", (6, 6), lambda x, y: (x + y) % 5)
    im.putpalette([c for i in range(5) for c in (i * 50, 255 - i * 50, i * 20)] + [0] * (768 - 15))
    b2 = io.BytesIO(); im.save(b2, "PNG"); s += fn("pil_pal", b2.getvalue()) + fn("pil_pal_want", im.convert("RGBA").tobytes())
except ImportError:
    sys.exit("Pillow is needed for png_test and jpeg_test")
open(os.path.join(out, "data_png.txt"), "w").write(s)

# ---------------------------------------------------------------- jpeg (Pillow / libjpeg writes and reads; the expected dots are its decode)
def grad(x, y, w, h): return (int(255 * x / (w - 1)), int(255 * y / (h - 1)), int(128 + 100 * math.sin((x + y) / 6.0)))
s = ""
def jp(name, mode, size, sub, prog=False):
    w, h = size
    im = Image.new("RGB", size); im.putdata([grad(i % w, i // w, w, h) for i in range(w * h)])
    if mode == "L": im = im.convert("L")
    b = io.BytesIO(); kw = {"quality": 95, "progressive": prog}
    if mode == "RGB": kw["subsampling"] = sub
    im.save(b, "JPEG", **kw)
    dec = Image.open(io.BytesIO(b.getvalue())); dec.load()
    return fn("j_" + name, b.getvalue()) + fn("j_%s_want" % name, dec.convert("RGBA").tobytes()) + "i64 j_%s_w() { return %d; }\ni64 j_%s_h() { return %d; }\n" % (name, w, name, h)
s += jp("grey", "L", (16, 16), 0)
s += jp("c444", "RGB", (16, 16), 0)
s += jp("c420", "RGB", (24, 16), 2)
s += jp("c422", "RGB", (32, 8), 1)
s += jp("odd444", "RGB", (13, 11), 0)
s += jp("odd420", "RGB", (21, 13), 2)
im = Image.new("RGB", (8, 8), (200, 30, 90)); b = io.BytesIO(); im.save(b, "JPEG", quality=95, subsampling=0); dec = Image.open(io.BytesIO(b.getvalue())).convert("RGB")
s += fn("j_solid", b.getvalue()) + "i64 j_solid_r() { return %d; }\ni64 j_solid_g() { return %d; }\ni64 j_solid_b() { return %d; }\n" % dec.getpixel((3, 3))
im = Image.new("RGB", (16, 16)); im.putdata([grad(i % 16, i // 16, 16, 16) for i in range(256)]); b = io.BytesIO(); im.save(b, "JPEG", quality=90, progressive=True)
s += fn("j_progressive", b.getvalue())
open(os.path.join(out, "data_jpeg.txt"), "w").write(s)
