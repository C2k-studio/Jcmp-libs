# `<sysinfo>` — facts about the machine, and a way to run a program, in one place

Version 0.1.0 · source: [`libs/sysinfo.j`](../libs/sysinfo.j) · license MPL-2.0

## Install and use

```
jex install sysinfo        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove sysinfo         # take it away
```

In your program:

```
#import <sysinfo>
```

Build: `jexcmp program.jex -o program`

## What it is

A door to the machine: who and where you are (pid, uid, home, folder, host name, kernel), what the machine has (processor, number of cpus, memory, free disk, uptime) and how to run a program. It forwards to the libraries that own the work (`<host>`, `<process>`, `<cpuinfo>`); it adds no new way to do anything. The std library already has a module `<system>` (Env, Proc, Term, Input, Log), so this one has another name.

## The first minute

```
#import <sysinfo>
jout << Sysinfo::report();
Output o = Sysinfo::run_line("echo hi");
```

## The calls you need

| call | gives |
|---|---|
| `Sysinfo::info()` | a `SysFacts`: `os arch cpus mem_total_kb mem_free_kb pid uid home cwd hostname kernel uptime_s disk_free_kb` (`free()` it) |
| `Sysinfo::report()` | the same as text, a line for each fact |
| `Sysinfo::run(cmd, args)` `run_line(line)` | an `Output` (status, out, err); status 127 when it could not start |
| `Sysinfo::env(name, fallback)` `now_ms()` `sleep_ms(ms)` | small helpers |

## Mistakes that people make

* A fact that the system hides is -1 or "unknown" (Android closes `/proc/version`, `/proc/uptime` and the host name to apps): test before you trust it.
* `os` is "android" when `/system/bin` is there; "linux" otherwise; "windows" is compiled in on Windows.
* `run_line` uses a shell: quote any text of a user (`<shlex>`).
* Free the `SysFacts` and the `Output` you get.

## Memory

A few Strings.

## Cost

One read of `/proc` files and a few system calls for `info`.

## See also

`<host>`, `<process>`, `<cpuinfo>`, `<logger>`, `<config>`, the std `<system>`.

## About (the header of the library)

```
sysinfo 0.1.0 -- one place to ask about the machine and to run things on it: who and where you are, how much memory and disk, which processor, and run a program: a facade over <host>, <process>, <cpuinfo> and the std Env / Time.   #import <sysinfo>   (license: MPL-2.0)
  using Sysinfo;   // the short form: then write the calls without Sysinfo::   (the full form Sysinfo::name(...) always works)
  SysFacts i = Sysinfo::info();                   // i.os ("linux", "android", "windows"), i.arch ("aarch64", "x86_64" ...), i.cpus, i.mem_total_kb, i.mem_free_kb, i.pid, i.uid, i.home, i.cwd, i.hostname, i.kernel, i.uptime_s, i.disk_free_kb (of the folder you are in)
  jout << Sysinfo::report() << "\n";                // the same as lines of text, one fact on each line (a value that cannot be read is "unknown")
  Output o = Sysinfo::run_line("echo hi | tr a-z A-Z");     // a line for /bin/sh: o.status, o.out, o.err; status 127 when it could not start   (Sysinfo::run(cmd, args) runs one program without a shell)
  String v = Sysinfo::env("EDITOR", "vi");   Sysinfo::now_ms();   Sysinfo::sleep_ms(50);
The std library already has a module <system> (Env, Proc, Term, Input, Log): this one is named sysinfo because of that. This is a door, not a new implementation: every call forwards to the library that owns the work (<host> for files and numbers of the machine, <process> for programs, <cpuinfo> for the processor). Read their pages for the details and the limits
(on Android some files of /proc are closed to apps: hostname, kernel and uptime then say "unknown" / -1). Linux and Android; on Windows the numbers of /proc are -1 and run answers an Error.
```

## Example

File `examples/sysinfo.jex`; build and run it:

```
jexcmp examples/sysinfo.jex -o sysinfo && ./sysinfo
```

```jex
// facts about the machine, and a line run through the shell
#import <stdlib>
#import <sysinfo>

fnv main() {
    jout << Sysinfo::report();
    Output o = Sysinfo::run_line("echo hello | tr a-z A-Z");
    jout << "run_line gave: " << o.out;
    o.free();
}
```

Output:

```
os          android
arch        aarch64
cpus        8
memory      7607448 kB, available 1101736 kB
disk free   11796716 kB
pid         31821
uid         10206
home        /data/data/com.termux/files/home
cwd         /data/data/com.termux/files/home/lwork/Jcmp-libs
hostname    unknown
kernel      unknown
uptime      -1 s
run_line gave: HELLO
```
