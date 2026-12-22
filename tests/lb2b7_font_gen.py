# Writes two tiny TrueType files by hand (struct, no font tool) for tests/font_test.jex, as hex data blocks of Jex.
# Font A (upem 1000, ascent 800, descent -200, short loca, cmap format 4): glyph 0 empty (.notdef), 1 'A' square (0,0)-(500,500), 2 'B' triangle (0,0)(1000,0)(0,1000),
#   3 'C' a square with a bulge: points (0,0)on (1000,0)on (1000,1000)on (500,1500)OFF (0,1000)on, 4 'D' a composite of glyph 1 moved by (500, 0), 5 'E' a square (0,0)-(250,250)? no: unused, 6 space (empty).
#   advances (long metrics for glyphs 0..3 only: 500 600 700 1000; glyphs 4..6 use the last one, 1000, and have a left side bearing of their own).
#   cmap format 4: 0x20 -> 6, 0x41..0x44 -> 1..4 (by delta), 0x45..0x46 -> glyph array [1, 2] (by idRangeOffset), end 0xFFFF.
# Font B (upem 2000, ascent 900, descent -300, LONG loca, cmap format 12): glyph 1 U+0E01 square (0,0)-(400,800), glyph 2 U+0E31 square (0,0)-(200,200), glyph 3 U+0E48 square (0,0)-(200,200); advances 800 400 400 400.
# Expected pixels are worked by hand in the test (areas of squares, triangle, parabola), not read from these files.
import struct, sys
def pad4(b): return b + bytes((-len(b)) % 4)
def glyph_simple(contours, flags_on=None):
    # contours: list of lists of (x, y, on); coordinates as 16 bit (no short vectors, no repeat): flags = on-curve bit only
    pts = [p for c in contours for p in c]
    g = struct.pack(">hhhhh", len(contours), min(p[0] for p in pts), min(p[1] for p in pts), max(p[0] for p in pts), max(p[1] for p in pts))
    e = -1
    for c in contours: e += len(c); g += struct.pack(">H", e)
    g += struct.pack(">H", 0)                                        # no instructions
    g += bytes(1 if p[2] else 0 for p in pts)
    px = 0
    for p in pts: g += struct.pack(">h", p[0] - px); px = p[0]
    py = 0
    for p in pts: g += struct.pack(">h", p[1] - py); py = p[1]
    return g
def composite(gi, dx, dy): return struct.pack(">hhhhh", -1, 0, 0, 1000, 500) + struct.pack(">HHhh", 0x0003, gi, dx, dy)
def table(tag, data): return (tag, pad4(data), len(data))
def build(glyphs, adv, nhm, lsb_short, upem, asc, desc, cmap, longloca):
    glyf = b""; offs = []
    for g in glyphs:
        offs.append(len(glyf)); glyf += pad4(g)
    offs.append(len(glyf))
    loca = b"".join(struct.pack(">I", o) for o in offs) if longloca else b"".join(struct.pack(">H", o // 2) for o in offs)
    head = struct.pack(">IIIIHHqqhhhhHHhhh", 0x00010000, 0x00010000, 0, 0x5F0F3CF5, 0, upem, 0, 0, 0, 0, 1000, 1000, 0, 8, 2, 1 if longloca else 0, 0)
    assert len(head) == 54
    hhea = struct.pack(">IhhhHhhhhhhhhhhhH", 0x00010000, asc, desc, 0, 1000, 0, 0, 1000, 1, 0, 0, 0, 0, 0, 0, 0, nhm)
    assert len(hhea) == 36
    maxp = struct.pack(">IH", 0x00010000, len(glyphs)) + bytes(26)
    hmtx = b"".join(struct.pack(">Hh", adv[i], 0) for i in range(nhm)) + b"".join(struct.pack(">h", v) for v in lsb_short)
    tabs = [table(b"cmap", cmap), table(b"glyf", glyf), table(b"head", head), table(b"hhea", hhea), table(b"hmtx", hmtx), table(b"loca", loca), table(b"maxp", maxp)]
    out = struct.pack(">IHHHH", 0x00010000, len(tabs), 0, 0, 0)
    off = 12 + 16 * len(tabs); body = b""
    for tag, data, ln in tabs:
        out += tag + struct.pack(">III", 0, off + len(body), ln); body += data
    return out + body
sq = lambda x0, y0, x1, y1: [(x0, y0, 1), (x1, y0, 1), (x1, y1, 1), (x0, y1, 1)]
G = [b"", glyph_simple([sq(0, 0, 500, 500)]), glyph_simple([[(0, 0, 1), (1000, 0, 1), (0, 1000, 1)]]),
     glyph_simple([[(0, 0, 1), (1000, 0, 1), (1000, 1000, 1), (500, 1500, 0), (0, 1000, 1)]]), composite(1, 500, 0), b"", b""]
# cmap format 4: segments (end, start, delta, rangeOffset): [0x20..0x20 -> 6], [0x41..0x44 -> 1..4], [0x45..0x46 by array], [0xFFFF]
segs = [(0x20, 0x20, 6 - 0x20), (0x44, 0x41, 1 - 0x41), (0x46, 0x45, 0), (0xFFFF, 0xFFFF, 1)]
n = len(segs)
glyph_ids = [1, 2]
sub = struct.pack(">HHH", 4, 0, 0)                      # format, length (fixed later), language
sub += struct.pack(">HHHH", n * 2, 0, 0, 0)
sub += b"".join(struct.pack(">H", s[0]) for s in segs) + struct.pack(">H", 0) + b"".join(struct.pack(">H", s[1]) for s in segs)
sub += b"".join(struct.pack(">h", s[2]) for s in segs)
# idRangeOffset of segment 2 points to the glyph array: it is after the 4 offsets: from the offset's own place: (n - 2) * 2 + 0 bytes ahead + the array start
ro = [0, 0, (n - 2) * 2 + 2 * 1 - 2 + 2, 0]
ro[2] = (n - 2) * 2                                      # the array follows the offsets: from offset i the distance is (n - i) * 2
sub += b"".join(struct.pack(">H", r) for r in ro) + b"".join(struct.pack(">H", g) for g in glyph_ids)
sub = sub[:2] + struct.pack(">H", len(sub)) + sub[4:]
cmapA = struct.pack(">HH", 0, 1) + struct.pack(">HHI", 3, 1, 12) + sub
fa = build(G, [500, 600, 700, 1000], 4, [0, 0, 0], 1000, 800, -200, cmapA, False)
# font B
GB = [b"", glyph_simple([sq(0, 0, 400, 800)]), glyph_simple([sq(0, 0, 200, 200)]), glyph_simple([sq(0, 0, 200, 200)])]
grp = [(0x0E01, 0x0E01, 1), (0x0E31, 0x0E31, 2), (0x0E48, 0x0E48, 3)]
s12 = struct.pack(">HHIII", 12, 0, 16 + 12 * len(grp), 0, len(grp)) + b"".join(struct.pack(">III", *g) for g in grp)
cmapB = struct.pack(">HH", 0, 1) + struct.pack(">HHI", 3, 10, 12) + s12
fb = build(GB, [800, 400, 400, 400], 4, [], 2000, 900, -300, cmapB, True)
for name, f in (("font_a", fa), ("font_b", fb)):
    sys.stdout.write('String %s() { return unhex("%s"); }\n' % (name, f.hex()))
