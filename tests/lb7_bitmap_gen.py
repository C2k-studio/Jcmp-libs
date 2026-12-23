# Cases for tests/bitmap_test.jex: a model with a plain Python list of booleans plays random scripts (alloc with sizes and alignments, free_run, set_range, test) and writes every answer.
# A line: script SIZE then ops "aCOUNT:ALIGN" "fSTART:COUNT" "sSTART:COUNT" "tI" "l" (largest run) "c" (count set) and, after "|", the answers.
import random, sys
rnd = random.Random(23)
for size in (10, 64, 65, 200, 1000, 130):
    bits = [False] * size; ops = []; ans = []
    for _ in range(300):
        k = rnd.choice("aaaffsttlc")
        if k == "a":
            cnt, al = rnd.choice([1, 1, 2, 3, 4, 8, 16, 70]), rnd.choice([1, 1, 2, 4, 8, 64])
            ops.append("a%d:%d" % (cnt, al)); r = -1
            start = 0
            while start + cnt <= size:
                if start % al == 0 and not any(bits[start:start + cnt]): r = start; break
                start += 1
            if r >= 0:
                for i in range(r, r + cnt): bits[i] = True
            ans.append(r)
        elif k == "f":
            st, cnt = rnd.randrange(-3, size + 3), rnd.randrange(0, 20); ops.append("f%d:%d" % (st, cnt))
            for i in range(st, st + cnt):
                if 0 <= i < size: bits[i] = False
            ans.append(0)
        elif k == "s":
            st, cnt = rnd.randrange(-3, size + 3), rnd.randrange(0, 20); ops.append("s%d:%d" % (st, cnt))
            for i in range(st, st + cnt):
                if 0 <= i < size: bits[i] = True
            ans.append(0)
        elif k == "t":
            i = rnd.randrange(-3, size + 3); ops.append("t%d" % i); ans.append(1 if (i < 0 or i >= size or bits[i]) else 0)
        elif k == "l":
            ops.append("l"); best = run = 0
            for b in bits:
                run = 0 if b else run + 1; best = max(best, run)
            ans.append(best)
        else:
            ops.append("c"); ans.append(sum(bits))
    print("script %d %s | %s" % (size, " ".join(ops), " ".join(map(str, ans))))
