# Usage: python3 -I tests/lb6_collide_gen.py > tests/fixtures/collide_cases.txt   (a line: b|t FUNCTION ARGS = EXPECTED; b = true or false, t = a number)
# Cases for tests/collide_test.jex. The expected answers come from Python with exact fractions (fractions.Fraction: no rounding), each by a method other than the library's:
#   rect_rect: the overlap of the two intervals on each axis is positive;  circle_circle / point_circle: the distance by integers (squares of Fractions);
#   circle_rect: the distance to the nearest of the 4 edges (a point to a segment) or 0 inside;  segment_rect: the segment is cut by the 4 half planes (Liang-Barsky on Fractions);
#   segments: the two lines are solved as a linear system, parallel ones by the overlap of their projections;  ray_rect: the smallest t over the 4 edges, or 0 when the origin is inside.
# Most cases use whole numbers from -5 to 5 so that touching shapes are tried a lot; some use random decimals.
import random, sys
from fractions import Fraction as F
rnd = random.Random(31)
def num(whole):
    return F(rnd.randint(-5, 5)) if whole else F(rnd.uniform(-5, 5)).limit_denominator(1000)
def pos(whole):
    return F(rnd.randint(1, 4)) if whole else F(rnd.uniform(0.1, 4)).limit_denominator(1000)
