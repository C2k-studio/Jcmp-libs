# 3.3 Reserved words: memory and ownership

For: someone new to the language. Subject: the reserved words. Assumes: lesson 1.3.
Next: [42-words-errors](42-words-errors.md)

## Teach

1. Save the program as `memory.jex`; it needs `#import <stdlib>` and `using stdlib;` for `alloc`.
2. `move(a)` hands the array to `b`: `a` is empty afterwards.
3. `sizeof(Node)` is the size in bytes: an `int` (4) with filling (4) and a pointer (8).
4. `defer` runs its line when the block ends: `bye` comes last.

**Exercise:** Put a second `defer` that prints `bye bye` and say the order.

## Read

A variable that is made with `arr` or `alloc` owns its memory, and the compiler gives it back at every way out of the block. `move(a)` passes the ownership on, so that exactly one variable frees it. `sizeof(T)` gives the size of a type in bytes, which an `alloc` needs. `null` is the pointer that points nowhere. `defer` puts a cleaning-up line next to the line that needs it. `new`, `delete` and `view` are reserved words, but this compiler does not accept them (the table says what it answered): use `alloc`, `free` and the view `a[lo..hi]`.

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `new` | make an object | not accepted (it says: expected ';', but found the type); make memory with `alloc` and `arr` |
| `delete` | free an object | not accepted (it says: unknown name 'delete'); give memory back with `free` |
| `move` | hand an owned value to another owner | used in the Show part |
| `view` | a read-only look at a value | not accepted as a word (it says: unknown name 'view'); a view of an array is written `a[lo..hi]` (LANGUAGE.md) |
| `sizeof` | the size of a type in bytes | used in the Show part |
| `null` | no pointer | used in the Show part |
| `defer` | run a statement when the block ends | used in the Show part |

## Show

```jex
#import <stdlib>
using stdlib;

struct Node { int value; Node^ next; }

void main() {
    int[] a = arr(4);
    a.push(1);
    a.push(2);
    a.push(3);
    int[] b = move(a);
    Node^ n = (Node^)alloc(sizeof(Node));
    n^.value = 9;
    n^.next = null;
    defer jout << "bye\n";
    jout << b.len << " " << sizeof(Node) << " " << (n^.next == null) << "\n";
}
```

Run it: `jexcmp 41-words-memory.jex -o prog && ./prog`. The output is:

```text
3 16 true
bye
```

`b` has the 3 numbers that `a` had: 3. A `Node` is 16 bytes. The `next` pointer was set to `null`, so the comparison is `true`. The deferred line prints after, when `main` ends.
