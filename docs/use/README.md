# Use

For: someone who writes programs with the libraries. Assumes: the first lessons of [docs/learn](../learn/README.md).

## How to call any library: the one rule

```
#import <semver>                 1. bring the library in
Semver::parse("1.2.3")           2. call it as  Name::function(...)   (Name = the library name in CamelCase: Ansi::red, Kdf::pbkdf2_hex)
using Semver;                    3. the short form: now  parse("1.2.3")  without  Semver::   (use it when you call the library many times)
```

Rule 2 always works; rule 3 only writes the same call shorter. If two libraries in `using` have the same function name, the compiler stops and asks you to write `Module::name`. The rule is in [../LIBRARY-STYLE.md](../LIBRARY-STYLE.md), section 0.

## The pages

| page | what it is |
|---|---|
| [the page of each library](../README.md) | one page for each library: what it is, an example that runs with its output, every call (the pages are `docs/NAME.md`) |
| [drawing in Jex](../DRAWING.md) | the layers (interface, backends, helpers, widgets, terminal) and which library for which job |
| [library style](../LIBRARY-STYLE.md) | the names, the one rule, how a library is taught |
| [the jexui plan](../jexui.md) | the widget toolkit: layout, focus, events, tables, tabs |

## Commands

```
jex list                 every library of the index; a * marks the installed ones
jex install png sprite   fetch libraries
jex installed            the ones here
jex remove png           take one away
jex lib update           fetch newer versions
```

The libraries that come with the compiler (`cpu`, `net`, `math`, `text` ...) are not in this index: they are in the folder `Library` of every compiler release and need no install.

## What is in the repository

| path | what |
|---|---|
| `index.txt` | a line `NAME VERSION URL SHA256` for each library |
| `libs/NAME.j` | the source of a library (one file) |
| `examples/NAME.jex` | the example of each library (compiled and run by the tests) |
| `tests/NAME_test.jex` | the test of a library; it prints `PASS n/n` |
| `tools/` | `add.sh` (write the index line), `check.sh`, `stylecheck.py`, `docscheck.py`, `run_tests.sh` |
