# How a library is called and taught: one style for every library

## 0. THE ONE RULE (the same three lines in every header, doc and lesson; a newcomer learns it once and knows every library)
```
#import <semver>                  1. bring the library in            (the name is lower case)
Semver::parse("1.2.3")            2. call it as  Name::function(...)  (Name = the library name in CamelCase: Ansi::red, Kdf::pbkdf2_hex, Semver::text)
using Semver;                     3. the SHORT form: after it write  parse("1.2.3")  without  Semver::   (use it when you call the library many times)
```
* Rule 2 always works and needs no `using`; rule 3 is only a shorter way to write the same call (`using semver;` with the lower case module name does the same).
* **Two libraries that have the same function name** (`parse` is in `semver` and in `url`): with both in `using`, the compiler stops and says *"the name is in several modules that are in use (Semver and Url): write Module::name"*: write `Semver::parse(...)` for that call. Nothing is chosen for you.
* The header of every library (the first lines) shows rules 1-3 with an answer in a comment, and `tools/stylecheck.py` fails a header that does not show the line `using Name;`.
* **4. The name says what it is.** The name of a library is what it does or is, in plain words (`textsearch`, `threadpool`, `httpclient`), not the code name of a project and not a bare word with many meanings (`os`, `ui`, `test`, `table`); letters, digits and `_`, at most 14 characters; the same suffix for the same idea (`...file` a file format, `...client` a protocol client, `...bot`, `...kit`, `term...` in a terminal, `bare...` without an OS, `gpu...`). A library that has a name that does not say it is renamed, and **the old name stays** as a thin file with the same calls until 1.2.50 (`jex search` finds the new name from the old one). The list of the names to change: `docs/plan-lib-names.md` of the Jex project.
* The same pattern holds for a thing with a state: `Table t = Table::make(); t.add_row(...)` (a struct made by `make`, used with methods).

This is the style of the **calls** and of the **teaching** of a library. It does not change the language: it says which of the things the language already allows we use, so that a newcomer who learned one library can guess the next one. (The standard of the file and of the proof, `docs/LIBRARY-STANDARD.md` of the compiler, still holds; this page adds the call style and the lesson.)

## 1. One way to call
* **A struct named like the library holds the functions as `static`:** `#import <ansi>` gives `Ansi::red("x")`, `#import <semver>` gives `Semver::parse("1.2.3")`. The name is the library name in `CamelCase`.
* **A thing that has a state** is a struct made by `make` (or `open` for a file / a connection) and used with methods: `Table t = Table::make(); t.add_row(...)`. It has `free(self)` when it holds a `String` or an array (such a struct is moved, not copied).
* **No prefixed free functions** (`csv_parse(...)`, `qr_encode(...)`) in a new library, and a library of today that has them is moved to the style above in a new minor version, the old names kept for two releases as thin wrappers that say `deprecated` in their comment.
* **If the name collides** with a struct of the standard library (`Csv` exists there), the library does not take that name: it gets a different library name that says what it adds, or it is not a library (use the standard one).
* **A value that can fail to be made** (a parse, a conversion): **a struct cannot give a `Result` of itself from its own functions** (the compiler expands `Result<T, Error>` before `T` is complete: `error: a type was expected`). Use two structs: the value (`WebSocket`, `DateTime`) with its methods, and a second struct that holds the functions that give the value in a `Result` (`Ws::connect`, `Dt::parse`). Say it in one line in the header. (A language limit; it is on the list of things for the owner.)
* **Arguments:** the thing you work on first, then the options; a lone `bool` flag argument is a bad sign (two functions are clearer); a long list of arguments is a struct of options.

## 2. One name for one idea
| Idea | The name | Notes |
|---|---|---|
| text to a value | `parse` | gives `Result<T, Error>` when the text can be wrong |
| value to text | `format` (`to_text` is also accepted) | only one library uses `format` today |
| a file to a value | `load` (14 libraries use it); the other way `save` | `read` / `write` are for streams and raw bytes |
| make a thing | `make` | `Name::make(...)`; a file or connection: `open` |
| finish a thing | `close` (resources) / `free` (memory) | |
| read / write a file or a stream | `read`, `write`; the whole file: `read_all`, `write_all` | |
| add / remove at the end | `push`, `pop` | |
| look up | `get` (gives `Option<T>` or `Result`), `has` (bool), `find` (a position, -1 when none) | |
| a question with a yes or no | `is_...`, `has_...`, `can_...` | |
| a count | the field `len`, or `count` for a computed number | `size` is bytes |
| a conversion | `from_...` (to this type), `to_...` (from this type) | |
| a failure that can happen to a good program | `Result<T, Error>` | a file that is not there, a bad text |
| a failure that is the caller's mistake | a `panic` with a clear message | a wrong index, a null |

## 3. One shape of teaching
**A small library (up to about 150 lines) has the light form:** the header, one example (`examples/NAME.jex`) and a test (`tests/NAME_test.jex`); `docs/NAME.md` and a lesson are not required for it. A library over about 150 lines has **three things to read**, in this order, and none is left out:
1. **The header of the file** (the first 6 lines): what it is in one line, `#import <NAME>`, and 3 to 5 calls with their answers in comments. A newcomer must be able to use the library from these lines alone.
2. **`docs/NAME.md`** with these headings, in this order: *What it is* (two lines), *The first minute* (a program that runs, with its output), *The calls you need* (a table: call, what it gives, one example), *Mistakes that people make* (at least three, each with the wrong code, what happens, the right code), *Memory* (who owns what, what to free), *Cost* (what is slow, what allocates), *See also*.
3. **A lesson** `lessons/NAME.md` (short, one idea at a time, the code line by line, with the Thai explanation for the owner's own learning where he wants it): the order is *why you want it*, *the smallest program*, *change one thing and watch*, *a small project that uses it*.
`examples/NAME.jex` runs and prints; `tests/NAME_test.jex` prints `PASS n/n`; the doc examples compile (the doc check).

## 4. The check
`python3 tools/stylecheck.py` lists, for every library, what is not yet in this style (the first line, the struct, prefixed functions, the example, the test, the doc, the headings of the doc, the lesson). `tools/stylecheck-baseline.txt` is the list of today; a library may leave the list, never enter it; a new library must have no line.
