// slab 0.1.0 -- memory in blocks of one size: take a block, give it back, take it again; no search, no gap, a wrong give is found.   #import <slab>   (license: MPL-2.0)
//   using Slab;   // the short form: then write the calls without Slab::   (the full form Slab::name(...) always works)
//   Slab s = Slab::make(3, 100);            // 100 blocks of 3 numbers (8 bytes each); all the memory is made at once and belongs to the Slab
//   i64 id = s.take();                      // the number of a free block (0 .. 99), or -1 when all are in use; the block is zeroed
//   i64^ b = s.ptr(id);   b[0] = 7;   b[2] = 9;                  // the block as numbers: b[0] .. b[2]  (the address is good until the Slab is freed)
//   bool ok = s.give(id);                   // false (and nothing changes) when id is not in use: a block that was given twice, or never taken, or a number outside 0 .. 99
//   s.used();   s.left();   s.capacity();
// The free blocks are a stack: the block that was given last is taken first (the same order every time: 0, 1, 2 ... at the start). Every call costs a few instructions and never allocates.
// A Slab is not safe for several threads at once (guard it with a Mutex or use one for each thread). A mistake of the caller (a block size under 1, a count under 1) stops the program with a message.
#import <stdlib>

struct Slab {
    i64 words;                       // numbers in a block
    i64 count;                       // blocks
    i64[] mem;                       // count * words numbers
    i64[] stack;                     // the free blocks (the numbers of them): the top is the next to take
    i64[] used_flag;                 // 1 while a block is in use
    i64 top;                         // the number of free blocks (the stack is stack[0 .. top - 1])

    void free(self) { self.mem.free(); self.stack.free(); self.used_flag.free(); }
    static void stop(String m) { Sys::panic(m.c()); }

    static Slab make(i64 words, i64 count) {
        if words < 1 || count < 1 { Slab::stop("Slab: a block has 1 number or more and there is 1 block or more"); }
        Slab s;
        s.words = words;
        s.count = count;
        s.mem = arr(words * count + 1);
        for i = 0 < words * count; i++ { s.mem.push(0); }
        s.stack = arr(count + 1);
        s.used_flag = arr(count + 1);
        for i = 0 < count; i++ { s.stack.push(count - 1 - i); s.used_flag.push(0); }       // the top is block 0
        s.top = count;
        return s;
    }

    i64 capacity(self) { return self.count; }
    i64 left(self) { return self.top; }
    i64 used(self) { return self.count - self.top; }

    // the number of a free block (zeroed), or -1
    i64 take(self) {
        if self.top == 0 { return 0 - 1; }
        self.top -= 1;
        i64 id = self.stack[self.top];
        self.used_flag[id] = 1;
        for i = 0 < self.words; i++ { self.mem[id * self.words + i] = 0; }
        return id;
    }

    // false when the block is not in use
    bool give(self, i64 id) {
        if id < 0 || id >= self.count { return false; }
        if self.used_flag[id] == 0 { return false; }
        self.used_flag[id] = 0;
        self.stack[self.top] = id;
        self.top += 1;
        return true;
    }

    bool in_use(self, i64 id) {
        if id < 0 || id >= self.count { return false; }
        return self.used_flag[id] == 1;
    }

    // the block as numbers; a block that is not in use gives a panic (a mistake of the caller)
    i64^ ptr(self, i64 id) {
        if id < 0 || id >= self.count || self.used_flag[id] == 0 { Slab::stop("Slab: ptr of a block that is not in use"); }
        return (i64^)@self.mem[id * self.words];
    }

    // all the blocks are free again (the ones that were taken are not valid any more)
    void reset(self) {
        self.top = 0;
        for i = 0 < self.count; i++ { self.stack[i] = self.count - 1 - i; self.used_flag[i] = 0; }
        self.top = self.count;
    }
}
