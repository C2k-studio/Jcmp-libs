# `<host>` — the machine your program runs on: files, links, folders, copy, walk, temp, system numbers

Version 0.1.0 · source: [`libs/host.j`](../libs/host.j) · license MPL-2.0

## Install and use

```
jex install host        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove host         # take it away
```

In your program:

```
#import <host>
```

Build: `jexcmp program.jex -o program`

## What it is

What the std library does not give: the details of a file (size, permissions, time), links, permissions, copy, a walk over a folder tree, a safe `remove_all`, temp folders, and numbers of the machine (pid, uid, cpus, memory, free disk, kernel). Written on the system calls of `Sys`, so it needs nothing else.

## The first minute

```
#import <host>
String d = Host::temp_dir("job");
Fs::write_text(Path::join(d, "a.txt"), "hello");
Host::copy(Path::join(d, "a.txt"), Path::join(d, "b.txt"));
jout << Host::walk(d).len << " files\n";
Host::remove_all(d);
```

## The calls you need

| call | gives |
|---|---|
| `info(p)` | `FileInfo`: size, mode, mtime, is_file, is_dir (a Result) |
| `is_file` `is_dir` `is_link` `size` `mode` `mtime` | quick answers (-1 / false when missing) |
| `chmod(p, mode)` `symlink(target, name)` `read_link(p)` | permissions and links |
| `copy(from, to)` | bytes copied; keeps the permissions |
| `walk(folder)` | every path under it, relative |
| `remove_all(p)` | a file or a whole tree (refuses "", "/", ".", "..") |
| `temp_dir(prefix)` | a new folder in TMPDIR or /tmp |
| `pid` `uid` `gid` `home` `cwd` `hostname` `kernel` | who and where |
| `cpu_count` `mem_total_kb` `mem_available_kb` `uptime_s` `disk_free_kb(p)` | the machine |

## Mistakes that people make

* `remove_all` is the one call that deletes a tree: check the path you pass. It refuses the obvious disasters, not every wrong path.
* A mode is a number: 493 is 0755, 420 is 0644.
* On Android some of `/proc` is closed to apps: `hostname`, `kernel` and `uptime_s` then answer "" / -1. Test for that.
* `walk` does not enter links to folders (a loop would never end); they are listed as paths.
* You remove the temp folder yourself.

## Memory

`walk` holds the names of all the files; `copy` uses a buffer of 64 KB on the stack.

## Cost

One system call for each detail; `walk` and `remove_all` visit every entry once.

## See also

`<glob>`, `<savedata>`, `<kvstore>`, `<cpuinfo>`, the std `Fs`, `Dir`, `Path`.

## About (the header of the library)

```
host 0.1.0 -- the machine your program runs on: details of a file, copy and walk folders, links, permissions, temp files, who and where you are, memory and disk, the cpu.   #import <host>   (license: MPL-2.0)
  using Host;   // the short form: then write the calls without Host::   (the full form Host::name(...) always works)
  Result<FileInfo, Error> r = Host::info("notes.txt");   FileInfo f = r.take();       // f.size (bytes), f.mode (e.g. 420 = 0644), f.mtime (seconds since 1970), f.kind ("file", "dir", "other")
  Host::is_file(p)  Host::is_dir(p)  Host::is_link(p)  Host::mtime(p)  Host::chmod(p, 493)  Host::symlink("target", "name")  Host::read_link(p)
  Host::copy("a.txt", "b.txt")           // Result: the bytes copied; a file of any content (also bytes 0 and 255)
  String[] all = Host::walk("project");  // every file under a folder, as paths relative to it, in order, folders first-come (links are not followed)
  Host::remove_all(p)                    // a file, or a folder with everything in it (links are removed, not followed); refuses "", "/" and "."
  String d = Host::temp_dir("job");      // a new empty folder under the temp place (TMPDIR or /tmp), "" when it cannot be made; remove it yourself when done
  Host::pid()  Host::uid()  Host::hostname()  Host::home()  Host::cwd()  Host::kernel()  Host::cpu_count()  Host::mem_total_kb()  Host::mem_available_kb()  Host::uptime_s()  Host::disk_free_kb(path)
Linux and Android (and what they share): the system numbers come from /proc and /sys, a value that cannot be read is -1 (a number) or "" (a text); nothing stops. On Windows file details work and the /proc ones answer -1 / "".
Safe by default: every call that can fail gives a Result or an empty / -1 answer; remove_all is the only call that deletes more than one thing and it has the three refusals above.
```

## Example

File `examples/host.jex`; build and run it:

```
jexcmp examples/host.jex -o host && ./host
```

```jex
// the machine and its files: a temp folder, a copy, a walk, and numbers of the system
#import <stdlib>
#import <host>

fnv main() {
    String d = Host::temp_dir("demo");
    Fs::write_text(Path::join(d, "a.txt"), "hello");
    Host::copy(Path::join(d, "a.txt"), Path::join(d, "b.txt"));
    Host::chmod(Path::join(d, "b.txt"), 384);
    String[] files = Host::walk(d);
    for i in 0..files.len { jout << files[i] << " size " << Host::size(Path::join(d, files[i])) << " mode " << Host::mode(Path::join(d, files[i])) << "\n"; }
    jout << "cpus >= 1: " << (Host::cpu_count() >= 1) << ", memory known: " << (Host::mem_total_kb() > 0) << "\n";
    Host::remove_all(d);
    jout << "removed: " << !Host::is_dir(d) << "\n";
}
```

Output:

```
a.txt size 5 mode 384
b.txt size 5 mode 384
cpus >= 1: true, memory known: true
removed: true
```