def rr(a, b): return min(a[0] + a[2], b[0] + b[2]) - max(a[0], b[0]) > 0 and min(a[1] + a[3], b[1] + b[3]) - max(a[1], b[1]) > 0
def cc(a, b): return (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 < (a[2] + b[2]) ** 2
def d2_pt_seg(p, a, b):
    ab = (b[0] - a[0], b[1] - a[1]); ap = (p[0] - a[0], p[1] - a[1]); L = ab[0] ** 2 + ab[1] ** 2
    t = F(0) if L == 0 else max(F(0), min(F(1), (ap[0] * ab[0] + ap[1] * ab[1]) / L))
    q = (a[0] + t * ab[0], a[1] + t * ab[1]); return (p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2
def crect(c, r_, R):
    x, y, w, h = R; inside = x <= c[0] <= x + w and y <= c[1] <= y + h
    if inside: return True
    corners = [(x, y), (x + w, y), (x + w, y + h), (x, y + h)]
    d2 = min(d2_pt_seg(c, corners[i], corners[(i + 1) % 4]) for i in range(4))
    return d2 < r_ ** 2
def segrect(s, R):
    x, y, w, h = R; (x0, y0), (x1, y1) = s; dx, dy = x1 - x0, y1 - y0; lo, hi = F(0), F(1)
    for p, q in ((-dx, x0 - x), (dx, x + w - x0), (-dy, y0 - y), (dy, y + h - y0)):
        if p == 0:
            if q < 0: return False
        else:
            t = q / p
            if p < 0: lo = max(lo, t)
            else: hi = min(hi, t)
    return lo <= hi
def segseg(a, b):
    (ax, ay), (bx, by) = a; (cx, cy), (dx, dy) = b
    r = (bx - ax, by - ay); s = (dx - cx, dy - cy); den = r[0] * s[1] - r[1] * s[0]
    qp = (cx - ax, cy - ay)
    def pt_on(p, a_, b_):                                   # a point on a segment (also a segment of no length): the cross product is 0 and the point is inside the box of the segment
        e = (b_[0] - a_[0], b_[1] - a_[1]); w = (p[0] - a_[0], p[1] - a_[1])
        return e[0] * w[1] - e[1] * w[0] == 0 and min(a_[0], b_[0]) <= p[0] <= max(a_[0], b_[0]) and min(a_[1], b_[1]) <= p[1] <= max(a_[1], b_[1])
    if r == (0, 0): return pt_on(a[0], b[0], b[1])
    if s == (0, 0): return pt_on(b[0], a[0], a[1])
    if den != 0:
        t = (qp[0] * s[1] - qp[1] * s[0]) / den; u = (qp[0] * r[1] - qp[1] * r[0]) / den
        return 0 <= t <= 1 and 0 <= u <= 1
    if qp[0] * r[1] - qp[1] * r[0] != 0: return False          # parallel, not on one line
    # on one line: the projections on the longer axis overlap
    ax_ = 0 if abs(r[0]) + abs(s[0]) > 0 else 1
    a0, a1 = sorted((a[0][ax_], a[1][ax_])); b0, b1 = sorted((b[0][ax_], b[1][ax_]))
    return max(a0, b0) <= min(a1, b1)
def rayrect(o, d, R):
    x, y, w, h = R
    if d == (0, 0) or w <= 0 or h <= 0: return F(-1)
    if x <= o[0] <= x + w and y <= o[1] <= y + h: return F(0)
    best = None
    for (p, q) in (((x, y), (x + w, y)), ((x + w, y), (x + w, y + h)), ((x + w, y + h), (x, y + h)), ((x, y + h), (x, y))):
        e = (q[0] - p[0], q[1] - p[1]); den = d[0] * e[1] - d[1] * e[0]
        if den == 0: continue
        wv = (p[0] - o[0], p[1] - o[1]); t = (wv[0] * e[1] - wv[1] * e[0]) / den; u = (wv[0] * d[1] - wv[1] * d[0]) / den
        if t >= 0 and 0 <= u <= 1 and (best is None or t < best): best = t
    return F(-1) if best is None else best
def f(v): return repr(float(v))
out = []
for whole in (True, False):
    for _ in range(150 if whole else 80):
        A = (num(whole), num(whole), pos(whole), pos(whole)); B = (num(whole), num(whole), pos(whole), pos(whole))
        out.append('    b(rect_rect(%s), %s);' % (", ".join(f(v) for v in A + B), str(rr(A, B)).lower()))
        a = (num(whole), num(whole), pos(whole)); c = (num(whole), num(whole), pos(whole))
        out.append('    b(circle_circle(%s), %s);' % (", ".join(f(v) for v in a + c), str(cc(a, c)).lower()))
        cir = (num(whole), num(whole), pos(whole)); R = (num(whole), num(whole), pos(whole), pos(whole))
        out.append('    b(circle_rect(%s), %s);' % (", ".join(f(v) for v in cir + R), str(crect(cir[:2], cir[2], R)).lower()))
        P = (num(whole), num(whole))
        out.append('    b(point_rect(%s), %s);' % (", ".join(f(v) for v in P + R), str(R[0] <= P[0] < R[0] + R[2] and R[1] <= P[1] < R[1] + R[3]).lower()))
        out.append('    b(point_circle(%s), %s);' % (", ".join(f(v) for v in P + cir), str((P[0] - cir[0]) ** 2 + (P[1] - cir[1]) ** 2 < cir[2] ** 2).lower()))
        S = ((num(whole), num(whole)), (num(whole), num(whole)))
        out.append('    b(segment_rect(%s), %s);' % (", ".join(f(v) for p in S for v in p) + ", " + ", ".join(f(v) for v in R), str(segrect(S, R)).lower()))
        T = ((num(whole), num(whole)), (num(whole), num(whole)))
        out.append('    b(segments(%s), %s);' % (", ".join(f(v) for p in S + T for v in p), str(segseg(S, T)).lower()))
        o = (num(whole), num(whole)); d = (num(whole), num(whole))
        t = rayrect(o, d, R)
        out.append('    t(ray_rect(%s), %s);' % (", ".join(f(v) for v in o + d + R), f(t)))
for l in out:
    import re as _re
    m = _re.match(r"\s*(b|t)\((\w+)\((.*)\), (.*)\);", l)
    print("%s %s %s = %s" % (m.group(1), m.group(2), m.group(3).replace(",", ""), m.group(4)))
