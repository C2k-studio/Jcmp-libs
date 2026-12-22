# Cases for tests/slab_test.jex: a Python model of the policy in the head of slab.j (a stack of free blocks: 0, 1, 2 ... at the start, the block given last is taken first; a give of a block that
# is not in use is refused) runs 3 scripts of random takes and gives, and writes each answer. A line: script CAPACITY then ops "t" (take) or "gN" (give N) and the expected results.
import random, sys
rnd = random.Random(15)
for cap, n in ((5, 400), (32, 1500), (1, 60)):
    stack = list(range(cap - 1, -1, -1)); used = set(); ops = []; exp = []
    for _ in range(n):
        if rnd.random() < 0.55:
            ops.append("t")
            if stack: b = stack.pop(); used.add(b); exp.append(str(b))
            else: exp.append("-1")
        else:
            b = rnd.choice(list(used)) if used and rnd.random() < 0.8 else rnd.randint(-2, cap + 2)
            ops.append("g%d" % b)
            if b in used: used.discard(b); stack.append(b); exp.append("1")
            else: exp.append("0")
    print("script", cap, " ".join(ops), "|", " ".join(exp))
