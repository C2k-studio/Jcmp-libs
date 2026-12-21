# Adding a library

Read `docs/WORK-STANDARD.md` (the form of all the work) and `docs/LIBRARY-STYLE.md` first: how a library is called (a struct named like the library, static functions, one name for one idea) and how it is taught (the header, `docs/NAME.md`, a lesson). `python3 tools/stylecheck.py` checks it; a new library must have no problem.

1. **One file.** The library is one Jex source file, `libs/NAME.j`. `NAME` is letters, digits and `_` only (it becomes the file name and the word in `#import <NAME>`).
2. **Start with a comment**: what it is, the version, the version of jcmp it needs, the license, how to use it (see `libs/example.j`).
3. **Names and calls: the one rule** (`docs/LIBRARY-STYLE.md`, section 0): the library is a struct named like it in CamelCase with `static` functions (`Example::greeting("x")`); the header shows `#import <example>`, the call `Example::greeting(...)` and the short form `using Example;`. No prefixed free functions in a new library (`example_greeting`): they are kept only in an old library as aliases of the struct functions.
4. **Nothing runs on install**: a library is only source; it is compiled when a program imports it. Do not put anything in it that you would not want to run in someone's program.
5. **Test it**: `jcmp` a small program that imports it (`J2K_PATH=libs jcmp test.jex -o test`).
6. `tools/add.sh NAME VERSION` writes the line in `index.txt` (the SHA-256 is computed). When you change a library, raise the version and run it again.
7. `sh tools/check.sh` must say that the index is good; commit and open a pull request. The same check runs on GitHub.

A library that lives in your own repository: give the address of the raw file as the third argument of `tools/add.sh`. The checksum in the index is what `jex` checks, so a file that
is changed afterwards is refused (the index must be updated by a new pull request).

## Document your library
Add `examples/NAME.jex` (a short program that runs and prints something) and the descriptions of your functions in the table `D` of `tools/gendocs.py`, then `python3 tools/gendocs.py --jcmp jcmp` writes `docs/NAME.md`. A library without a page of docs is not accepted.
