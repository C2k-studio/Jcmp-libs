# kvstore 0.1.0

A small key-value store in one file (an append-only log).

`#import <kvstore>` (MPL-2.0)

## Calls

| Call | What it does |
|---|---|
| `Kv::open(String path) -> Kv` | opens or makes the file; check `ok`. Fields `damaged` (records skipped), `dropped` (bytes cut from the end) |
| `kv.put(key, value) -> bool` | false if refused or not written |
| `kv.get(key) -> Option<String>` | `Some(value)` or `None` |
| `kv.has(key) -> bool` | is the key there |
| `kv.remove(key) -> bool` | true if it was there and the removal was written |
| `kv.keys() -> String[]` | all keys, sorted |
| `kv.count()`, `kv.size()` | number of keys, bytes of the log |
| `kv.compact() -> bool` | writes only the live records to a new file and replaces the old one |
| `kv.close()` | frees the memory; also done at the end of the block |

`Kv` frees itself: it is moved, not copied; pass `@kv` to functions.

## Example

```
// remember how many times this program ran (writes /tmp/kvstore_example.kv)
#import <stdlib>
#import <kvstore>

fnv main() {
    Kv kv = Kv::open("/tmp/kvstore_example.kv");
    if !kv.ok { jout << "cannot open the store\n"; return; }
    Option<String> old = kv.get("runs");
    i64 runs = 1;
    switch old {
        Option::Some(text): { runs = text.to_int() + 1; }
        Option::None: { }
    }
    kv.put("runs", stg(runs));
    kv.put("theme", "dark");
    jout << "runs: " << runs << "\n";
    String[] keys = kv.keys();
    for i in 0..keys.len { jout << "key: " << keys[i] << "\n"; }
    kv.compact();
}
```

First run prints:

```
runs: 1
key: runs
key: theme
```

## When the file is broken

- A half-written last record (or zeros at the end) is cut off at open.
- A record with a bad checksum in the middle is skipped and counted in `damaged`; an older value of that key may come back. `compact()` removes it.
- A damaged record header in the middle, or a file that is not a store: `ok` = false and the file is not changed.

## Limits

- Key: 1..1024 bytes, no zero byte. Value: 0..1048576 bytes, any byte. At most 100000 keys, file at most 64 MiB, held whole in memory.
- One `Kv` per file at a time (no lock).
- `compact` and the repair write `path.tmp` and rename it over `path`.
- No fsync: safe when the program dies, not promised when the power fails.
- Removed and old values stay in the file until `compact()`. The store is not encrypted.
- In a `-d` build, calling `.or()` on the result of `get` reports a leaked block (standard library); use `switch`.
