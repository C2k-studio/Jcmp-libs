// pool 0.1.2 -- memory without an OS: blocks taken in a row from a range of addresses, all given back at once (no free of one block).   #import <pool>
//   using Pool;   // the short form: then write the calls without Pool::   (the full form Pool::name(...) always works)
//
//   #target virt { entry 0x40000000; ram 0x40100000 1M; stack 64K; heap 256K; }
//   #import <pool>
//   int main() {
//       Pool p;
//       p.init(TARGET_HEAP_START, TARGET_HEAP_SIZE);        // the range that the heap line of the target keeps
//       int^ a = (int^)p.take(40);                           // 8-byte aligned, zeroed, or null when the pool is full
//       p.reset();                                           // everything is free again
//       return 0;
//   }
//
// Same use as Arena (the core library) but over a range that you give: it asks nobody for memory.

struct Pool {
    i64 base;
    i64 size;
    i64 used;

    fnv init(self, i64 start, i64 bytes) {
        self.base = start;
        self.size = bytes;
        self.used = 0;
    }

    void^ take(self, i64 bytes) {
        if bytes < 0 { return null; }                        // a negative size would move `used` back
        i64 n = (bytes + 7) / 8 * 8;
        if self.used + n > self.size { return null; }
        i64^ p = (i64^)(self.base + self.used);
        i64 w = 0;
        while w < n / 8 { p[w] = 0; w += 1; }
        self.used += n;
        return (void^)p;
    }

    fnv reset(self) { self.used = 0; }

    i64 left(self) { return self.size - self.used; }
}

