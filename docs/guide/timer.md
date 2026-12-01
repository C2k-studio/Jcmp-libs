**Stopwatch, countdown, every**

```
Stopwatch s = Stopwatch::start();  i64 ms = s.ms();
Countdown c = Countdown::make(1500);  if c.done() { ... }
Every e = Every::make(100);  if e.tick() { ... }      // once per 100 ms
```
Monotonic time: the clock of the phone changing does not disturb it.
