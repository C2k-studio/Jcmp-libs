# Learn

Lessons from zero to real programs. **Every lesson has three parts** (the wish of the owner): **Teach** (steps and an exercise, to do with your hands), **Read** (the ideas and the why, to read like a page of a book) and **Show** (a program whose output is shown and explained). The lessons are listed here by subject, in the order of reading inside a subject; each has a Thai page (`.th.md`) with the same program and output. Every program is a file of `examples/learn/`, compiled and run by `tests/learn_test.py`, which compares the output with the block shown.

## Language

| lesson | Teach | Read | Show | Thai |
|---|---|---|---|---|
| Your first program | [Teach](01-first-program.md#teach) | [Read](01-first-program.md#read) | [Show](01-first-program.md#show) | [ไทย](01-first-program.th.md) |
| Numbers and text | [Teach](02-values-and-text.md#teach) | [Read](02-values-and-text.md#read) | [Show](02-values-and-text.md#show) | [ไทย](02-values-and-text.th.md) |
| Decisions and loops | [Teach](03-decisions-and-loops.md#teach) | [Read](03-decisions-and-loops.md#read) | [Show](03-decisions-and-loops.md#show) | [ไทย](03-decisions-and-loops.th.md) |
| Arrays, structs and enums | [Teach](04-arrays-and-structs.md#teach) | [Read](04-arrays-and-structs.md#read) | [Show](04-arrays-and-structs.md#show) | [ไทย](04-arrays-and-structs.th.md) |
| Functions, pointers and memory | [Teach](05-functions-and-memory.md#teach) | [Read](05-functions-and-memory.md#read) | [Show](05-functions-and-memory.md#show) | [ไทย](05-functions-and-memory.th.md) |
| Errors you can handle: Result | [Teach](20-errors-result.md#teach) | [Read](20-errors-result.md#read) | [Show](20-errors-result.md#show) | [ไทย](20-errors-result.th.md) |
| A value that may be missing: Option | [Teach](21-option.md#teach) | [Read](21-option.md#read) | [Show](21-option.md#show) | [ไทย](21-option.th.md) |
| Enums that carry values | [Teach](22-data-enums.md#teach) | [Read](22-data-enums.md#read) | [Show](22-data-enums.md#show) | [ไทย](22-data-enums.th.md) |
| One function for many types: generics | [Teach](23-generics.md#teach) | [Read](23-generics.md#read) | [Show](23-generics.md#show) | [ไทย](23-generics.th.md) |
| Many shapes, one call: interfaces | [Teach](24-interfaces.md#teach) | [Read](24-interfaces.md#read) | [Show](24-interfaces.md#show) | [ไทย](24-interfaces.th.md) |
| Things that run at the same time: spawn and await | [Teach](25-tasks.md#teach) | [Read](25-tasks.md#read) | [Show](25-tasks.md#show) | [ไทย](25-tasks.th.md) |
| Passing values between tasks: chan | [Teach](26-channels.md#teach) | [Read](26-channels.md#read) | [Show](26-channels.md#show) | [ไทย](26-channels.th.md) |
| Cleaning up for sure: defer | [Teach](27-defer.md#teach) | [Read](27-defer.md#read) | [Show](27-defer.md#show) | [ไทย](27-defer.th.md) |
| Collections: lists, maps and sets | [Teach](28-lists-maps-sets.md#teach) | [Read](28-lists-maps-sets.md#read) | [Show](28-lists-maps-sets.md#show) | [ไทย](28-lists-maps-sets.th.md) |
| Files: write, read, check, remove | [Teach](29-files.md#teach) | [Read](29-files.md#read) | [Show](29-files.md#show) | [ไทย](29-files.th.md) |
| Functions as values: lambdas | [Teach](30-lambdas.md#teach) | [Read](30-lambdas.md#read) | [Show](30-lambdas.md#show) | [ไทย](30-lambdas.th.md) |
| Inheritance and virtual methods | [Teach](31-inheritance.md#teach) | [Read](31-inheritance.md#read) | [Show](31-inheritance.md#show) | [ไทย](31-inheritance.th.md) |
| Splitting a program: modules | [Teach](32-modules.md#teach) | [Read](32-modules.md#read) | [Show](32-modules.md#show) | [ไทย](32-modules.th.md) |
| Running other programs | [Teach](33-processes.md#teach) | [Read](33-processes.md#read) | [Show](33-processes.md#show) | [ไทย](33-processes.th.md) |

## Libraries

| lesson | Teach | Read | Show | Thai |
|---|---|---|---|---|
| Using a library | [Teach](06-using-libraries.md#teach) | [Read](06-using-libraries.md#read) | [Show](06-using-libraries.md#show) | [ไทย](06-using-libraries.th.md) |
| A small tool | [Teach](07-a-small-tool.md#teach) | [Read](07-a-small-tool.md#read) | [Show](07-a-small-tool.md#show) | [ไทย](07-a-small-tool.th.md) |

## OS kernel

| lesson | Teach | Read | Show | Thai |
|---|---|---|---|---|
| A kernel: the frames of memory | [Teach](08-kernel-frames.md#teach) | [Read](08-kernel-frames.md#read) | [Show](08-kernel-frames.md#show) | [ไทย](08-kernel-frames.th.md) |
| A kernel: objects of one size | [Teach](09-kernel-objects.md#teach) | [Read](09-kernel-objects.md#read) | [Show](09-kernel-objects.md#show) | [ไทย](09-kernel-objects.th.md) |
| A kernel: reading the image to load | [Teach](10-kernel-image.md#teach) | [Read](10-kernel-image.md#read) | [Show](10-kernel-image.md#show) | [ไทย](10-kernel-image.th.md) |
| A kernel: counters that two CPUs share | [Teach](11-kernel-counters.md#teach) | [Read](11-kernel-counters.md#read) | [Show](11-kernel-counters.md#show) | [ไทย](11-kernel-counters.th.md) |
| A kernel: a lock and a one-time setup | [Teach](12-kernel-locks.md#teach) | [Read](12-kernel-locks.md#read) | [Show](12-kernel-locks.md#show) | [ไทย](12-kernel-locks.th.md) |
| A kernel: where is the hardware? | [Teach](13-kernel-hardware.md#teach) | [Read](13-kernel-hardware.md#read) | [Show](13-kernel-hardware.md#show) | [ไทย](13-kernel-hardware.th.md) |

## Data formats

| lesson | Teach | Read | Show | Thai |
|---|---|---|---|---|
| Data formats: MessagePack and CBOR | [Teach](14-data-formats.md#teach) | [Read](14-data-formats.md#read) | [Show](14-data-formats.md#show) | [ไทย](14-data-formats.th.md) |
| Data formats: XML | [Teach](15-xml.md#teach) | [Read](15-xml.md#read) | [Show](15-xml.md#show) | [ไทย](15-xml.th.md) |
| Reading a database: SQLite | [Teach](35-sqlite.md#teach) | [Read](35-sqlite.md#read) | [Show](35-sqlite.md#show) | [ไทย](35-sqlite.th.md) |

## Mail

| lesson | Teach | Read | Show | Thai |
|---|---|---|---|---|
| Mail: reading a message | [Teach](16-mail-message.md#teach) | [Read](16-mail-message.md#read) | [Show](16-mail-message.md#show) | [ไทย](16-mail-message.th.md) |

## Windows (jexui)

| lesson | Teach | Read | Show | Thai |
|---|---|---|---|---|
| A window: layout and events | [Teach](17-gui-layout.md#teach) | [Read](17-gui-layout.md#read) | [Show](17-gui-layout.md#show) | [ไทย](17-gui-layout.th.md) |

## Networking

| lesson | Teach | Read | Show | Thai |
|---|---|---|---|---|
| Networking: cookies | [Teach](18-cookies.md#teach) | [Read](18-cookies.md#read) | [Show](18-cookies.md#show) | [ไทย](18-cookies.th.md) |
| Networking: uploading a file | [Teach](19-uploads.md#teach) | [Read](19-uploads.md#read) | [Show](19-uploads.md#show) | [ไทย](19-uploads.th.md) |
| A web server and a web client | [Teach](34-http.md#teach) | [Read](34-http.md#read) | [Show](34-http.md#show) | [ไทย](34-http.th.md) |

