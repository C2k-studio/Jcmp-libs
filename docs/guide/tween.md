**A value that moves over time**

```
Tween t = Tween::make(0.0, 100.0, 500);  t.curve = 2;      // slow end
t.step(dt_ms);  x = t.value();  if t.done() { ... }
t.back_and_forth(true);                                    // for ever: blink, float
```
