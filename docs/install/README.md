# Install

For: someone who has the compiler `jexcmp` and wants libraries. Assumes: a terminal. (How to get the compiler itself is on its own page in the language repository.)

## The libraries

```
jex install NAME         download, check the SHA-256 of the file, put it in ~/.j2k/Library
jex installed            list what is installed
jex remove NAME          take it away
jex lib update           fetch newer versions
```

Then `#import <NAME>` in a program and `jexcmp program.jex -o program`. A library of the compiler (`cpu`, `net`, `math`, `text` ...) needs no install.

## Without the tool `jex`: from a clone

```
git clone <this repository>
J2K_PATH=<clone>/libs jexcmp program.jex -o program
```

`J2K_PATH` is a folder where the compiler also looks for libraries (`NAME.j`).

## The check

`jex installed` shows the library; a program with `#import <NAME>` compiles. The lessons of [docs/learn](../learn/README.md) are the test: `python3 -I tests/learn_test.py` ends with `PASS`.

## Platforms

This was tried on Android (Termux, ARM64), where the compiler runs as a Linux ARM64 program. The pages for Linux x86-64 and Windows are not written: nothing here was run there by this repository, so they are left out instead of guessed.

## Common mistakes

* The name of a library is its file name without `.j`; `jex list` shows the names.
* A clone in `J2K_PATH` and an installed copy can differ in version: set `J2K_PATH` only when you mean to use the clone.
* A library that uses the network needs TLS 1.3 on the server; it cannot talk to a server that offers only TLS 1.2.
