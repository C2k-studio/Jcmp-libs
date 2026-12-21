# `<jobs>` — run many small jobs on several threads

Version 0.1.3 · source: [`libs/jobs.j`](../libs/jobs.j) · license MPL-2.0

## Install and use

```
jex install jobs        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove jobs         # take it away
```

In your program:

```
#import <jobs>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
jobs 0.1.3 -- run many small jobs on several threads.   #import <cpu>  #import <jobs>   (needs jexcmp 1.2.1.0; license: MPL-2.0)
using Jobs;   // the short form: then write the calls without Jobs::   (the full form Jobs::name(...) always works)
void work(void^ arg) { int i = (int)arg; ... }          // job number i (0 .. count-1)
Jobs::run(1000, 4, work);                                // 1000 jobs on 4 threads; returns when all are done; the calling thread works too
Jobs::run_all(1000, work);                               // the same with one thread a core (Jobs::cores())
Jobs are taken one by one from a shared counter, so slow and fast jobs balance by themselves.
A job must not throw out of its function (catch inside). The jobs share memory: guard shared data with Mutex or Atomic.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Jobs`

| call | gives | what it does |
|---|---|---|
| `Jobs::cores()` | `i64` | the number of cores this program may use |
| `Jobs::run(i64 count, i64 threads, void(void^)^ f)` | `void` | count jobs on `threads` threads (the caller is one of them) |
| `Jobs::run_all(i64 count, void(void^)^ f)` | `void` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `jobs_worker(void^ arg)` | `void` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
