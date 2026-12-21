// ring 0.1.2 -- a ring of fixed size: new things push out the oldest (the last lines of a log, the last positions of a player).   #import <ring>   (license: MPL-2.0)
//   using Ring;   // the short form: then write the calls without Ring::   (the full form Ring::name(...) always works)
//   Ring<String> log = Ring<String>::make(100);    log.push("door open");
//   log.size()      log.at(0)  (the oldest)      log.newest()      log.full()      log.clear()
#import <stdlib>

struct Ring<T> {
    T[] item;
    i64 cap;
    i64 head;           // the place of the oldest
    i64 count;

    void free(self) { self.item.free(); }

    static Ring<T> make(i64 cap) {
        Ring<T> r;
        i64 c = cap;
        if c < 1 { c = 1; }
        r.item = arr(c);
        r.item.resize(c);
        r.cap = c;
        r.head = 0;
        r.count = 0;
        return r;
    }
    void push(self, T v) {
        i64 at = (self.head + self.count) % self.cap;
        self.item[at] = v;
        if self.count < self.cap { self.count += 1; }
        else { self.head = (self.head + 1) % self.cap; }
    }
    i64 size(self) { return self.count; }
    bool full(self) { return self.count == self.cap; }
    // i from 0 (oldest) to size() - 1 (newest)
    T at(self, i64 i) {
        if i < 0 || i >= self.count { throw "ring: no such place"; }
        return self.item[(self.head + i) % self.cap];
    }
    T newest(self) { return self.at(self.count - 1); }
    void clear(self) { self.head = 0; self.count = 0; }
}
