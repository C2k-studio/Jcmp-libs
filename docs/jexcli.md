# `<jexcli>` — the command line of a tool, described once: parse, help pages and wrong-word messages by the standard

Version 0.1.0 · source: [`libs/jexcli.j`](../libs/jexcli.j) · license MPL-2.0

## Install and use

```
jex install jexcli        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove jexcli         # take it away
```

In your program:

```
#import <jexcli>
```

Build: `jexcmp program.jex -o program`

## What it is

The command line standard of docs/CLI-STANDARD.md as a library: you declare the commands (with groups), the arguments and the flags of a tool once, and get the parse, the help pages (`tool`, `tool help`, `tool COMMAND --help`) and the messages for a wrong command, subcommand or flag (the word marked with ^, the word that was meant, what exists) from that one description. It grows out of `<cli>` (the wrong-word engine) and takes the place of the loop that each tool wrote for itself.

## The first minute

```
#import <jexcli>
Jexcli c = Jexcli::make("demo", "0.1.0", "a small demo tool");
c.command("", "greet", "say hello");
c.arg("greet", "NAME", true);
JexcliResult r = c.parse(Env::args());
if r.exit_code != 0 { jerr << r.message; return; }
```

## The calls you need

| call | what it does |
|---|---|
| `Jexcli::make(tool, version, summary)` | start a description |
| `c.command(group, name, summary)` | a command (a group word makes a two-level command) |
| `c.arg(command, NAME, required)` | an argument; the command is `"run"` or `"distro add"` |
| `c.flag(command, long, short, VALUE, summary)` `c.choices(command, long, "a b c")` | a flag (VALUE "" for yes / no) and its allowed values |
| `c.example(command, text)` | a line for the page |
| `c.parse(words)` | a `JexcliResult` |
| `r.exit_code` `r.message` `r.help` `r.version` | 0 or 2; the page or the error; the person asked for help / the version |
| `r.group` `command` `arg(i)` `flag(name)` `has(name)` `value(name, fallback)` | what was typed |
| `c.help_page(w)` `c.command_page(path, w)` `c.usage_line(path)` | the pages as text |

## Mistakes that people make

* Write the group word in the command path of args and flags: `c.arg("distro add", ...)`.
* The standard flags `-h --help -V --version` are there without being declared.
* Not here yet: several short letters in one word (`-abc`) and a flag given twice.
* A `Jexcli` moves when passed by value: pass `Jexcli^` (`@c`) to a function; free the `JexcliResult` and the `Jexcli`.
* Exit with `r.exit_code` (2 for a wrong word), as the standard says.

## Memory

Small lists of Strings for the description; a result holds the words it matched.

## Cost

Every lookup walks the lists: a tool has tens of commands, not thousands.

## See also

`<cli>`, `<args>`, `<config>`, `<ansi>`, `<jextui>` and `<jexgui>` (the other two of the family), docs/CLI-STANDARD.md.

## About (the header of the library)

```
jexcli 0.1.0 -- the command line of a tool as the standard says (docs/CLI-STANDARD.md): declare the commands, flags and arguments once; get the parse, the help pages and the wrong-word messages from that one description.   #import <jexcli>   (license: MPL-2.0)
  using Jexcli;   // the short form: then write the calls without Jexcli::   (the full form Jexcli::name(...) always works)
  Jexcli c = Jexcli::make("simucli", "1.2.0", "run programs of other machines");
  c.command("", "run", "run a program");                    // group, name, one line   (a group is a word that holds commands: c.command("distro", "list", "list the systems"))
  c.arg("run", "PROGRAM", true);                            // command ("distro list" for a group), a name in capitals, required
  c.flag("run", "output", "o", "FILE", "where the output goes");     // command, long name, short letter ("" none), the name of its value ("" for a yes / no flag), one line
  c.choices("run", "format", "text json csv");                // the values that a flag takes (a different one is an error that lists them)
  c.example("run", "simucli run hello.elf -o out.txt");
  JexcliResult r = c.parse(Env::args());                    // words[0] is the tool and is skipped
  if r.exit_code != 0 { jerr << r.message; return; }       // 2 for a wrong word (the message names the level, marks the word with ^, says which was meant and what exists)
  if r.help { jout << r.message; return; }                  // -h / --help / the word help: the page; r.version: the version line
  r.group  r.command  r.arg(0)  r.flag("output")  r.has("json")  r.value("format", "text")        // what was typed (a flag may be given by its short letter)
  c.help_page(78)   c.command_page("run", 78)   c.usage_line("distro list")        // the pages as text, wrapped at a width
Every tool has -h --help -V --version without declaring them. `--` ends the flags; arguments and flags may mix; `--name VALUE`, `--name=VALUE` and `-n VALUE` are the same. Not here: several short letters in one word (-abc), a flag that may be given twice.
The order of the checks is the standard's: command or group, subcommand, flags, arguments (count), values. It stops at the first wrong word. A struct that frees itself moves when passed by value: pass a Jexcli^ (@c) to a function.
```

## Example

File `examples/jexcli.jex`; build and run it:

```
jexcmp examples/jexcli.jex -o jexcli && ./jexcli
```

```jex
// the command line of a tool, described once: the parse, a wrong word, the help page
#import <stdlib>
#import <jexcli>

fnv main() {
    Jexcli c = Jexcli::make("demo", "0.1.0", "a small demo tool");
    c.command("", "greet", "say hello");
    c.arg("greet", "NAME", true);
    c.flag("greet", "shout", "s", "", "in capitals");
    c.example("greet", "demo greet Ann --shout");
    String[] good = arr(4);
    good.push("demo"); good.push("greet"); good.push("Ann"); good.push("-s");
    JexcliResult r = c.parse(good);
    jout << "command " << r.command << ", name " << r.arg(0) << ", shout " << r.has("shout") << "\n";
    r.free();
    String[] bad = arr(2);
    bad.push("demo"); bad.push("gret");
    JexcliResult e = c.parse(bad);
    jout << "exit code " << e.exit_code << "\n" << e.message;
    e.free();
    jout << c.command_page("greet", 78);
    c.free();
}
```

Output:

```
command greet, name Ann, shout true
exit code 2
demo: unknown command "gret"

  demo gret
       ^^^^

did you mean:  demo USAGE
  demo greet NAME [flags]

say hello

ARGUMENTS
  NAME

FLAGS
  -s, --shout              in capitals
  -h, --help               show this page
  -V, --version            show the version

EXAMPLES
  demo greet Ann --shout
```
