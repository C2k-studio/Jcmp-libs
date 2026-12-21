# Jcmp-libs

> **Learn:** every lesson of the project is on one page, [the learn hub](https://github.com/C2k-studio/Jexcmp/blob/main/docs/LEARN_HUB.md) (one section for each part: the language, the machine and the kernel, the libraries, the tools and the app) · [ศูนย์สารบัญภาษาไทย](https://github.com/C2k-studio/Jexcmp/blob/main/docs/LEARN_HUB.th.md) · [the teaching map](https://github.com/C2k-studio/Jexcmp/blob/main/docs/learn/MAP.md)

The index of libraries for `jex install NAME` (the command of the [Jex language](https://github.com/C2k-studio/Jexcmp); the tool lives in [cnf-pkg](https://github.com/C2k-studio/cnf-pkg)).

```
jex list                  the libraries of this index
jex install example       download, check the SHA-256, put in ~/.j2k/Library
```

then in your program: `#import <example>`.

## How to call any library: the one rule (the same for every library)
```
#import <semver>                 1. bring the library in
Semver::parse("1.2.3")           2. call it as  Name::function(...)   (Name = the library name in CamelCase: Ansi::red, Kdf::pbkdf2_hex)
using Semver;                    3. the short form: now  parse("1.2.3")  without  Semver::   (use it when you call the library many times)
```
Rule 2 always works; rule 3 only writes the same call shorter. If two libraries in `using` have the same function name, the compiler stops and asks you to write `Module::name`. The header of each library shows these lines; the rule is in [docs/LIBRARY-STYLE.md](docs/LIBRARY-STYLE.md), section 0. (Some older libraries do not show the short form yet: `python3 tools/stylecheck.py` lists them.)

## What is here

| Path | What |
|---|---|
| `index.txt` | the index: a line `NAME VERSION URL SHA256` for each library |
| `libs/NAME.j` | the source of a library of this repository (one file) |
| `tools/add.sh` | `tools/add.sh NAME VERSION [URL]` writes the line of a library (the checksum is computed) |
| `tools/check.sh` | checks the index (fields, names, checksums); run by GitHub on every push and pull request |
| `docs/NAME.md` | **how to use each library**: what it is, an example that runs (with its output) and every function with what it does ([the list](docs/README.md)) |
| `examples/NAME.jex` | the example of each library (it is compiled and run by `python3 tools/gendocs.py`) |
| `tools/gendocs.py` | writes `docs/` from the libraries and the examples |
| `docs/LIBRARY-STYLE.md` | how a library is called and taught: **the one rule** (section 0), the names, the teaching |
| `tools/stylecheck.py` | checks every library against that style (`--check` fails when one gets worse than the baseline `tools/stylecheck-baseline.txt`) |
| `tools/survey.py` | reads every library and writes a survey: its header, its functions, its imports, its example, test, doc and lesson, and whether it builds with the compiler now |
| `docs/DRAWING.md` | **drawing in Jex**: the layers (interface, backends, helpers, widgets, terminal) and which library for which job |
| `CONTRIBUTING.md` | how to add a library |

The libraries that come with the compiler (`cpu`, `net`, `math`, `text` ...) are **not** here: they are in the folder `Library` of every release of jcmp and need no install.

## Add a library

See [CONTRIBUTING.md](CONTRIBUTING.md). In short: one source file `libs/NAME.j` (a struct `Name` with `static` functions; the header shows the one rule), a test that prints `PASS n/n`, an example, then `tools/add.sh NAME 1.0`, `tools/check.sh`, `python3 tools/stylecheck.py --check`, commit, pull request.
A library can also live somewhere else: give its address as the third argument of `tools/add.sh` (several addresses separated by `|` are mirrors).
