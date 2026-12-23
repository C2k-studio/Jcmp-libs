// syncx 0.1.0 -- what threads use to wait for each other: a lock, a lock for many readers or one writer, a semaphore, a condition variable, a barrier, a run-once flag.   #import <syncx>   (license: MPL-2.0)
//   using Syncx;   // the short form: then write the calls without Syncx::   (the full form Syncx::name(...) always works)
//   i64 m = 0;   Syncx::lock(@m);   ... the work that one thread at a time may do ...   Syncx::unlock(@m);        // a lock is a whole number that is 0 when free: a global, or a place of an array both threads see
//   RwLock rw = RwLock::make();   rw.read_lock();   rw.read_unlock();   rw.write_lock();   rw.write_unlock();      // many readers together, or one writer alone; a waiting writer stops new readers
//   Semaphore s = Semaphore::make(3);   s.acquire();   s.release();   s.try_acquire();   s.value();                // at most 3 threads in a place
//   Condvar cv = Condvar::make();   Syncx::lock(@m);  while !ready { cv.wait(@m); }  Syncx::unlock(@m);   cv.notify_one();   cv.notify_all();   // wait for a change: always test the condition again in a loop
//   Barrier b = Barrier::make(4);   bool last = b.wait();                  // the threads wait until 4 have come; the last one gets true; the barrier can be used again
//   Once o = Once::make();   if o.first() { ... the setup, once in the whole program ... }
// All of them are built on the atomic operations of the std library: a thread that waits yields the processor (the lock) or sleeps 1 ms between looks (condition, semaphore, barrier). Nothing is fair: a thread that waits long
// may be passed. The values are shared by copies of the struct (they are arrays), so a copy of an RwLock is the same lock. A Mutex of the std library (<cpu>) is the better lock when you only need a lock.
#import <stdlib>
#import <cpu>

struct Syncx {
    // takes the lock (waits); the cell is 0 when free
    static void lock(i64^ m) {
        while Atomic::cas(m, 0, 1) != 0 { Thread::yield(); }
    }
    static bool try_lock(i64^ m) { return Atomic::cas(m, 0, 1) == 0; }
    static void unlock(i64^ m) { Atomic::swap(m, 0); }
}

struct RwLock {
    i64[] c;                  // [0] readers inside, [1] a writer is inside or waiting
    void free(self) { self.c.free(); }
    static RwLock make() { RwLock r; r.c = arr(2); r.c.push(0); r.c.push(0); return r; }
    void read_lock(self) {
        while true {
            if Atomic::add(@self.c[1], 0) == 0 {
                Atomic::add(@self.c[0], 1);
                if Atomic::add(@self.c[1], 0) == 0 { return; }
                Atomic::add(@self.c[0], 0 - 1);
            }
            Thread::yield();
        }
    }
    void read_unlock(self) { Atomic::add(@self.c[0], 0 - 1); }
    void write_lock(self) {
        while Atomic::cas(@self.c[1], 0, 1) != 0 { Thread::yield(); }
        while Atomic::add(@self.c[0], 0) != 0 { Thread::yield(); }
    }
    void write_unlock(self) { Atomic::swap(@self.c[1], 0); }
}

struct Semaphore {
    i64[] c;                  // [0] the free places
    void free(self) { self.c.free(); }
    static Semaphore make(i64 n) { Semaphore s; s.c = arr(1); if n < 0 { n = 0; } s.c.push(n); return s; }
    bool try_acquire(self) {
        i64 v = Atomic::add(@self.c[0], 0);
        while v > 0 {
            i64 seen = Atomic::cas(@self.c[0], v, v - 1);
            if seen == v { return true; }
            v = seen;
        }
        return false;
    }
    void acquire(self) { while !self.try_acquire() { Thread::yield(); } }
    // gives one place back
    void release(self) { Atomic::add(@self.c[0], 1); }
    i64 value(self) { return Atomic::add(@self.c[0], 0); }
}

struct Condvar {
    i64[] c;                  // [0] a number that goes up at notify_all, [1] threads waiting, [2] wake-ups that notify_one gave
    void free(self) { self.c.free(); }
    static Condvar make() { Condvar v; v.c = arr(3); v.c.push(0); v.c.push(0); v.c.push(0); return v; }
    // lets the lock `m` go, waits for a notify, takes the lock again. A wake-up may come with no change (test the condition in a loop).
    void wait(self, i64^ m) {
        i64 g = Atomic::add(@self.c[0], 0);
        Atomic::add(@self.c[1], 1);
        Syncx::unlock(m);
        while true {
            if Atomic::add(@self.c[0], 0) != g { break; }
            i64 p = Atomic::add(@self.c[2], 0);
            if p > 0 && Atomic::cas(@self.c[2], p, p - 1) == p { break; }
            Thread::sleep(1);
        }
        Atomic::add(@self.c[1], 0 - 1);
        Syncx::lock(m);
    }
    void notify_one(self) { if Atomic::add(@self.c[1], 0) > Atomic::add(@self.c[2], 0) { Atomic::add(@self.c[2], 1); } }
    void notify_all(self) { Atomic::add(@self.c[0], 1); }
}

struct Barrier {
    i64[] c;                  // [0] threads to wait for, [1] arrived, [2] the round
    void free(self) { self.c.free(); }
    static Barrier make(i64 n) { Barrier b; b.c = arr(3); if n < 1 { n = 1; } b.c.push(n); b.c.push(0); b.c.push(0); return b; }
    // true for the thread that came last
    bool wait(self) {
        i64 round = Atomic::add(@self.c[2], 0);
        i64 k = Atomic::add(@self.c[1], 1) + 1;
        if k == self.c[0] {
            Atomic::swap(@self.c[1], 0);
            Atomic::add(@self.c[2], 1);
            return true;
        }
        while Atomic::add(@self.c[2], 0) == round { Thread::sleep(1); }
        return false;
    }
}

struct Once {
    i64[] c;
    void free(self) { self.c.free(); }
    static Once make() { Once o; o.c = arr(1); o.c.push(0); return o; }
    // true for the first thread that asks, false for every other, ever
    bool first(self) { return Atomic::cas(@self.c[0], 0, 1) == 0; }
}
