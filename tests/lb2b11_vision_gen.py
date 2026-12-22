# Cases for tests/vision_test.jex. Pillow and numpy are the independent references: Pillow converts RGBA to grey and enlarges with its bilinear filter; numpy makes the box blur, the 3 x 3
# correlation, the Sobel edges, the histogram, the threshold of Otsu (the definition: the t that makes the variance between the two classes biggest, the smallest t on a tie), the integral image
# and the sums of boxes. The detector is checked by a Python version of the rule written in the head of vision.j (windows, the evaluation of the Haar features by numpy, the grouping of the
# overlapping boxes). Usage: python3 -I tests/lb2b11_vision_gen.py > scratch/data_vision.txt
import numpy as np, sys
from PIL import Image
def lcg(n, seed):
    s = seed; out = []
    for _ in range(n):
        s = (s * 1103515245 + 12345) & 0x7fffffff
        out.append((s >> 8) % 256)
    return out
def lst(a): return 'il("' + ",".join(str(int(x)) for x in np.asarray(a).reshape(-1)) + '")'
out = []
def pad(a): return np.pad(a, 1, mode="edge")
# grey: Pillow
w, h = 7, 5
rgba = np.array(lcg(w * h * 4, 3), dtype=np.uint8).reshape(h, w, 4)
im = Image.fromarray(rgba, "RGBA"); g = np.array(im.convert("L"))
out.append('String grey_px() { return unhex("%s"); }' % rgba.tobytes().hex())
out.append('i64[] grey_want() { return %s; }' % lst(g))
# a grey picture for the other cases: 9 x 7
gw, gh = 9, 7
G = np.array(lcg(gw * gh, 11), dtype=np.int64).reshape(gh, gw)
out.append('i64[] pic() { return %s; }' % lst(G))
# resize: Pillow bilinear (enlarging), and the same size
for nw, nh in ((17, 13), (12, 9), (9, 7)):
    r = np.array(Image.fromarray(G.astype(np.uint8), "L").resize((nw, nh), Image.BILINEAR))
    out.append('i64[] resize_%d_%d() { return %s; }' % (nw, nh, lst(r)))
