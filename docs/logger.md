# `<logger>` — logs that a program and a person can search: levels, fields, logfmt or JSON, files that turn over

Version 0.1.0 · source: [`libs/logger.j`](../libs/logger.j) · license MPL-2.0

## Install and use

```
jex install logger        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove logger         # take it away
```

In your program:

```
#import <logger>
```

Build: `jexcmp program.jex -o program`

## What it is

Structured logging: a line has a time, a level, the name of the part of the program, a message and `key=value` fields, written as logfmt or as one JSON object per line, to the error output or to a file that is turned over when it gets big. The std `Log` stays the quick way to print a line; this is for programs that keep logs.

## The first minute

```
#import <logger>
Logger log = Logger::make("app");
log.field("request", "42");
log.info("started");
log.free();
```
writes `ts=2026-12-23T10:15:30.123Z level=info logger=app msg="started" request=42`.

## The calls you need

| call | what it does |
|---|---|
| `Logger::make(name)` | a logger; `free()` at the end |
| `debug` `info` `warn` `error` | a line at a level (the default level 1 hides debug) |
| `set_level(n)` | the lowest level written |
| `field(key, value)` | a field on every following line |
| `with_kv(level, msg, key, value)` | a line with a field of its own |
| `json(true)` | JSON lines |
| `to_file(path, max_bytes, keep)` `to_stderr()` | where the lines go; a big file becomes `path.1`, `.2` ... |
| `Logger::format(...)` `Logger::iso(ms)` | the pure parts |

## Mistakes that people make

* Never put a password or a token in a field: logs are kept and shared.
* In logfmt a key has its spaces, `=`, quotes and control characters changed to `_`; in JSON the key is kept.
* One logger for each thread writing to the same file: it is not made for two writers.
* The time is UTC from the clock of the machine.

## Memory

A few Strings for the name, the path and the fields; free the logger at the end.

## Cost

A line costs one append to a file (and one stat when a size limit is set).

## See also

`<host>`, `<app>`, `<process>`, the std `Log`.

## About (the header of the library)

```
logger 0.1.0 -- logs that a program (and a person) can search: levels, a name, key=value fields, a time, as a line of logfmt or of JSON; to the error output or to a file that is turned over when it is big.   #import <logger>   (license: MPL-2.0)
  using Logger;   // the short form: then write the calls without Logger::   (the full form Logger::name(...) always works)
  Logger log = Logger::make("app");              // the name of the part of the program
  log.info("started");   log.warn("slow");   log.error("failed");   log.debug("detail");        // levels: debug 0, info 1, warn 2, error 3; log.set_level(1) hides debug (the default is 1)
  log.field("request", "42");                    // from now on every line of this logger carries request=42
  log.with_kv(2, "disk nearly full", "free_mb", "310");     // one line with a field of its own: level, message, name, value
  log.json(true);                                // lines as JSON objects, one for each line (logfmt otherwise)
  log.to_file("app.log", 1000000, 3);            // append to the file instead of stderr; over 1000000 bytes the file becomes app.log.1 (and .1 becomes .2 ... up to 3 old files)
  ts=2026-12-23T10:15:30.123Z level=info logger=app msg="started" request=42        (logfmt)       {"ts":"2026-12-23T10:15:30.123Z","level":"info","logger":"app","msg":"started","request":"42"}     (JSON)
The time is UTC from the clock of the machine. In logfmt a key has its spaces, =, quotes, backslashes and control characters changed to _ . A value with a space, a quote, an = or a control character is written in quotes with \" \\ \n \r \t escapes (JSON: also \u00XX); other text is written as it is (UTF-8 stays UTF-8).
Logger::format(ms, level, name, msg, keys, vals, as_json) gives the line without writing it (for tests and for your own sink). A logger is not safe for two threads writing to the same file at once: use one for each thread.
```

## Example

File `examples/logger.jex`; build and run it:

```
jexcmp examples/logger.jex -o logger && ./logger
```

```jex
// the same event as a line of logfmt and as a line of JSON (the time is the clock, so only the format is shown)
#import <stdlib>
#import <logger>

fnv main() {
    String[] keys = arr(2);
    String[] vals = arr(2);
    keys.push("request");
    vals.push("42");
    keys.push("path");
    vals.push("/a b");
    jout << Logger::format(1766484930123, 1, "app", "started \"now\"", keys, vals, false) << "\n";
    jout << Logger::format(1766484930123, 2, "app", "slow", keys, vals, true) << "\n";
}
```

Output:

```
ts=2025-12-23T10:15:30.123Z level=info logger=app msg="started \"now\"" request=42 path="/a b"
{"ts":"2025-12-23T10:15:30.123Z","level":"warn","logger":"app","msg":"slow","request":"42","path":"/a b"}
```
