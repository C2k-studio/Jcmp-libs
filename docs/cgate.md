# cgate (libcgate) 0.2.0: the way to the network

`#import <cgate>`. The library under the tool `cgate` (was `jurl`); `cnf` and other tools use it too, so there is one copy of the code.

| Call | What it does |
|---|---|
| `Cgate::get(spec, to, quiet)` | fetch to the file `to` (`"-"` = the screen). `spec` is one address, or several parted by `\|` (mirrors): the first that works. The one that answered last is asked first the next time (the nearest mirror). |
| `Cgate::text(spec)` | the answer as a `String` (`Result<String, Error>`), mirrors in the same order. |
| `Cgate::fresh(spec, to, max_age)` | a cached file (an index): fetched only when `to` is missing or older than `max_age` seconds. |
| `Cgate::raw(url)` | a `github.com/USER/REPO/blob/REF/PATH` page becomes its raw file address. |
| `Cgate::name_of(url)` | the file name of an address (`index.html` when there is none). |

`http://` and `https://` are fetched by the language itself (TLS 1.3, the certificate is checked, a refusal is final). Other addresses (`file://`, `ftp://`) and servers with an older TLS go to `curl`, or `wget` when there is no curl.

| `Cgate::get_many(specs, tos, jobs, quiet)` | several files at once, `jobs` at a time, each in its own process. On a screen one line for each file (name, bar, percent, size, speed, time left) and one for the whole; without a screen a line when a file is done. Returns how many failed. |
| `Cgate::check_many(urls, jobs, quiet)` | a HEAD request to each address, all at once: code, size, address. Returns how many are not 2xx. |
| `Cgate::bar`, `size_text`, `speed_text`, `eta_text`, `head` | the pieces, so another tool draws the same look. |

Not yet: a kept connection (one TLS connection for several files of one server). Test: `tests/cgate_test.jex` (starts a small web server with python3).

## 0.2.2: a narrow screen
The line of a file in `Cgate::get_many` fits the width of the terminal: the name is shorter on a screen less than 70 wide, and when the line is still too long the speed and then the total size are left out, so a line never wraps (a wrapped line broke the redraw).

## 0.3.0: the scene "combo"
`Cgate::scene(true)` does nothing now (the radar is off since 0.6.7; owner, 2026-12-22): it used to make the radar of the library `anim` sweep over the bars of the files (a dot for each file: grey waiting, yellow coming, green done; a file whose name ends in `.sums` has none); at the end the scene goes away and the tool writes its own lines. Off with `Cgate::scene(false)`. Only on a terminal at least 40 wide.

## What it is

The way in and out of the machine to the network (the library under the tool `cgate`; `cnf` and others use it too): fetch a file or a text from an address with mirrors, cache an index, fetch several files at once, and draw the same download bar everywhere.

## The first minute

```
#import <cgate>
bool ok = Cgate::get("https://example.org/a|https://mirror.org/a", "a.bin", false);
jout << Cgate::size_text(1536000) << "\n";     // 1.5 MB
```

## The calls you need

| call | what it does |
|---|---|
| `get(spec, to, quiet)` | fetch to a file; `spec` has mirrors parted by `|` |
| `text(spec)` | the answer as a String (Result) |
| `fresh(spec, to, max_age)` | fetch only when the file is missing or old |
| `get_many(specs, tos, jobs, quiet)` `check_many(urls, jobs)` | several at once |
| `get_many_cb(specs, tos, jobs, quiet, done)` | the same; `done(index, ok)` is called as soon as each file ends, so a tool can use the finished files while the rest comes |
| `Cgate::stall(seconds)` | a file with no new byte for this long is given up (default 30; 0 never); the others go on |
| `raw(url)` `name_of(url)` | a GitHub page to its raw file / the file name |
| `size_text` `speed_text` `eta_text` `bar` | the pieces of the bar |

## Mistakes that people make

* A bar is drawn when the output is a terminal; pass `quiet` for scripts.
* A file is put in place only when it is complete (a `.part` file is renamed): do not read `to` while a fetch runs.
* Mirrors are tried in order: put the fastest first.
* `get_many` used to return only when ALL files were done and a silent server blocked for ever: since 0.7.0 a file that gets no byte for 30 s fails (`Cgate::stall`) and `get_many_cb` reports each file at once.
* A download that is killed by the stall limit is the child of `get_many`; a program that the child started (`curl`) is not killed with it.

## Memory

The file is written to disk while it arrives, not held in memory (a text answer is held whole).

## Cost

Network time; `get_many` runs `jobs` fetches at a time.

## See also

`<net>`, `<web>`, `<anim>`.

## Example

File `examples/cgate.jex`:

```jex
// the pure helpers of the download bar of cgate (no network is used here)
#import <stdlib>
#import <cgate>

fnv main() {
    jout << Cgate::size_text(1536000) << "\n";
    jout << Cgate::speed_text(2500000) << "\n";
    jout << Cgate::eta_text(75) << "\n";
    jout << Cgate::name_of("https://example.org/a/b/file.tar.gz") << "\n";
    jout << Cgate::raw("https://github.com/u/r/blob/main/x/y.txt") << "\n";
}
```

Output:

```
1.5 MB
2.5 MB/s
01:15
file.tar.gz
https://raw.githubusercontent.com/u/r/main/x/y.txt
```
