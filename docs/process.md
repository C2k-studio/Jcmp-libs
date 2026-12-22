# `<process>` — run another program and get its output, errors and exit code back

Version 0.1.0 · source: [`libs/process.j`](../libs/process.j) · license MPL-2.0

## Install and use

```
jex install process        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove process         # take it away
```

In your program:

```
#import <process>
```

Build: `jexcmp program.jex -o program`

## What it is

Run a program with arguments, extra environment, a folder, an input text and a time limit, and get back what it wrote to out and to err, its exit code and whether the limit ended it. Output and errors are read at the same time, so a program that writes a lot never gets stuck.

## The first minute

```
#import <process>
String[] none = arr(1);
Result<Output, Error> r = Process::sh("echo hi | tr a-z A-Z");
Output o = r.take();
jout << o.out;      // HI
```

## The calls you need

| call | gives |
|---|---|
| `Process::run(cmd, args, env, cwd, input, timeout_s)` | `Output` (a Result) |
| `Process::sh(line)` | the same for `/bin/sh -c line` |
| `Process::which(name)` | the full path, or "" |
| `o.status` | exit code; 128 + n for signal n; 127 when it could not start |
| `o.out` `o.err` `o.timed_out` | what it wrote; true when the limit killed it (status 137) |

## Mistakes that people make

* `env` entries are `"NAME=value"`; the new program also gets your own environment.
* A shell line is a shell line: put user text into it only after you quote it (see `<shlex>`), or use `run` with separate arguments.
* A timeout of 0 means no limit.
* Exit code 127 means "could not start", also when the folder does not exist.
* Not written for Windows: an Error.

## Memory

`Output` has a `free(self)`: it gives back `out` and `err` when it goes out of scope; the output is held whole in memory.

## Cost

A fork and an exec, plus a look at the pipes every 50 ms at most; the data moves as fast as the program writes.

## See also

`<shlex>`, `<host>`, `<jobs>`, the std `Proc`.

## About (the header of the library)

```
process 0.1.0 -- run another program and get everything back: its output, its error text, its exit code; give it input, a folder, its own environment, a time limit.   #import <process>   (license: MPL-2.0)
  using Process;   // the short form: then write the calls without Process::   (the full form Process::name(...) always works)
  String[] args = arr(2);  args.push("-l");  args.push("/tmp");
  Result<Output, Error> r = Process::run("ls", args, empty_list, "", "", 0);   Output o = r.take();     // command, arguments, extra environment, folder, input text, time limit in seconds (0: none)
  o.status (the exit code; 128 + n when the program was killed by signal n; 127 when it could not be started)   o.out (what it wrote)   o.err (what it wrote as errors)   o.timed_out (true when the limit ended it)
  Process::sh("echo hi | tr a-z A-Z")      // Result<Output, Error>: a line for /bin/sh -c
  Process::which("python3")                // the full path of a program found in PATH, or ""
  Process::run("cat", none, none, "", "hello", 5)   // the input text is written to the program; here cat gives it back in o.out
The environment of the new program is yours plus the entries you give as "NAME=value" (an entry with a name that exists replaces it). Output and errors are read at the same time (a program that writes a lot cannot get stuck),
bytes of any value come back. Linux and Android only (Windows: an Error). A program that is killed by the time limit has o.timed_out true and status 137.
```

## Example

File `examples/process.jex`; build and run it:

```
jexcmp examples/process.jex -o process && ./process
```

```jex
// run programs: their output, their errors, their exit code, and a time limit
#import <stdlib>
#import <process>

fnv main() {
    String[] none = arr(1);
    String[] args = arr(2);
    args.push("-c");
    args.push("echo to-out; echo to-err >&2; exit 3");
    Result<Output, Error> r = Process::run("sh", args, none, "", "", 0);
    Output o = r.take();
    jout << "status " << o.status << " out " << o.out << "err " << o.err;
    Result<Output, Error> c = Process::run("cat", none, none, "", "hello", 5);
    Output co = c.take();
    jout << "cat gave back: " << co.out << "\n";
    String[] args5 = arr(1);
    args5.push("5");
    Result<Output, Error> s = Process::run("sleep", args5, none, "", "", 1);
    Output so = s.take();
    jout << "sleep 5 with a limit of 1 s: timed out " << so.timed_out << ", status " << so.status << "\n";
}
```

Output:

```
status 3 out to-out
err to-err
cat gave back: hello
sleep 5 with a limit of 1 s: timed out true, status 137
```
