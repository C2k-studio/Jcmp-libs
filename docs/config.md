# `<config>` — settings from four places: defaults, a settings file, the environment, the command line

Version 0.1.0 · source: [`libs/config.j`](../libs/config.j) · license MPL-2.0

## Install and use

```
jex install config        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove config         # take it away
```

In your program:

```
#import <config>
```

Build: `jexcmp program.jex -o program`

## What it is

One place for the settings of a program. The defaults are set in the code, a settings text (ini) replaces them, environment variables `PREFIX_NAME` replace that, and `--name=value` on the command line replaces everything; `source(name)` says which place a value came from.

## The first minute

```
#import <config>
Config c = Config::make("MYAPP");
c.default_value("screen.width", "80");
c.load_ini(text);   c.load_env();   c.load_args(Env::args());
i64 w = c.get_int("screen.width", 80);
c.free();
```

## The calls you need

| call | what it does |
|---|---|
| `Config::make(prefix)` | the prefix of the environment names |
| `default_value(name, value)` | a known name with its default |
| `load_ini(text)` | `[screen] width = 100` gives `screen.width` |
| `load_env()` | `MYAPP_SCREEN_WIDTH`, for the names known now |
| `load_args(words)` | `--a=b`, `--a b`, `--flag`, `--no-flag`, `--`; other words go to `c.rest` |
| `get` `get_int` `get_double` `get_bool` | read with a fallback |
| `has` `source` `dump` | look |

## Mistakes that people make

* Give every name a default before `load_env`: the environment is read only for names that are known (there is no way to list the variables of the environment).
* `--name value` (two words) works only for a known name whose value is not a yes / no word; write `--name=value` to be sure.
* A value that is not a number gives the fallback, not an error.
* Call `free()` at the end.

## Memory

Four lists of Strings, one entry for each name.

## Cost

A lookup walks the list: fine for a few hundred names.

## See also

`<ini>`, `<args>`, `<app>`, `<logger>`, `<savedata>`.

## About (the header of the library)

```
config 0.1.0 -- the settings of a program from four places, the later one wins: the defaults, a settings file (ini), the environment (PREFIX_NAME), the command line (--name=value).   #import <config>   (license: MPL-2.0)
  using Config;   // the short form: then write the calls without Config::   (the full form Config::name(...) always works)
  Config c = Config::make("MYAPP");                 // the prefix of the environment names: screen.width is looked for as MYAPP_SCREEN_WIDTH
  c.default_value("screen.width", "80");   c.default_value("colour", "on");      // every name that the program knows should have a default: the environment is only asked about known names
  c.load_ini(Fs::read_text("app.ini").take());      // [screen] width = 100  becomes screen.width = 100; names before a [section] have no dot
  c.load_env();                                     // MYAPP_SCREEN_WIDTH=120 changes screen.width
  c.load_args(Env::args());                         // --screen.width=140   --screen.width 140 (only for a known name whose value is not a yes / no word)   --colour (true)   --no-colour (false)   other words are kept in c.rest
  c.get("screen.width", "?")   c.get_int("screen.width", 80)   c.get_bool("colour", false)   c.get_double("scale", 1.0)   c.has("name")   c.source("screen.width")    // "default" "file" "env" "arg" or ""
  String all = c.dump();                            // one line "name = value  (source)" for each name, in the order they were first seen
A value from a later place replaces the earlier one. `--` alone ends the options (the rest are plain words). A bool is true for 1, true, yes, on and false for 0, false, no, off (any case); another text gives the fallback.
Names are written with letters, digits, _ . and -; in the environment name a . or - becomes _ and letters become capitals.
```

## Example

File `examples/config.jex`; build and run it:

```
jexcmp examples/config.jex -o config && ./config
```

```jex
// settings from the defaults, a settings text and the command line (the environment is read the same way with load_env)
#import <stdlib>
#import <config>

fnv main() {
    Config c = Config::make("DEMO");
    c.default_value("screen.width", "80");
    c.default_value("colour", "on");
    c.load_ini("[screen]\nwidth = 100\n");
    String[] argv = arr(4);
    argv.push("demo");
    argv.push("--colour=off");
    argv.push("file.txt");
    c.load_args(argv);
    jout << c.dump();
    jout << "width as a number: " << c.get_int("screen.width", 0) << ", colour: " << c.get_bool("colour", true) << ", plain words: " << c.rest.len << "\n";
    c.free();
}
```

Output:

```
screen.width = 100  (file)
colour = off  (arg)
width as a number: 100, colour: false, plain words: 1
```
