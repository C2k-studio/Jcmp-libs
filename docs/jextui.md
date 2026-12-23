# `<jextui>` — a terminal user interface: windows, buttons, check boxes, input lines, lists and progress bars with a focus moved by the keys

Version 0.1.0 · source: [`libs/jextui.j`](../libs/jextui.j) · license MPL-2.0

## Install and use

```
jex install jextui        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove jextui         # take it away
```

In your program:

```
#import <jextui>
```

Build: `jexcmp program.jex -o program`

## What it is

A user interface for the terminal that is drawn on a cell screen (`CliScreen` of `<cli>`), so the program, a test and a picture see the same text. Widgets: label, button, check box, input line (with a cursor, Thai and other UTF-8 letters), list (with scrolling) and progress bar, inside windows. The keys go in one at a time and the events come out as short texts; the library has no loop of its own.

## The first minute

```
#import <jextui>
Jextui t = Jextui::make(40, 8);
t.window(0, 0, 40, 8, "Login");
t.input("name", 8, 1, 14, "");   t.button("ok", 2, 5, "OK");
while true {
    String ev = t.key(Jextui::read(100));
    if ev == "button:ok" { break; }
    jout << "\x1b[H" << t.render();
}
```

## The calls you need

| call | what it does |
|---|---|
| `Jextui::make(w, h)` | the screen |
| `window` `label` `button` `check` `input` `list` `progress` | add widgets (an id is how you find one again) |
| `t.key(k)` | a key in; the event out: `button:id`, `check:id:1`, `input:id:text`, `list:id:n`, `pick:id:n` or "" |
| `t.render()` | the screen as text with colour codes; the focus is reversed |
| `t.text(id)` `checked(id)` `selected(id)` `set_progress(id, p)` `set_text` `focus_on(id)` `focused()` | read and change |
| `Jextui::decode(bytes)` `Jextui::read(ms)` | the key number of the bytes a terminal sends / one key from the terminal |
| `Jextui::TAB()` `ENTER()` `UP()` ... | the key numbers (the arrows are above the last Unicode letter) |

## Mistakes that people make

* Call `Term::raw_on()` before `Jextui::read` and `Term::raw_off()` before you leave.
* Write `render()` from the top left (`ESC [ H`) each time, not below the last picture.
* A widget id must be unique and not empty to be found by `text(id)`.
* The library does not wrap a long label; make the line fit.
* Free the `Jextui` at the end.

## Memory

One `CliScreen` and a few small lists for the widgets.

## Cost

`render()` draws every widget again (a screen is a few thousand cells).

## See also

`<cli>` (windows and the cell screen), `<jexcli>`, `<jexgui>`, `<termcanvas>`, `<menu>` (full-screen choosers).

## About (the header of the library)

```
jextui 0.1.0 -- a terminal user interface: labels, buttons, check boxes, input lines, lists and progress bars in windows, with a focus that moves by the keys; drawn on a cell screen (<cli> CliScreen), so a program, a test and a picture all see the same text.   #import <jextui>   (license: MPL-2.0)
  using Jextui;   // the short form: then write the calls without Jextui::   (the full form Jextui::name(...) always works)
  Jextui t = Jextui::make(50, 12);
  t.window(0, 0, 50, 12, "Settings");                                  // a frame with a title behind the widgets
  t.label("l1", 2, 2, "Name");   t.input("name", 8, 2, 20, "Ann");      // id, place, ... ; an id is how you find the widget again
  t.check("dark", 2, 4, "dark theme", false);   t.list("files", 2, 6, 20, 4, "a.txt\nb.txt\nc.txt");   t.progress("p", 26, 6, 20, 40);
  t.button("ok", 30, 10, "OK");
  String ev = t.key(Jextui::TAB());                                     // a key goes in; what happened comes out: "" nothing, "button:ok", "check:dark:1", "input:name:Anna", "list:files:1" (the line chosen with Enter is "pick:files:1")
  jout << t.render();                                                  // the screen as text with colour codes: the widget that has the focus is shown reversed
  t.text("name")   t.checked("dark")   t.selected("files")   t.set_progress("p", 80)   t.focus_on("ok")       // read and change a widget by its id
Keys are numbers: a letter is its code, Jextui::TAB() 9, ENTER() 13, ESC() 27, BACKSPACE() 127, UP() 1114112 (0x110000) and the next numbers: DOWN, PGUP, PGDN, HOME, END, LEFT, RIGHT, SHIFT_TAB, DELETE: above the last letter of Unicode, so no key of a letter is mistaken for them.
Jextui::decode("\x1b[A") turns the bytes that a terminal sends into one key number; Jextui::read(ms) reads one key from the real terminal (Term::raw_on first; -1 when none came). The library keeps no loop: you call key() for each key.
Tab and Shift-Tab move the focus over the widgets that can have it (button, check box, input, list); Space or Enter presses a button or turns a check box; an input takes letters, Backspace, Delete, Left, Right, Home and End; a list moves with Up, Down, PgUp, PgDn, Home, End and Enter picks.
```

## Example

File `examples/jextui.jex`; build and run it:

```
jexcmp examples/jextui.jex -o jextui && ./jextui
```

```jex
// a small form on a terminal screen: keys are put in one by one (a program reads them with Jextui::read), the picture is the same text
#import <stdlib>
#import <jextui>

fnv main() {
    Jextui t = Jextui::make(30, 7);
    t.window(0, 0, 30, 7, "Login");
    t.label("l", 2, 1, "Name");
    t.input("name", 8, 1, 14, "");
    t.check("remember", 2, 3, "remember me", false);
    t.button("ok", 2, 5, "OK");
    String typed = "Ann";
    for i in 0..typed.len { t.key(typed[i]); }
    t.key(Jextui::TAB());
    jout << t.key(32) << "\n";
    t.key(Jextui::TAB());
    jout << t.key(Jextui::ENTER()) << "\n";
    jout << "name is " << t.text("name") << ", remember is " << t.checked("remember") << "\n";
    t.free();
}
```

Output:

```
check:remember:1
button:ok
name is Ann, remember is true
```
