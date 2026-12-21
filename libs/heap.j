// heap 0.1.1 -- alloc and free on a machine without an OS: blocks of any size from the heap range of a #target, and free one at a time (first fit, neighbours are joined).   #import <heap>
//   using Heap;   // the short form: then write the calls without Heap::   (the full form Heap::name(...) always works)
//
//   #target virt { entry 0x40000000; ram 0x40100000 1M; stack 64K; heap 0.1.0K; }
//   #import <heap>
//   fn main() {
//       i64^ a = (i64^)Heap::alloc(80);          // zeroed, 16-byte aligned, or null when nothing fits
//       Heap::free((void^)a);
//       return 0;
//   }
//
// It asks nobody for memory and calls nothing: the first alloc takes the range of the heap line of the target (TARGET_HEAP_START, TARGET_HEAP_SIZE); Heap::init(start, bytes) takes another.
// A block has a header of 16 bytes in front of it (its size and whether it is used). <pool> is smaller and faster when everything is given back at once.

i64 __heap_first;
i64 __heap_end;

struct Heap {
    static fnv init(i64 start, i64 bytes) {
        start = (start + 15) / 16 * 16;
        bytes = bytes / 16 * 16;
        if bytes < 32 { __heap_first = 0; __heap_end = 0; return; }
        __heap_first = start;
        __heap_end = start + bytes;
        i64^ h = (i64^)start;
        h[0] = bytes - 16;
        h[1] = 0;
    }

    static fnv ensure() {
        if __heap_first == 0 { Heap::init(TARGET_HEAP_START, TARGET_HEAP_SIZE); }
    }

    static void^ alloc(i64 n) {
        Heap::ensure();
        if __heap_first == 0 { return null; }
        n = (n + 15) / 16 * 16;
        if n == 0 { n = 16; }
        i64 at = __heap_first;
        while at < __heap_end {
            i64^ h = (i64^)at;
            i64 size = h[0];
            if h[1] == 0 && size >= n {
                if size >= n + 32 {                       // cut the rest into a free block of its own
                    i64^ rest = (i64^)(at + 16 + n);
                    rest[0] = size - n - 16;
                    rest[1] = 0;
                    h[0] = n;
                }
                h[1] = 1;
                i64^ p = (i64^)(at + 16);
                i64 w = 0;
                while w < h[0] / 8 { p[w] = 0; w += 1; }
                return (void^)p;
            }
            at = at + 16 + size;
        }
        return null;
    }

    static fnv free(void^ p) {
        if p == null || __heap_first == 0 { return; }
        i64^ h = (i64^)((i64)p - 16);
        h[1] = 0;
        // neighbours that are free join: one pass over the blocks
        i64 at = __heap_first;
        while at < __heap_end {
            i64^ a = (i64^)at;
            i64 next = at + 16 + a[0];
            if a[1] == 0 && next < __heap_end {
                i64^ b = (i64^)next;
                if b[1] == 0 {
                    a[0] = a[0] + 16 + b[0];
                    continue;
                }
            }
            at = next;
        }
    }

    // the bytes that can still be taken, in all the free blocks together
    static i64 left() {
        Heap::ensure();
        i64 total = 0;
        i64 at = __heap_first;
        while __heap_first != 0 && at < __heap_end {
            i64^ h = (i64^)at;
            if h[1] == 0 { total += h[0]; }
            at = at + 16 + h[0];
        }
        return total;
    }
}

