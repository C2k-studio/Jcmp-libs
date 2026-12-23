# 6.16 Settings: defaults, a file, the command line

For: someone new to the language. Subject: Libraries. Assumes: lesson 6.
Next: the page of each library (`docs/NAME.md`), the headers of the libraries, and `docs/LIBRARY-STYLE.md`

## Teach

1. Save the program as `settings.jex`; it needs `<config>` and `<ini>`.
2. `default_value` says which names the program knows and what they are when nobody says anything.
3. `load_ini` reads a settings file (here a text), `load_args` the command line: a later place wins.
4. Say where each value came from before you run: `screen.width`, `colour`, `scale`.

**Exercise:** Add the environment: what would `DEMO_SCALE=2` change, and what would its source be?

## Read

A program has settings: how wide, which colour, where to save. The same setting can come from four places, and the rule that people expect is: the later place wins. The defaults are first, then the settings file (`[screen]` with `width = 100` is the name `screen.width`), then the environment (`DEMO_SCREEN_WIDTH`), then the command line (`--screen.width=140`, `--no-colour`). `<config>` does the whole stack and remembers where each value came from (`default`, `file`, `env`, `arg`), which is what you need when a person asks "why is it 140?". Words on the command line that are not options are kept in `rest`. `<ini>` is the small tool underneath: it reads and writes the `[section]` and `name = value` file (a line that starts with `#` or `;` is a note, and it is not kept when the file is written back). For other file formats see `Toml` in the standard library; yaml is not written yet.

## Show

```jex
#import <stdlib>
#import <config>
#import <ini>

void main() {
    Config c = Config::make("DEMO");
    c.default_value("screen.width", "80");
    c.default_value("colour", "on");
    c.default_value("scale", "1.5");
    c.load_ini("# a note\n[screen]\nwidth = 100\n");
    String[] args = arr(4);
    args.push("prog");
    args.push("--screen.width=140");
    args.push("--no-colour");
    args.push("extra");
    c.load_args(args);
    jout << c.get_int("screen.width", 0) << " " << c.get_bool("colour", true) << " " << c.source("screen.width") << " " << c.source("scale") << " " << c.rest[0] << "\n";
    jout << c.dump();
    Ini f = Ini::parse("[screen]\nwidth = 80\n");
    f.set("screen", "width", "100");
    f.set("audio", "volume", "7");
    jout << f.text();
    args.free();
}
```

Run it: `jexcmp 57-settings.jex -o prog && ./prog`. The output is:

```text
140 false arg default extra
screen.width = 140  (arg)
colour = false  (arg)
scale = 1.5  (default)
[screen]
width = 100
[audio]
volume = 7
```

The file says `screen.width = 100`, then the command line says 140: the width is 140 and its source is `arg`. `--no-colour` turns `colour` off: `false`. `scale` was never changed: source `default`. The word `extra` is not an option: it is in `rest`. The dump shows each name in the order the defaults were given, with the value and the source. Then `<ini>`: the file `[screen]` / `width = 80` gets `width` changed to 100 and a new section `[audio]` with `volume = 7`.
