// threadpool 0.1.0 -- a few threads that stay alive and take jobs one after the other from a queue, so that a program does not start a thread for every job.   #import <threadpool>   (license: MPL-2.0)
//   using Threadpool;   // the short form: then write the calls without Threadpool::   (the full form Threadpool::name(...) always works)
//   void job(void^ arg) { i64 n = (i64)arg; ... }                // a job is a function of one argument (a number, or the address of your data)
//   Threadpool p = Threadpool::make(4, 64);                      // 4 threads, room for 64 waiting jobs
//   p.submit(job, (void^)7);                                     // true when the job was taken; it waits (the caller yields) while the queue is full; false after close()
//   p.wait();                                                    // returns when every job that was submitted has ended
//   p.close();                                                   // the jobs that are waiting are still done, then the threads end and are joined; the pool cannot be used again
// Jobs run in the order they were submitted, on whichever thread is free (a job that takes long does not hold the others). A job must not throw out of its function (catch inside); jobs share memory:
// guard shared data with <atomicx> or a Mutex. `Jobs::run` (the library jobs) is the better tool for "do n jobs now and be done"; this one is for work that keeps coming (a server, a loader).
// The queue is a ring of `capacity` places guarded by a spin lock (a short hold); an idle thread sleeps 1 ms between looks at the queue. At most 64 threads.
#import <stdlib>
#import <cpu>
#import <atomicx>

// the shared state (memory from Mem::alloc, so that the threads and the Threadpool value both reach it):
//   [0] lock  [1] head (next to take)  [2] tail (next free place)  [3] jobs not ended (queued or running)  [4] closed  [5] capacity  [6 ..] pairs: function, argument
void tpool_worker(void^ arg) {
    i64^ s = (i64^)arg;
    while true {
        i64 f = 0;
        i64 a = 0;
        while Atomicx::flag_set(@s[0]) { Thread::yield(); }
        if s[1] != s[2] {
            i64 at = s[1] % s[5];
            f = s[6 + at * 2];
            a = s[7 + at * 2];
            s[1] += 1;
        }
        Atomicx::store(@s[0], 0);
        if f != 0 {
            void(void^)^ job = (void(void^)^)f;
            job((void^)a);
            Atomicx::dec(@s[3]);
        } else {
            if Atomicx::load(@s[4]) != 0 && Atomicx::load(@s[3]) == 0 { return; }
            Thread::sleep(1);
        }
    }
}

struct Threadpool {
    i64[] st;                        // the shared memory (an array that the pool owns)
    i64^ state;                      // its first place
    Thread[] th;
    i64 n;
    bool joined;

    static Threadpool make(i64 threads, i64 capacity) {
        if threads < 1 { threads = 1; }
        if threads > 64 { threads = 64; }
        if capacity < 1 { capacity = 1; }
        Threadpool p;
        p.n = threads;
        p.joined = false;
        p.st = arr(6 + capacity * 2 + 2);
        for i = 0 < 6 + capacity * 2 + 2; i++ { p.st.push(0); }
        p.state = (i64^)@p.st[0];
        p.state[5] = capacity;
        p.th = arr(threads + 1);
        for k = 0 < threads; k++ { p.th.push(Thread::create(tpool_worker, (void^)p.state)); }
        return p;
    }

    // true when the job is in the queue; it waits for a free place; false after close()
    bool submit(self, void(void^)^ f, void^ arg) {
        while true {
            if Atomicx::load(@self.state[4]) != 0 { return false; }
            while Atomicx::flag_set(@self.state[0]) { Thread::yield(); }
            if self.state[2] - self.state[1] < self.state[5] {
                i64 at = self.state[2] % self.state[5];
                self.state[6 + at * 2] = (i64)f;
                self.state[7 + at * 2] = (i64)arg;
                self.state[2] += 1;
                Atomicx::inc(@self.state[3]);
                Atomicx::store(@self.state[0], 0);
                return true;
            }
            Atomicx::store(@self.state[0], 0);
            Thread::yield();
        }
        return false;
    }

    // the number of jobs that are waiting or running
    i64 pending(self) { return Atomicx::load(@self.state[3]); }

    // returns when every job that was submitted has ended
    void wait(self) {
        while Atomicx::load(@self.state[3]) != 0 { Thread::sleep(1); }
    }

    // no more jobs are taken; the ones waiting are done, then the threads end
    void close(self) {
        Atomicx::store(@self.state[4], 1);
        if !self.joined {
            for k = 0 < self.th.len; k++ { self.th[k].join(); }
            self.joined = true;
        }
    }

    // gives the memory back (call close() first: the threads must have ended)
    void free(self) {
        self.th.free();
        self.st.free();
    }
}
