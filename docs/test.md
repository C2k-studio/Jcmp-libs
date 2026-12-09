# test 0.1.0

A small test framework: count the cases, print `ok` / `FAIL`, end with `PASS n/n`.

`#import <test>` (MPL-2.0)

## Calls

| Calls | What it does |
|---|---|
| `Test::make(String name) -> Test` | a new count; every case is shown |
| `Test::make(name, true)` | quiet: only the failures and the last line |
| `t.section(String name)` | a heading `== name` for the next cases |
| `t.ok(bool good, what)` | passes when `good` is true |
| `t.eq(i64 got, i64 want, what)` | whole numbers |
| `t.eq_text(String got, String want, what)` | Strings |
| `t.eq_double(double got, double want, double eps, what)` | passes when the difference is at most `eps`; a nan never passes |
| `t.end() -> i64` | prints `PASS n/n` or `FAIL k of n`; gives 0 or 1 |

Every case also gives back `true` (passed) or `false`. A failure prints `FAIL what got [x] want [y]`.

## Example

```
// a small test of two functions
#import <stdlib>
#import <test>

i64 twice(i64 n) { return n * 2; }

fn main() {
    Test t = Test::make("twice");
    t.section("numbers");
    t.eq(twice(21), 42, "twice 21");
    t.ok(twice(0) == 0, "twice 0");
    t.section("other kinds");
    String ab = "ab";
    t.eq_text(ab + "cd", "abcd", "joined text");
    t.eq_double(1.0 / 3.0, 0.333, 0.001, "a third");
    return (int)t.end();
}
```

It prints (exit code 0):

```
# twice
== numbers
ok   twice 21
ok   twice 0
== other kinds
ok   joined text
ok   a third
PASS 4/4
```

## Limits

- The exit code is `end()`'s value: write `fn main()` and `return (int)t.end();`.
- A `Test` frees itself, so it is moved, not copied; give a helper function a `Test^`.
- The name is printed (`# name`) before the first line; a quiet run with no failure prints only `PASS n/n`.
- A heading with no printed case is not shown.
- Doubles are shown with 9 digits after the point.
- With no cases `end()` says `PASS 0/0`.
- `"ab" + "c"` (two literals) is not a String: put one in a `String` variable first.
- `test_test.jex` runs itself again through `sh` to read the output of a failing run.
