# `<errctx>` — error context: wrap an Error with what the program was doing, read the chain, keep many errors, back off

Version 0.1.0 · source: [`libs/errctx.j`](../libs/errctx.j) · license MPL-2.0

## Install and use

```
jex install errctx        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove errctx         # take it away
```

In your program:

```
#import <errctx>
```

Build: `jexcmp program.jex -o program`

## What it is

Helpers on the std `Error` and `Result`: `wrap` puts what the program was doing in front of the message ("starting: reading the settings: cannot open ..."), `chain` / `root` / `depth` read it back, `context` does it on a `Result`, `Errors` keeps the errors of a batch, and `backoff_ms` says how long to wait before a new try. (The name is not `error` because `Error` is the std struct.)

## The first minute

```
#import <errctx>
Error inner = Error::make(ErrorKind::NotFound, "cannot open a.ini");
Error e = Errctx::wrap(@inner, "reading the settings");
jout << e.message << "\n";   // reading the settings: cannot open a.ini
```

## The calls you need

| call | gives |
|---|---|
| `Errctx::wrap(@e, context)` | a new Error with the same kind |
| `Errctx::chain(@e)` `root(@e)` `depth(@e)` | the parts, the last part, how many |
| `Errctx::context(result, what)` `context_text(result, what)` | an Err gets the context, an Ok passes |
| `Errctx::kind_name(kind)` `is_kind(@e, kind)` | the kind in words / a test |
| `Errors::make()` `add(e)` `count()` `summary()` `result()` | many errors of a batch in one |
| `Errctx::backoff_ms(attempt, base, cap)` | 0, base, 2 base, 4 base ... at most cap |

## Mistakes that people make

* An `Error` frees its message, so a call that only reads it takes a pointer: `Errctx::depth(@e)`, not `depth(e)` (that would move `e` away).
* The chain is cut at ": ": a message that has ": " inside gives more parts than levels.
* `backoff_ms` has no random part: add your own jitter if many clients retry together.
* Do not put a secret in a context text: error messages are logged.

## Memory

`wrap` makes one new String; `Errors` keeps a copy of each message; free it with `free()`.

## Cost

Linear in the length of the message.

## See also

`<logger>`, `<process>`, `<host>`, the std `Result`, `Error` and `ErrorKind`.

## About (the header of the library)

```
errctx 0.1.0 -- say where an error happened: wrap an Error with what the program was doing, read the chain back, keep several errors together, and wait longer after each failed try.   #import <errctx>   (license: MPL-2.0)
  using Errctx;   // the short form: then write the calls without Errctx::   (the full form Errctx::name(...) always works)
  Error e = Errctx::wrap(@inner, "reading the settings");        // message "reading the settings: cannot open ..." ; the kind is the kind of the inner error
  Error f = Errctx::wrap(@e, "starting");                        // "starting: reading the settings: cannot open ..."
  String[] parts = Errctx::chain(@f);   Errctx::root(@f);   Errctx::depth(@f);      // ["starting", "reading the settings", "cannot open ..."]   the last part   3
  Errctx::kind_name(e.kind)                                      // "NotFound" ...   Errctx::is_kind(@e, ErrorKind::NotFound)
  Result<i64, Error> r = Errctx::context(some_result, "loading the world");     // an Err gets the context, an Ok stays (a Result<i64, Error>; the same for Result<String, Error>: Errctx::context_text)
  Errors all = Errors::make();   all.add(Error::make(ErrorKind::Io, "disk"));   // add takes the Error (it moves: pass a call or a variable you do not use again)   all.add(e2);   all.count();   all.summary();     // many errors of a batch: "2 errors: first; second"
  Errctx::backoff_ms(attempt, 100, 5000)                        // how long to wait before try number `attempt` (0 first): 100, 200, 400 ... at most 5000 (doubling; no random part, so a test can know it)
The chain is made by the separator ": " (a colon and a space): a message that has ": " inside it is cut there by chain() and depth(): write messages without it when you will read the chain back. The Error of the standard library
(kind, message) is not changed; these are calls on it. An Error frees its message, so the calls that only read one take a pointer: Errctx::depth(@e).
```

## Example

File `examples/errctx.jex`; build and run it:

```
jexcmp examples/errctx.jex -o errctx && ./errctx
```

```jex
// an error that tells where it happened, and the wait before each new try
#import <stdlib>
#import <errctx>

fnv main() {
    Error inner = Error::make(ErrorKind::NotFound, "cannot open settings.ini");
    Error a = Errctx::wrap(@inner, "reading the settings");
    Error b = Errctx::wrap(@a, "starting");
    jout << b.message << "\n";
    jout << "depth " << Errctx::depth(@b) << ", root: " << Errctx::root(@b) << ", kind " << Errctx::kind_name(b.kind) << "\n";
    for t in 0..5 { jout << "try " << t << " waits " << Errctx::backoff_ms(t, 100, 500) << " ms\n"; }
}
```

Output:

```
starting: reading the settings: cannot open settings.ini
depth 3, root: cannot open settings.ini, kind NotFound
try 0 waits 0 ms
try 1 waits 100 ms
try 2 waits 200 ms
try 3 waits 400 ms
try 4 waits 500 ms
```
