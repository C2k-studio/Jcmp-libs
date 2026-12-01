**The things done to a list again and again**

```
i64[] a = Lists::range(1, 6);                     // 1 2 3 4 5
Lists::sum(a)  Lists::min(a)  Lists::max(a)  Lists::average(a)
Lists::index_of(a, 3)  Lists::has(a, 3)  Lists::count(a, 3)
Lists::reverse(a);  Lists::shuffle(a, 42);        // in place; the same seed, the same order
i64[] u = Lists::unique(a);  i64 at = Lists::search(sorted, 7);
String s = Lists::join(words, ", ");  Lists::join_ints(a, " ");
```
Test of the six libraries below: `t684_general_libs`.
