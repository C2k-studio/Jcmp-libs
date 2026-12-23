# 3.2 Reserved words: declarations

For: someone new to the language. Subject: the reserved words. Assumes: lesson 1.3.
Next: [41-words-memory](41-words-memory.md)

## Teach

1. Save the program as `declare.jex`.
2. Find the six declarations: `struct Money` with an `operator`, `itf Named`, `struct Dev impl Named`, `local fn`, `pool<Bullet>`, `packed struct`.
3. Work out by hand: 250 + 250; the id of `d`; `twice(21)`; the places used in the pool; the size of the packed struct (1 + 4).
4. Run it and compare.

**Exercise:** Take a second place from the pool and say what `bullets.used` prints.

## Read

These words make new things. `struct` is a record with fields and methods; `enum` a list of names; `itf` an interface (methods without a body) that a struct promises with `impl`; `operator` in front of a method says that `+` (the method `add`), `*`, `==` call it; `local` hides a name from the files that import this one; `pool<T>` is a fixed stock of equal places that are taken and given back in a few instructions; `packed` takes the filling out between the fields. `class` and `module` are reserved and not used yet.

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `struct` | a value type with fields and methods | used in the Show part |
| `enum` | a list of named values | used in the lesson 3.1 (`enum class Op`) |
| `class` | reserved, not used: there is only `struct` | reserved and not used: there is only `struct` (it says: a type was expected, but found 'class') |
| `itf` | an interface (methods without a body) | used in the Show part |
| `using` | bring a name or a layer into scope | used in lesson 3.3 (`using stdlib;`) |
| `module` | reserved for a module | reserved and not used yet (it says: a type was expected, but found 'module') |
| `import` | take another file (`#import` is the usual form) | `#import` is the usual form and is used in this program; a plain `import` works with a warning (LANGUAGE.md) |
| `export` | a function other files and programs may use | makes a function visible to other programs in a shared library (LANGUAGE.md, `export` and `-l`): not run here |
| `local` | a name that only its own file may use | used in the Show part |
| `operator` | an operator method, `operator vec3 add(self, vec3 o)` | used in the Show part |
| `pool` | `pool<T> name;` a pool of fixed-size objects (the library struct `Pool<T>`) | used in the Show part |
| `packed` | `packed struct`: no filling between the fields | used in the Show part |

## Show

```jex
#import <stdlib>

struct Money {
    int cents;
    operator Money add(self, Money o) { Money r = {self.cents + o.cents}; return r; }
}

itf Named { int id(self); }

struct Dev impl Named {
    int n;
    fnv init(self) { }
    int id(self) { return self.n; }
}

local fn twice(int a) { return a * 2; }

struct Bullet { double x; i64 life; }

packed struct Hdr { u8 a; u32 b; }

void main() {
    Money a = {250};
    Money b = a + a;
    Dev d;
    d.init();
    d.n = 7;
    pool<Bullet> bullets(4);
    Bullet^ p = bullets.take();
    p^.life = 60;
    jout << b.cents << " " << d.id() << " " << twice(21) << " " << bullets.used << " " << sizeof(Hdr) << "\n";
}
```

Run it: `jexcmp 40-words-declaration.jex -o prog && ./prog`. The output is:

```text
500 7 42 1 5
```

250 + 250 is 500 (the `operator` method `add` was called by `+`). `d.id()` is 7. `twice(21)` is 42 (`twice` is `local`: only this file may call it). One place of the pool was taken: 1. The packed struct is 1 + 4 = 5 bytes.
