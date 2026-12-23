# `<jexgui>` — the frame of a graphical app: the widgets of ui on any Canvas2d with the screens, events and timers of app

Version 0.1.0 · source: [`libs/jexgui.j`](../libs/jexgui.j) · license MPL-2.0

## Install and use

```
jex install jexgui        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove jexgui         # take it away
```

In your program:

```
#import <jexgui>
```

Build: `jexcmp program.jex -o program`

## What it is

The glue of a graphical front: `<ui>` draws the widgets on any `Canvas2d` (SoftCanvas, GlCanvas, TermCanvas ...), `<app>` keeps the screens, the events and the timers, and `Jexgui` takes the touch and the keys, runs one frame in the right order and says whether the picture changed. With a `SoftCanvas` the whole thing runs without a display, so an app can be tested frame by frame.

## The first minute

```
#import <jexgui>
void screen(void^ ctx) {
    Jexgui^ g = (Jexgui^)ctx;
    g^.ui.title("HOME");
    if g^.ui.button("PLAY") { g^.app.push("game"); }
}
Jexgui g = Jexgui::make("mygame", 400.0, 300.0);
bool shown = g.frame(@canvas, Time::now_ms(), screen, @g);
```

## The calls you need

| call | what it does |
|---|---|
| `Jexgui::make(name, w, h)` | an app with a Ui of design width `w` |
| `g.frame(canvas, now_ms, draw, ctx)` | one frame; true when the picture changed (then show it) |
| `g.touch(action, x, y)` | 1 down, 2 move, 3 up; also the app event `touch` |
| `g.key(code)` | the app event `key` |
| `g.ui` | the widgets (`button`, `toggle`, `slider` ...) |
| `g.app` | `push` `pop` `back`, `after` `every`, `next()` ... |

## Mistakes that people make

* Put the touch in before the frame that should see it; a button answers true in the frame of the lift.
* The function you give to `frame` must call the widgets in the same order every frame.
* Give the canvas of the window (`<popupcanvas>`, `<glapp>`, `<gpu>`) to `frame`; this library does not open a window.
* Pass a `Jexgui^` (`@g`) to a function, not the value: it frees itself.

## Memory

An `App` and a `Ui`; no picture of its own.

## Cost

One frame costs what `<ui>` costs; the answer `changed` lets the app skip showing a frame that did not change.

## See also

`<ui>`, `<app>`, `<softcanvas>`, `<popupcanvas>`, `<golden>`, `<jextui>`, `<jexcli>`.

## About (the header of the library)

```
jexgui 0.1.0 -- a graphical user interface frame for an app: the widgets of <ui> on any Canvas2d (SoftCanvas, GlCanvas, TermCanvas ...), the screens, events and timers of <app>, and one place that takes the touch and the keys and runs a frame.   #import <jexgui>   (license: MPL-2.0)
  void screen(void^ ctx) {                                       // your drawing of one frame: the widgets are called every frame, from the top down
      Jexgui^ g = (Jexgui^)ctx;
      g^.ui.title("HOME");
      if g^.ui.button("PLAY") { g^.app.push("game"); }
      g^.ui.toggle("SOUND", @sound);
  }
  Jexgui g = Jexgui::make("mygame", 400.0, 300.0);                // the name of the app (its settings folder), the size in design units
  bool shown = g.frame(@canvas, Time::now_ms(), screen, @g);     // one frame: the clock of the app moves, the widgets are drawn, true when the picture changed (show it only then: Ui::changed)
  g.touch(1, x, y);   g.touch(2, x, y);   g.touch(3, x, y);       // a finger down, moving, up (put in before the frame; the same numbers as <ui>)
  g.key(97);                                                       // a key: becomes the event "key" of the app
  while g.app.next() { ... g.app.kind  g.app.event_name()  g.app.x ... }      // the events: start, key, timer, quit, back ...
This is the glue of the front: nothing in it draws (<ui> does) and nothing in it keeps the screens (<app> does); it puts the touch into the Ui and the events into the App, runs the frame in the right order, and says whether the frame changed.
The window itself (opening it, the real touch events) is the job of <popupcanvas> / <glapp> / <gpu>: give their canvas to frame(). With a SoftCanvas the whole thing runs without a display (tests, pictures).
```

## Example

File `examples/jexgui.jex`; build and run it:

```
jexcmp examples/jexgui.jex -o jexgui && ./jexgui
```

```jex
// a screen of an app, run frame by frame on a canvas in memory: the idle frame is not a change, a tap on the button is
#import <stdlib>
#import <softcanvas>
#import <jexgui>

i64 plays = 0;
void screen(void^ ctx) {
    Jexgui^ g = (Jexgui^)ctx;
    g^.ui.title("HOME");
    if g^.ui.button("PLAY") { plays += 1; }
}

fnv main() {
    SoftCanvas sc;
    sc.make(200, 150);
    Jexgui g = Jexgui::make("jexgui-demo", 400.0, 300.0);
    g.app.set_dir("/tmp/jexgui-demo");
    jout << "first frame changed: " << g.frame(@sc, 1000, screen, @g) << "\n";
    jout << "idle frame changed: " << g.frame(@sc, 1000, screen, @g) << "\n";
    for k in 0..30 {
        if plays > 0 { break; }
        g.touch(1, 100, k * 5);
        g.frame(@sc, 2000 + k * 100, screen, @g);
        g.touch(3, 100, k * 5);
        g.frame(@sc, 2050 + k * 100, screen, @g);
    }
    jout << "the button was pressed: " << (plays > 0) << "\n";
    sc.free();
    g.free();
}
```

Output:

```
first frame changed: true
idle frame changed: false
the button was pressed: true
```
