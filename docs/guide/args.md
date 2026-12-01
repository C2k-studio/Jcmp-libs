**The command line of a tool**

```
Args a = Args::parse(Env::args());
bool v = a.flag("-v");  String out = a.value("-o", "a.out");  i64 n = a.number("-n", 10);
a.words                               // the plain words that are left
```
Ask for the options (`value`, `number`) before you read `words`.
