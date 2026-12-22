# `<app>` — the skeleton of an app that is its own program: screens, events, timers, settings

Version 0.1.0 · source: [`libs/app.j`](../libs/app.j) · license MPL-2.0

## Install and use

```
jex install app        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove app         # take it away
```

In your program:

```
#import <app>
```

Build: `jexcmp program.jex -o program`

## What it is

The part every app needs and no drawing library gives: a stack of screens, a queue of events, timers, settings kept in the user's config folder, and a clean start and end. It draws nothing and has no clock or thread of its own, so a whole session can be played by hand in a test. Draw with `<ui>`, `<popupcanvas>`, `<gpu>` or the terminal; the app is a normal program, with no browser inside.

## The first minute

```
#import <app>
App a = App::make("notes");
a.push("home");
while a.running() {
    a.tick(now_ms);
    while a.next() { if a.kind == "back" { a.back(); } }
    // draw a.screen()
}
a.free();
```

## The calls you need

| call | what it does |
|---|---|
| `App::make(name)` | a new app; the event `start` waits |
| `push` `pop` `replace` `back` `screen` `depth` | the stack of screens; `back` on the last screen ends the app |
| `post(kind, name, x, y)` `next()` | the queue; after `next()` read `a.kind`, `a.event_name()`, `a.x`, `a.y` |
| `tick(now_ms)` | tell the time; due timers become `timer` events |
| `after(ms, name)` `every(ms, name)` `cancel(id)` | timers |
| `quit` `pause` `resume` `running` | the life of the app |
| `set` `get` `set_int` `get_int` `set_bool` `get_bool` | settings |
| `load()` `save()` `data_dir()` `set_dir(path)` | settings on disk, in `~/.config/<name>` |

## Mistakes that people make

* Do not pass an `App` to a function by value (it moves): pass `App^` (`@a`) or use it where it lives.
* The time only grows; `tick` with an older time is ignored.
* An event name is read with `a.event_name()`; a late `every` fires once for each missed period.
* Call `a.free()` at the end.
* `save()` is not automatic: call it when a setting changes or at `quit`.

## Memory

A few arrays of one entry for each waiting event, timer and setting; at most 1024 events and 64 timers.

## Cost

`tick` looks at every timer once for each event it posts (at most 64 timers).

## See also

`<ui>`, `<popupcanvas>`, `<gamelib>`, `<savedata>`, `<host>`, `<dialog>`.

## About (the header of the library)

```
app 0.1.0 -- the skeleton of an app that is its own program (no browser inside): screens that stack, a queue of events, timers, settings kept in a folder of the user, a clean start and end.   #import <app>   (license: MPL-2.0)
  using App;   // the short form: then write the calls without App::   (the full form App::name(...) always works)
  App a = App::make("notes");                  // the name is also the folder of the settings: ~/.config/notes
  a.push("home");                              // screens are names; the one on top is a.screen(); push / pop / replace / back move between them
  a.load();                                    // the settings of the last run (nothing is wrong when there are none)
  a.every(1000, "clock");                      // a timer: an event "timer" named "clock" every 1000 ms (after(ms, name) once)
  while a.running() {
      a.tick(now_ms);                          // tells the app what time it is (a number that only grows: Time::mono_ns() / 1000000); due timers become events
      while a.next() {                         // the events in the order they happened: a.kind ("start" "tap" "key" "timer" "back" "pause" "resume" "quit"), a.event_name(), a.x, a.y
          String who = a.event_name();   if a.kind == "tap" && who == "open" { a.push("editor"); }
          if a.kind == "back" { a.back(); }    // back: the screen below, or the end of the app when there is only one
      }
      draw(a.screen());   // with <ui> or <popupcanvas> or the terminal: this library does not draw
  }
  a.set("theme", "dark");  a.set_int("font", 14);  String t = a.get("theme", "light");  a.save();
The library keeps no clock and no thread: everything depends on what you tell it (post, tick), so a test can play a whole session by hand and get the same answer every time. Events are kept at most 1024 at a time (the oldest is
dropped); at most 64 timers; `every` that was late fires once for each missed period (at most 100). Settings are lines name=value in <data_dir>/settings.txt, written to a temp file first and renamed.
```

## Example

File `examples/app.jex`; build and run it:

```
jexcmp examples/app.jex -o app && ./app
```

```jex
// a whole session of an app played by hand: screens, a timer, back, settings
#import <stdlib>
#import <app>

fnv main() {
    App a = App::make("demo");
    a.set_dir("/tmp/jex-app-demo");
    a.push("home");
    a.every(500, "clock");
    a.tick(0);
    a.post("tap", "open", 10, 20);
    a.tick(1200);
    while a.next() {
        jout << a.kind << " " << a.event_name() << "\n";
        String who = a.event_name();
        if a.kind == "tap" && who == "open" { a.push("editor"); }
    }
    jout << "screen: " << a.screen() << ", depth " << a.depth() << "\n";
    a.set("theme", "dark");
    a.save();
    a.back();
    jout << "after back: " << a.screen() << "\n";
    a.back();
    jout << "running: " << a.running() << "\n";
    a.free();
}
```

Output:

```
start 
tap open
timer clock
timer clock
screen: editor, depth 2
after back: home
running: false
```
