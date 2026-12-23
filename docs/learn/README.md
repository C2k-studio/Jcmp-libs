# Learn: the table of contents of everything

Every chapter has three parts (the wish of the owner): **Teach** (steps and an exercise: do it with your hands), **Read** (the ideas and the why: read it like a page of a book) and **Show** (a program with its output shown and explained). Every chapter has a Thai page (the same name with `.th.md`). Every program in a chapter is a file of `examples/learn/`, compiled and run by `tests/learn_test.py`, which compares its output with the block shown.

**Chapters are numbered Part.Chapter.** `done` means the page exists and its program is tested; `todo` means it is planned and not written yet. A chapter that says "same page as ..." is taught on that page (one page serves two views of the subject).

**How to use it:** a new reader goes Part 1, then Part 4, then Part 2 as a reference while writing programs, and Part 3 when the compiler says a word is reserved; Part 5 when programs grow; Part 6 to find the library for a job; Part 7 for the tools. Parts 8 and 9 are for readers who want to know how the compiler and the machine work.


## Part 1. First steps

Variables, types, output, input, if and loops, functions: enough to write a small program.

| chapter | title | state | Teach | Read | Show | Thai |
|---|---|---|---|---|---|---|
| 1.1 | Your first program | done | [Teach](01-first-program.md#teach) | [Read](01-first-program.md#read) | [Show](01-first-program.md#show) | [ไทย](01-first-program.th.md) |
| 1.2 | Numbers and text | done | [Teach](02-values-and-text.md#teach) | [Read](02-values-and-text.md#read) | [Show](02-values-and-text.md#show) | [ไทย](02-values-and-text.th.md) |
| 1.3 | Choosing and repeating | done | [Teach](03-decisions-and-loops.md#teach) | [Read](03-decisions-and-loops.md#read) | [Show](03-decisions-and-loops.md#show) | [ไทย](03-decisions-and-loops.th.md) |
| 1.4 | Functions, pointers and memory | done | [Teach](05-functions-and-memory.md#teach) | [Read](05-functions-and-memory.md#read) | [Show](05-functions-and-memory.md#show) | [ไทย](05-functions-and-memory.th.md) |
| 1.5 | Reading input: jin | done | [Teach](36-input.md#teach) | [Read](36-input.md#read) | [Show](36-input.md#show) | [ไทย](36-input.th.md) |
| 1.6 | All the number types and casts | done | [Teach](37-number-types.md#teach) | [Read](37-number-types.md#read) | [Show](37-number-types.md#show) | [ไทย](37-number-types.th.md) |
| 1.7 | What jout prints for each type | done | [Teach](38-printing.md#teach) | [Read](38-printing.md#read) | [Show](38-printing.md#show) | [ไทย](38-printing.th.md) |

## Part 2. The syntax, form by form

One chapter for each group of rows of the table in `SYNTAX.md`: what you write, what it means, a program that runs.

| chapter | title | state | Teach | Read | Show | Thai |
|---|---|---|---|---|---|---|
| 2.1 | Variables, types and `alias` | done | [Teach](49-variables.md#teach) | [Read](49-variables.md#read) | [Show](49-variables.md#show) | [ไทย](49-variables.th.md) |
| 2.2 | `if`, `while`, `for`: the loops and the choice | done (same page as 1.3) | [Teach](03-decisions-and-loops.md#teach) | [Read](03-decisions-and-loops.md#read) | [Show](03-decisions-and-loops.md#show) | [ไทย](03-decisions-and-loops.th.md) |
| 2.3 | `switch` | done | [Teach](50-switch.md#teach) | [Read](50-switch.md#read) | [Show](50-switch.md#show) | [ไทย](50-switch.th.md) |
| 2.4 | Functions: `fn`, `fnv`, `=>`, default arguments | done | [Teach](51-functions.md#teach) | [Read](51-functions.md#read) | [Show](51-functions.md#show) | [ไทย](51-functions.th.md) |
| 2.5 | Structs and methods | done | [Teach](04-arrays-and-structs.md#teach) | [Read](04-arrays-and-structs.md#read) | [Show](04-arrays-and-structs.md#show) | [ไทย](04-arrays-and-structs.th.md) |
| 2.6 | Enums, and enums that carry values | done | [Teach](22-data-enums.md#teach) | [Read](22-data-enums.md#read) | [Show](22-data-enums.md#show) | [ไทย](22-data-enums.th.md) |
| 2.7 | Interfaces: `itf` and `impl` | done | [Teach](24-interfaces.md#teach) | [Read](24-interfaces.md#read) | [Show](24-interfaces.md#show) | [ไทย](24-interfaces.th.md) |
| 2.8 | Inheritance and `virtual` | done | [Teach](31-inheritance.md#teach) | [Read](31-inheritance.md#read) | [Show](31-inheritance.md#show) | [ไทย](31-inheritance.th.md) |
| 2.9 | Generics: `T f<T>(...)` | done | [Teach](23-generics.md#teach) | [Read](23-generics.md#read) | [Show](23-generics.md#show) | [ไทย](23-generics.th.md) |
| 2.10 | `Option`, `Result` and `?` | done (Result; Option is 4.6) | [Teach](20-errors-result.md#teach) | [Read](20-errors-result.md#read) | [Show](20-errors-result.md#show) | [ไทย](20-errors-result.th.md) |
| 2.11 | `defer` | done | [Teach](27-defer.md#teach) | [Read](27-defer.md#read) | [Show](27-defer.md#show) | [ไทย](27-defer.th.md) |
| 2.12 | Lambdas and function pointers | done | [Teach](30-lambdas.md#teach) | [Read](30-lambdas.md#read) | [Show](30-lambdas.md#show) | [ไทย](30-lambdas.th.md) |
| 2.13 | Pointers: `@x` and `p^` | done | [Teach](52-pointers.md#teach) | [Read](52-pointers.md#read) | [Show](52-pointers.md#show) | [ไทย](52-pointers.th.md) |
| 2.14 | Arrays: `arr`, `push`, `len` | done (same page as 2.5) | [Teach](04-arrays-and-structs.md#teach) | [Read](04-arrays-and-structs.md#read) | [Show](04-arrays-and-structs.md#show) | [ไทย](04-arrays-and-structs.th.md) |
| 2.15 | `async`, `spawn`, `await` | done | [Teach](25-tasks.md#teach) | [Read](25-tasks.md#read) | [Show](25-tasks.md#show) | [ไทย](25-tasks.th.md) |
| 2.16 | `chan` | done | [Teach](26-channels.md#teach) | [Read](26-channels.md#read) | [Show](26-channels.md#show) | [ไทย](26-channels.th.md) |
| 2.17 | `#import` and `using` | done | [Teach](32-modules.md#teach) | [Read](32-modules.md#read) | [Show](32-modules.md#show) | [ไทย](32-modules.th.md) |

## Part 3. The reserved words

Every word that you may not use as a name, in groups, with what it does and one tiny program each. The list comes from `jexcmp -words` (`RESERVED.md`).

| chapter | title | state | Teach | Read | Show | Thai |
|---|---|---|---|---|---|---|
| 3.1 | Control words: `if else while for in return break continue switch case default loop goto` | done | [Teach](39-words-control.md#teach) | [Read](39-words-control.md#read) | [Show](39-words-control.md#show) | [ไทย](39-words-control.th.md) |
| 3.2 | Declaration words: `struct enum class itf using module import export local operator pool packed` | done | [Teach](40-words-declaration.md#teach) | [Read](40-words-declaration.md#read) | [Show](40-words-declaration.md#show) | [ไทย](40-words-declaration.th.md) |
| 3.3 | Memory and ownership words: `new delete move view sizeof null defer` | done | [Teach](41-words-memory.md#teach) | [Read](41-words-memory.md#read) | [Show](41-words-memory.md#show) | [ไทย](41-words-memory.th.md) |
| 3.4 | Error words: `try catch throw`, and `true false` | done | [Teach](42-words-errors.md#teach) | [Read](42-words-errors.md#read) | [Show](42-words-errors.md#show) | [ไทย](42-words-errors.th.md) |
| 3.5 | Function words: `fn fnv fnf fnd self test xor shl shr` | done | [Teach](43-words-functions.md#teach) | [Read](43-words-functions.md#read) | [Show](43-words-functions.md#show) | [ไทย](43-words-functions.th.md) |
| 3.6 | Low-level words: `naked frame interrupt align abi device register clobber raw asm reg fnos` | done | [Teach](44-words-lowlevel.md#teach) | [Read](44-words-lowlevel.md#read) | [Show](44-words-lowlevel.md#show) | [ไทย](44-words-lowlevel.th.md) |
| 3.7 | The types (29 words) | done | [Teach](45-words-types.md#teach) | [Read](45-words-types.md#read) | [Show](45-words-types.md#show) | [ไทย](45-words-types.th.md) |
| 3.8 | The built-in names (20 words: `jout jin jerr nl stg arr alloc free Mem Fs Dir Env Sys ...`) | done | [Teach](46-words-builtin.md#teach) | [Read](46-words-builtin.md#read) | [Show](46-words-builtin.md#show) | [ไทย](46-words-builtin.th.md) |
| 3.9 | The lines that begin with `#` (10 words) | done | [Teach](47-words-directives.md#teach) | [Read](47-words-directives.md#read) | [Show](47-words-directives.md#show) | [ไทย](47-words-directives.th.md) |
| 3.10 | The list of words you may NOT use as names | done | [Teach](48-words-list.md#teach) | [Read](48-words-list.md#read) | [Show](48-words-list.md#show) | [ไทย](48-words-list.th.md) |

## Part 4. Data

Text, lists, maps, records, enums and the values that may be missing.

| chapter | title | state | Teach | Read | Show | Thai |
|---|---|---|---|---|---|---|
| 4.1 | Strings | done | [Teach](53-strings.md#teach) | [Read](53-strings.md#read) | [Show](53-strings.md#show) | [ไทย](53-strings.th.md) |
| 4.2 | Lists (growing arrays) | done | [Teach](28-lists-maps-sets.md#teach) | [Read](28-lists-maps-sets.md#read) | [Show](28-lists-maps-sets.md#show) | [ไทย](28-lists-maps-sets.th.md) |
| 4.3 | Maps and sets | done (same page as 4.2) | [Teach](28-lists-maps-sets.md#teach) | [Read](28-lists-maps-sets.md#read) | [Show](28-lists-maps-sets.md#show) | [ไทย](28-lists-maps-sets.th.md) |
| 4.4 | Structs | done (same page as 2.5) | [Teach](04-arrays-and-structs.md#teach) | [Read](04-arrays-and-structs.md#read) | [Show](04-arrays-and-structs.md#show) | [ไทย](04-arrays-and-structs.th.md) |
| 4.5 | Enums | done (same page as 2.6) | [Teach](22-data-enums.md#teach) | [Read](22-data-enums.md#read) | [Show](22-data-enums.md#show) | [ไทย](22-data-enums.th.md) |
| 4.6 | `Option`: a value that may be missing | done | [Teach](21-option.md#teach) | [Read](21-option.md#read) | [Show](21-option.md#show) | [ไทย](21-option.th.md) |

## Part 5. Structure

How a program is put together: modules, errors, cleaning up, threads.

| chapter | title | state | Teach | Read | Show | Thai |
|---|---|---|---|---|---|---|
| 5.1 | Modules and `#import` | done (same page as 2.17) | [Teach](32-modules.md#teach) | [Read](32-modules.md#read) | [Show](32-modules.md#show) | [ไทย](32-modules.th.md) |
| 5.2 | Using a library | done | [Teach](06-using-libraries.md#teach) | [Read](06-using-libraries.md#read) | [Show](06-using-libraries.md#show) | [ไทย](06-using-libraries.th.md) |
| 5.3 | Interfaces and generics | done (same pages as 2.7 and 2.9) | [Teach](24-interfaces.md#teach) | [Read](24-interfaces.md#read) | [Show](24-interfaces.md#show) | [ไทย](24-interfaces.th.md) |
| 5.4 | Errors you can handle | done (same page as 2.10) | [Teach](20-errors-result.md#teach) | [Read](20-errors-result.md#read) | [Show](20-errors-result.md#show) | [ไทย](20-errors-result.th.md) |
| 5.5 | Cleaning up: `defer` | done (same page as 2.11) | [Teach](27-defer.md#teach) | [Read](27-defer.md#read) | [Show](27-defer.md#show) | [ไทย](27-defer.th.md) |
| 5.6 | Threads, locks and counters | done (with 12-kernel-locks) | [Teach](11-kernel-counters.md#teach) | [Read](11-kernel-counters.md#read) | [Show](11-kernel-counters.md#show) | [ไทย](11-kernel-counters.th.md) |
| 5.7 | Tasks and channels | done (with 26-channels) | [Teach](25-tasks.md#teach) | [Read](25-tasks.md#read) | [Show](25-tasks.md#show) | [ไทย](25-tasks.th.md) |

## Part 6. Using the libraries

What to reach for: files, programs, the net, mail, windows, formats, an operating system kernel.

| chapter | title | state | Teach | Read | Show | Thai |
|---|---|---|---|---|---|---|
| 6.1 | A small tool from a library | done | [Teach](07-a-small-tool.md#teach) | [Read](07-a-small-tool.md#read) | [Show](07-a-small-tool.md#show) | [ไทย](07-a-small-tool.th.md) |
| 6.2 | Files | done | [Teach](29-files.md#teach) | [Read](29-files.md#read) | [Show](29-files.md#show) | [ไทย](29-files.th.md) |
| 6.3 | Running other programs | done | [Teach](33-processes.md#teach) | [Read](33-processes.md#read) | [Show](33-processes.md#show) | [ไทย](33-processes.th.md) |
| 6.4 | A web server and a web client | done | [Teach](34-http.md#teach) | [Read](34-http.md#read) | [Show](34-http.md#show) | [ไทย](34-http.th.md) |
| 6.5 | Cookies | done | [Teach](18-cookies.md#teach) | [Read](18-cookies.md#read) | [Show](18-cookies.md#show) | [ไทย](18-cookies.th.md) |
| 6.6 | Uploading a file | done | [Teach](19-uploads.md#teach) | [Read](19-uploads.md#read) | [Show](19-uploads.md#show) | [ไทย](19-uploads.th.md) |
| 6.7 | Reading a mail message | done | [Teach](16-mail-message.md#teach) | [Read](16-mail-message.md#read) | [Show](16-mail-message.md#show) | [ไทย](16-mail-message.th.md) |
| 6.8 | Sending and fetching mail (smtp, imap, pop3, oauth) | todo |  |  |  |  |
| 6.9 | A window: layout and events (jexui) | done | [Teach](17-gui-layout.md#teach) | [Read](17-gui-layout.md#read) | [Show](17-gui-layout.md#show) | [ไทย](17-gui-layout.th.md) |
| 6.10 | Windows: tabs, tables, drawing | done | [Teach](54-gui-widgets.md#teach) | [Read](54-gui-widgets.md#read) | [Show](54-gui-widgets.md#show) | [ไทย](54-gui-widgets.th.md) |
| 6.11 | Data formats: MessagePack and CBOR | done | [Teach](14-data-formats.md#teach) | [Read](14-data-formats.md#read) | [Show](14-data-formats.md#show) | [ไทย](14-data-formats.th.md) |
| 6.12 | Data formats: XML | done | [Teach](15-xml.md#teach) | [Read](15-xml.md#read) | [Show](15-xml.md#show) | [ไทย](15-xml.th.md) |
| 6.13 | Reading a database: SQLite | done | [Teach](35-sqlite.md#teach) | [Read](35-sqlite.md#read) | [Show](35-sqlite.md#show) | [ไทย](35-sqlite.th.md) |
| 6.14 | Data formats: JSON and DEFLATE (zip) | done | [Teach](55-json-zip.md#teach) | [Read](55-json-zip.md#read) | [Show](55-json-zip.md#show) | [ไทย](55-json-zip.th.md) |
| 6.15 | Images: png and jpeg | done | [Teach](56-images.md#teach) | [Read](56-images.md#read) | [Show](56-images.md#show) | [ไทย](56-images.th.md) |
| 6.16 | Settings: `config` and `ini` | done | [Teach](57-settings.md#teach) | [Read](57-settings.md#read) | [Show](57-settings.md#show) | [ไทย](57-settings.th.md) |
| 6.17 | Config files: toml and yaml | todo (toml is in the standard library; yaml is not written) |  |  |  |  |
| 6.18 | A kernel 1: the frames of memory | done | [Teach](08-kernel-frames.md#teach) | [Read](08-kernel-frames.md#read) | [Show](08-kernel-frames.md#show) | [ไทย](08-kernel-frames.th.md) |
| 6.19 | A kernel 2: objects of one size | done | [Teach](09-kernel-objects.md#teach) | [Read](09-kernel-objects.md#read) | [Show](09-kernel-objects.md#show) | [ไทย](09-kernel-objects.th.md) |
| 6.20 | A kernel 3: reading the image to load | done | [Teach](10-kernel-image.md#teach) | [Read](10-kernel-image.md#read) | [Show](10-kernel-image.md#show) | [ไทย](10-kernel-image.th.md) |
| 6.21 | A kernel 4: counters two CPUs share | done | [Teach](11-kernel-counters.md#teach) | [Read](11-kernel-counters.md#read) | [Show](11-kernel-counters.md#show) | [ไทย](11-kernel-counters.th.md) |
| 6.22 | A kernel 5: a lock and a one-time setup | done | [Teach](12-kernel-locks.md#teach) | [Read](12-kernel-locks.md#read) | [Show](12-kernel-locks.md#show) | [ไทย](12-kernel-locks.th.md) |
| 6.23 | A kernel 6: where is the hardware (device tree) | done | [Teach](13-kernel-hardware.md#teach) | [Read](13-kernel-hardware.md#read) | [Show](13-kernel-hardware.md#show) | [ไทย](13-kernel-hardware.th.md) |
| 6.24 | A kernel 7: page tables and a file system | todo (the libraries `pagetable` and `fat` are not written yet) |  |  |  |  |
| 6.25 | Sound: the engine sfxss | todo (the engine is being built) |  |  |  |  |

## Part 7. Tools

The programs of the project and how to write your own.

| chapter | title | state | Teach | Read | Show | Thai |
|---|---|---|---|---|---|---|
| 7.1 | `cnf`: install and update | todo (the tool belongs to cnf-pkg) |  |  |  |  |
| 7.2 | `cmsh`: the shell | todo (cnf-pkg) |  |  |  |  |
| 7.3 | `makej`: build a project | todo (cnf-pkg) |  |  |  |  |
| 7.4 | `jexcli`: write a command-line tool | todo (waits for the compiler fix C13) |  |  |  |  |

## Parts written elsewhere

| part | subject | where |
|---|---|---|
| Part 8 | The translator: how the compiler works (lexer, parser, IR, back ends, assembler, linker) | written by window B, in the compiler repository |
| Part 9 | The machine and the simulator (the CPU, memory, devices, simucli) | written by window B, in the simulator repository |

## Counts

76 chapters are planned in Parts 1 to 7: 68 have a page, 8 are todo. (Pages are shared: 35 lessons exist as files.)

