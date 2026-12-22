# Cases for tests/mathx_test.jex: Python's math module and pow() decide. A line: NAME args... EXPECT ("i" lines are whole numbers, "d" lines are decimals with 15 digits).
# Usage: python3 -I tests/lb7_mathx_gen.py > tests/fixtures/mathx_cases.txt
import math, random
rnd = random.Random(12)
out = []
I = lambda name, *a: out.append("i %s %s" % (name, " ".join(map(str, a))))
def ii(name, args, r): out.append("i %s %s %s" % (name, " ".join(map(str, args)), r))
def dd(name, args, r): out.append("d %s %s %.15f" % (name, " ".join("%.15f" % a for a in args), r))
for _ in range(60):
    a = rnd.randrange(-10**9, 10**9); b = rnd.randrange(-10**9, 10**9)
    ii("gcd", (a, b), math.gcd(a, b))
    l = abs(a * b) // math.gcd(a, b) if a and b else 0
    ii("lcm", (a, b), l if l <= 2**63 - 1 else -1)
for n in [0, 1, 2, 3, 4, 15, 16, 17, 99, 10**6, 10**12, 2**31 - 1, 2**40, 2**62 - 1, 2**62, 9223372036854775807 // 4, 4611686018427387903] + [rnd.randrange(2, 2**62) for _ in range(30)]:
    ii("isqrt", (n,), math.isqrt(n))
def isp(n):
    if n < 2: return False
    for p in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        if n % p == 0: return n == p
    d = n - 1; s = 0
    while d % 2 == 0: d //= 2; s += 1
    for a in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        x = pow(a, d, n)
        if x in (1, n - 1): continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1: break
        else: return False
    return True
primes = [2, 3, 5, 97, 7919, 1000000007, 998244353, 2**31 - 1, 2**61 - 1, 4611686018427387847]
comps = [0, 1, 4, 561, 1105, 1729, 2047, 3215031751, 3825123056546413051, 2**31 + 1, 1000000007 * 998244353, 2**61 - 3 if not isp(2**61 - 3) else 2**61 - 5, 4611686018427387903]
for n in primes + comps + [rnd.randrange(2, 10**12) for _ in range(40)] + [-7, -1]:
    ii("is_prime", (n,), 1 if isp(n) else 0)
for n in [0, 1, 2, 3, 13, 14, 100, 1000, 10**9, 10**12]:
    m = n + 1
    while not isp(m): m += 1
    ii("next_prime", (n,), m)
for n in [2, 12, 97, 360, 1001, 65536, 10**9 + 7, 600851475143, 999999999989 * 3, 2**40, 1000000016000000063 // 1]:
    f = []; x = n; p = 2
    while p * p <= x:
        while x % p == 0: f.append(p); x //= p
        p += 1 if p == 2 else 2
        if p > 2000000: break
    if x > 1: f.append(x)
    if n < 10**13: out.append("f prime_factors %d %s" % (n, ",".join(map(str, f))))
for _ in range(50):
    m = rnd.randrange(1, 2**62); b = rnd.randrange(-2**62, 2**62); e = rnd.randrange(0, 2**40)
    ii("mod_pow", (b, e, m), pow(b, e, m))
for _ in range(40):
    m = rnd.randrange(2, 10**9); a = rnd.randrange(-10**9, 10**9)
    try: r = pow(a, -1, m)
    except ValueError: r = -1
    ii("mod_inv", (a, m), r)
for n in range(-1, 24): ii("factorial", (n,), math.factorial(n) if 0 <= n <= 20 else -1)
for n, k in [(5, 2), (52, 5), (60, 30), (62, 31), (66, 33), (67, 33), (100, 3), (100, 97), (0, 0), (5, 6), (5, 0), (-1, 2), (10, -1), (1000, 2), (68, 34)]:
    r = math.comb(n, k) if n >= 0 and k >= 0 else -1
    ii("comb", (n, k), r if r <= 2**63 - 1 else -1)
for n, k in [(10, 3), (20, 20), (21, 21), (5, 6), (0, 0), (100, 2), (25, 10), (30, 15)]:
    r = math.perm(n, k); ii("perm", (n, k), r if r <= 2**63 - 1 else -1)
a, b = 0, 1
fibs = []
for n in range(0, 95): fibs.append(a); a, b = b, a + b
for n in [-1, 0, 1, 2, 10, 50, 90, 92, 93]: ii("fib", (n,), fibs[n] if 0 <= n <= 92 else -1)
for _ in range(30):
    a = rnd.randrange(-100, 100); b = rnd.choice([x for x in range(-9, 10) if x])
    ii("floor_div", (a, b), a // b); ii("floor_mod", (a, b), a % b)
xs = [-8.5, -3.0, -1.5, -0.75, -0.1, -1e-3, 0.0, 1e-3, 0.1, 0.5, 1.0, 1.5, 2.0, 2.4, 2.6, 3.0, 5.0, 8.5, 12.0]
for x in xs:
    dd("erf", (x,), math.erf(x)); dd("erfc", (x,), math.erfc(x))
    dd("log1p", (x,), math.log1p(x) if x > -1 else float('nan')) if x > -1 else None
    dd("expm1", (x,), math.expm1(x)); dd("asinh", (x,), math.asinh(x)); dd("sinc", (x,), 1.0 if x == 0 else math.sin(math.pi * x) / (math.pi * x))
    if x >= 1: dd("acosh", (x,), math.acosh(x))
    if -1 < x < 1: dd("atanh", (x,), math.atanh(x))
for x in [0.1, 0.5, 1.0, 1.5, 2.0, 3.7, 5.0, 5.5, 10.0, 20.5, 30.0, 100.5, 171.0, -0.5, -1.5, -2.5]:
    if x <= 30: dd("gamma", (x,), math.gamma(x))
    dd("lgamma", (x,), math.lgamma(x))
for x in [-6.0, -2.0, -0.5, 0.0, 1.0, 3.5, 7.0]:
    dd("normal_cdf", (x, 1.0, 2.0), 0.5 * math.erfc(-(x - 1.0) / (2.0 * math.sqrt(2))))
    dd("normal_pdf", (x, 1.0, 2.0), math.exp(-0.5 * ((x - 1) / 2) ** 2) / (2 * math.sqrt(2 * math.pi)))
for p in [1e-9, 0.001, 0.025, 0.1, 0.5, 0.9, 0.975, 0.999, 1 - 1e-9]:
    from statistics import NormalDist
    dd("normal_quantile", (p, 10.0, 3.0), NormalDist(10.0, 3.0).inv_cdf(p))
print("\n".join(out))