# blur r = 1, 2 (mean with the border repeated, rounded half up)
for r in (1, 2):
    n = 2 * r + 1; P = np.pad(G, r, mode="edge"); o = np.zeros_like(G)
    for y in range(gh):
        for x in range(gw): o[y, x] = (P[y:y + n, x:x + n].sum() + n * n // 2) // (n * n)
    out.append('i64[] blur_%d() { return %s; }' % (r, lst(o)))
# convolve3: a sharpen kernel, divided by 1 and bias 0; an emboss with div 2 and bias 128; a negative divisor
P = pad(G)
def conv(k, div, bias):
    o = np.zeros_like(G)
    for y in range(gh):
        for x in range(gw):
            s = int((P[y:y + 3, x:x + 3] * np.array(k).reshape(3, 3)).sum())
            o[y, x] = min(255, max(0, s // div + bias))
    return o
out.append('i64[] k_sharp() { return il("0,-1,0,-1,5,-1,0,-1,0"); }')
out.append('i64[] conv_sharp() { return %s; }' % lst(conv([0, -1, 0, -1, 5, -1, 0, -1, 0], 1, 0)))
out.append('i64[] k_emboss() { return il("-2,-1,0,-1,1,1,0,1,2"); }')
out.append('i64[] conv_emboss() { return %s; }' % lst(conv([-2, -1, 0, -1, 1, 1, 0, 1, 2], 2, 128)))
out.append('i64[] conv_neg() { return %s; }' % lst(conv([0, 0, 0, 0, 1, 0, 0, 0, 0], 3, 0) * 0 + np.array([[min(255, max(0, int(G[y, x]) // 3)) for x in range(gw)] for y in range(gh)])))
# edges
gx = np.zeros_like(G); gy = np.zeros_like(G)
for y in range(gh):
    for x in range(gw):
        b = P[y:y + 3, x:x + 3]
        gx[y, x] = (b[0, 2] + 2 * b[1, 2] + b[2, 2]) - (b[0, 0] + 2 * b[1, 0] + b[2, 0])
        gy[y, x] = (b[2, 0] + 2 * b[2, 1] + b[2, 2]) - (b[0, 0] + 2 * b[0, 1] + b[0, 2])
out.append('i64[] edges_want() { return %s; }' % lst(np.minimum(255, np.abs(gx) + np.abs(gy))))
# histogram, Otsu
out.append('i64[] hist_want() { return %s; }' % lst(np.bincount(G.reshape(-1), minlength=256)))
def otsu(a):
    h = np.bincount(a.reshape(-1), minlength=256); tot = h.sum(); best = -1; bt = 0
    for t in range(256):
        w0 = h[:t + 1].sum(); w1 = tot - w0
        if w0 == 0 or w1 == 0: continue
        m0 = (np.arange(t + 1) * h[:t + 1]).sum() / w0; m1 = (np.arange(t + 1, 256) * h[t + 1:]).sum() / w1
        v = w0 * w1 * (m0 - m1) ** 2
        if v > best: best = v; bt = t
    return bt
bimodal = np.array([20] * 30 + [22] * 20 + [200] * 25 + [210] * 25, dtype=np.int64).reshape(10, 10)
out.append('i64[] bimodal() { return %s; }' % lst(bimodal))
out.append('i64 otsu_pic() { return %d; }\ni64 otsu_bimodal() { return %d; }' % (otsu(G), otsu(bimodal)))
# integral and sums of boxes
II = np.zeros((gh + 1, gw + 1), dtype=np.int64); II[1:, 1:] = G.cumsum(0).cumsum(1)
out.append('i64[] integral_want() { return %s; }' % lst(II))
rng = np.random.RandomState(4); boxes = []
for _ in range(30):
    x = int(rng.randint(-3, gw)); y = int(rng.randint(-3, gh)); bw = int(rng.randint(0, 8)); bh = int(rng.randint(0, 8))
    x0, y0, x1, y1 = max(x, 0), max(y, 0), min(x + bw, gw), min(y + bh, gh)
    s = int(G[y0:y1, x0:x1].sum()) if x1 > x0 and y1 > y0 else 0
    boxes.append((x, y, bw, bh, s))
out.append('i64[] boxes() { return %s; }' % lst([v for b in boxes for v in b]))
sys.stdout.write("\n".join(out) + "\n")

# ---- the cascade and the detector: the reference follows the rule written in the head of vision.j, with numpy
CASCADE = """# a window of 8 x 8: a dark left half and a bright right half, with the top and the bottom alike
cascade 8 8
stage 0.5 1
weak 0.5 0 1 2
0 0 4 8 -1
4 0 4 8 1
stage 0.5 2
weak 0.3 1 0 2
0 0 8 4 1
0 4 8 4 -1
weak 0.0 0.2 0.2 1
0 0 8 8 1
"""
stages = [(0.5, [(0.5, 0.0, 1.0, [(0, 0, 4, 8, -1.0), (4, 0, 4, 8, 1.0)])]),
          (0.5, [(0.3, 1.0, 0.0, [(0, 0, 8, 4, 1.0), (0, 4, 8, 4, -1.0)]), (0.0, 0.2, 0.2, [(0, 0, 8, 8, 1.0)])])]
def rnd(x, sc): return int(np.floor(x * sc + 0.5))
def window_ok(img, I, S, x, y, sc):
    ww = rnd(8, sc); wh = rnd(8, sc); area = float(ww * wh)
    def box(I, bx, by, bw, bh):
        h, w = img.shape; x0, y0, x1, y1 = max(bx, 0), max(by, 0), min(bx + bw, w), min(by + bh, h)
        if x1 <= x0 or y1 <= y0: return 0
        return int(I[y1, x1] - I[y0, x1] - I[y1, x0] + I[y0, x0])
    mean = box(I, x, y, ww, wh) / area; var = box(S, x, y, ww, wh) / area - mean * mean
    if var <= 1.0: return False
    sd = np.sqrt(var)
    for thr_s, weaks in stages:
        total = 0.0
        for fthr, left, right, rects in weaks:
            v = 0.0
            for rx, ry, rw, rh, wt in rects: v += wt * box(I, x + rnd(rx, sc), y + rnd(ry, sc), rnd(rw, sc), rnd(rh, sc))
            v = v / (area * sd)
            total += left if v < fthr else right
        if total < thr_s: return False
    return True
def overlap_big(a, b):
    x0, y0 = max(a[0], b[0]), max(a[1], b[1]); x1, y1 = min(a[0] + a[2], b[0] + b[2]), min(a[1] + a[3], b[1] + b[3])
    if x1 <= x0 or y1 <= y0: return False
    return (x1 - x0) * (y1 - y0) * 2 > min(a[2] * a[3], b[2] * b[3])
def group(rs, neigh):
    n = len(rs); label = list(range(n)); changed = True
    while changed:
        changed = False
        for i in range(n):
            for j in range(i + 1, n):
                if label[i] != label[j] and overlap_big(rs[i], rs[j]):
                    frm, to = label[j], label[i]
                    if frm < to: to, frm = frm, label[i]
                    for k in range(n):
                        if label[k] == frm: label[k] = to; changed = True
    out = []
    for l in range(n):
        m = [rs[i] for i in range(n) if label[i] == l]; c = len(m)
        if c > neigh and c > 0: out.append(tuple((sum(r[k] for r in m) + c // 2) // c for k in range(4)))
    return out
def detect_ref(img, scale, neigh, min_size):
    h, w = img.shape
    I = np.zeros((h + 1, w + 1), dtype=np.int64); I[1:, 1:] = img.cumsum(0).cumsum(1)
    S = np.zeros((h + 1, w + 1), dtype=np.int64); S[1:, 1:] = (img * img).cumsum(0).cumsum(1)
    sc = 1.0
    if min_size > 8: sc = min_size / 8.0
    found = []
    while True:
        ww = rnd(8, sc); wh = rnd(8, sc)
        if ww > w or wh > h: break
        step = max(1, ww // 12); y = 0
        while y + wh <= h:
            x = 0
            while x + ww <= w:
                if window_ok(img, I, S, x, y, sc): found.append((x, y, ww, wh))
                x += step
            y += step
        sc *= scale
    return group(found, neigh)
def plant(img, x, y, size):
    half = size // 2
    img[y:y + size, x:x + half] = 10; img[y:y + size, x + half:x + size] = 200
imgA = np.full((24, 32), 50, dtype=np.int64); plant(imgA, 8, 4, 8)
imgB = np.full((30, 40), 50, dtype=np.int64); plant(imgB, 2, 3, 8); plant(imgB, 20, 10, 16)
imgC = np.array(lcg(24 * 32, 7), dtype=np.int64).reshape(24, 32)
imgD = np.full((24, 32), 80, dtype=np.int64)
cases = []
for name, im in (("A", imgA), ("B", imgB), ("C", imgC), ("D", imgD)):
    for scale, neigh, ms in ((1.25, 0, 8), (1.25, 3, 8), (2.0, 1, 8), (1.5, 0, 12)):
        res = detect_ref(im, scale, neigh, ms)
        cases.append('    detect_case("%s", %s, %d, %d, %s, %d, %d, "%s");' % (name, "img_" + name + "()", im.shape[1], im.shape[0], repr(scale), neigh, ms, ";".join("%d,%d,%d,%d" % r for r in res)))
for name, im in (("A", imgA), ("B", imgB), ("C", imgC), ("D", imgD)):
    out2 = 'i64[] img_%s() { return %s; }' % (name, lst(im))
    sys.stdout.write(out2 + "\n")
sys.stdout.write('String cascade_text() { return unhex("%s"); }\n' % CASCADE.encode().hex())
sys.stdout.write("// DETECT\n" + "\n".join(cases) + "\n")
