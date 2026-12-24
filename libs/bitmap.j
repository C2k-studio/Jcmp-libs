// bitmap 0.1.0 -- a bit map for the author of a kernel: one bit for each page frame (or block, or id): set, clear, test, find a free run of a size and an alignment (first fit, lowest address), count, largest free run.   #import <bitmap>   (license: MPL-2.0)
//   using Bitmap;   // the short form: then write the calls without Bitmap::   (the full form Bitmap::name(...) always works)
//   Bitmap frames = Bitmap::make(32768);                 // 32768 frames of 4 KB = 128 MB; every bit is 0 (free)
//   frames.set_range(0, 256);                            // the kernel image and the tables are in use
//   i64 f = frames.alloc(4, 4);                          // 4 frames in a row, the first on a multiple of 4 (a DMA buffer of 16 KB aligned): the number of the first, or -1 when there is no such run; the bits are set
//   frames.free_run(f, 4);                               // give them back
//   frames.test(f)   frames.count_set()   frames.count_free()   frames.largest_run()   frames.first_clear(from)   frames.set(i)   frames.clear(i)
// The bits are kept 64 in a number; an index outside 0 .. n - 1 is refused (test says true, set / clear do nothing, a run that does not fit is not allocated). The search is first fit from the lowest index: the same
// calls always give the same frames, which is what a kernel test wants. free_run of bits that are not set is allowed (they stay clear); alloc of 0 frames gives -1.
// For a kernel: copy the idea (bits in an array of u64, a `first_clear` that skips full words) into the bare-metal code; this library runs in user space so that the logic can be tested before it is in the kernel.
#import <stdlib>

struct Bitmap {
    i64 n;
    i64[] words;
    bool made;

    static Bitmap make(i64 n) {
        Bitmap b;
        if n < 0 { n = 0; }
        b.n = n;
        b.words = arr(n / 64 + 2);
        for i = 0 < n / 64 + 1; i++ { b.words.push(0); }
        b.made = true;
        return b;
    }
    void free(self) { if !self.made { return; } self.made = false; self.words.free(); }
    i64 size(self) { return self.n; }
    bool test(self, i64 i) {
        if i < 0 || i >= self.n { return true; }
        return ((self.words[i / 64] >> (i % 64)) & 1) == 1;
    }
    void set(self, i64 i) { if i < 0 || i >= self.n { return; } self.words[i / 64] = self.words[i / 64] | (1 << (i % 64)); }
    void clear(self, i64 i) { if i < 0 || i >= self.n { return; } self.words[i / 64] = self.words[i / 64] & ((1 << (i % 64)) xor (0 - 1)); }
    void set_range(self, i64 start, i64 count) { for k = 0 < count; k++ { self.set(start + k); } }
    void free_run(self, i64 start, i64 count) { for k = 0 < count; k++ { self.clear(start + k); } }
    i64 count_set(self) { i64 c = 0; for i = 0 < self.n; i++ { if self.test(i) { c += 1; } } return c; }
    i64 count_free(self) { return self.n - self.count_set(); }
    // the first clear bit at or after `from`, or -1 (whole words that are full are skipped)
    i64 first_clear(self, i64 from) {
        if from < 0 { from = 0; }
        i64 i = from;
        while i < self.n {
            if i % 64 == 0 && self.words[i / 64] == (0 - 1) { i += 64; continue; }
            if !self.test(i) { return i; }
            i += 1;
        }
        return 0 - 1;
    }
    // `count` clear bits in a row, the first at a multiple of `align` (1 or more); they are set and the first is returned, or -1
    i64 alloc(self, i64 count, i64 align) {
        if count < 1 || align < 1 { return 0 - 1; }
        i64 start = 0;
        while start + count <= self.n {
            i64 f = self.first_clear(start);
            if f < 0 || f + count > self.n { return 0 - 1; }
            if f % align != 0 { start = f + (align - f % align); continue; }
            i64 k = 0;
            while k < count && !self.test(f + k) { k += 1; }
            if k == count { self.set_range(f, count); return f; }
            start = f + k + 1;
            if start % align != 0 { start = start + (align - start % align); }
        }
        return 0 - 1;
    }
    // the longest run of clear bits
    i64 largest_run(self) {
        i64 best = 0;
        i64 run = 0;
        for i = 0 < self.n; i++ { if self.test(i) { run = 0; } else { run += 1; if run > best { best = run; } } }
        return best;
    }
}
