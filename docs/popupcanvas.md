# `<popupcanvas>` — the screen window of cmf as a canvas

Version 0.1.5 · source: [`libs/popupcanvas.j`](../libs/popupcanvas.j) · license MPL-2.0

## Install and use

```
jex install popupcanvas canvas2d softcanvas        # fetch it (once)
jex list                                     # every library; a * marks the ones installed
jex remove popupcanvas         # take it away
```

In your program:

```
#import <canvas2d>
#import <softcanvas>
#import <popupcanvas>
```

Build: `jexcmp program.jex -o program`

It uses: [`<canvas2d>`](canvas2d.md), [`<softcanvas>`](softcanvas.md) (installed with the same command above).

Draw with any code written for `<canvas2d>` and `<draw2d>` (rectangles, lines, circles, ellipses, text, pictures) into a window of the app; `present()` shows the picture, `poll()` brings the touches and the keys. The drawing is done by `<softcanvas>`; this library only opens the window, sends the picture and reads what the person does.

## About (the header of the library)

```
popupcanvas 0.1.4 -- the screen window of cmf as a canvas: draw with any code written for <canvas2d> / <draw2d>, then present().   #import <popupcanvas>
(needs jexcmp 1.2.41.0 or newer and the libraries canvas2d and softcanvas; license: MPL-2.0)

PopupCanvas win = PopupCanvas::open(480, 270);          // the window of the app; win.ok is false when this is not cmf (win.why says it)
Canvas2d^ c = @win.sc;                                  // what you draw into: the same calls as every Canvas2d (rect line circle image ...)
while win.alive {
c^.clear(Color::rgb(10, 20, 40));
c^.rect(20.0, 20.0, 100.0, 60.0, Color::rgb(255, 200, 60));
canvas_text(c, 24.0, 30.0, "HELLO", 4.0, Color::rgb(0, 0, 0));
win.present();                                      // the picture goes to the window
PopupEvent e = win.poll(30);                        // a touch or a key, waiting at most 30 ms (-1: until something comes)
if e.is_down() { ... e.x, e.y (dots of the picture), e.id (the finger: 0 or 1) ... }      // also is_move() is_up() is_key() is_closed() is_quit()
}
win.close();

Events (e.kind):  0 nothing came   7 another message of the app (e.msg: the words after 7777;)   1 a finger went down   2 a finger moved   3 a finger was lifted   4 a key (e.key: the letter, or
1001 up, 1002 down, 1003 right, 1004 left)   8 the window was closed with its cross   9 the person asked to end (Esc, q, Ctrl-C, Ctrl-D):
win.alive turns false for 8 and 9, so  while win.alive  ends by itself.
The window is at most 1920 x 1080 dots. The terminal is put in raw mode while the window is open and given back by close().
The same text works for the program in the screen window and for a program in a pseudo terminal that plays the part of the app (see tools/popupcanvas_test.py).
```

## Example

File `examples/popupcanvas.jex`; build and run it:

```
jexcmp examples/popupcanvas.jex -o popupcanvas && ./popupcanvas
```

```jex
#import <stdlib>
#import <popupcanvas>
#import <draw2d>

i64 main() {
    PopupCanvas win = PopupCanvas::open(320, 200);
    if !win.ok { jerr << "popupcanvas: " << win.why << "\n"; return 1; }
    Canvas2d^ c = @win.sc;
    i64 touches = 0;
    double px = 160.0;
    double py = 100.0;
    while win.alive {
        c^.clear(Color::rgb(10, 20, 40));
        draw_ellipse(c, px, py, 60.0, 40.0, Color::rgb(255, 200, 60));
        c^.rect(10.0, 10.0, 80.0, 20.0, Color::rgb(60, 160, 255));
        canvas_text(c, 14.0, 14.0, "POPUP", 3.0, Color::rgb(255, 255, 255));
        win.present();
        PopupEvent e = win.poll(100);
        if e.is_down() || e.is_move() { px = (double)e.x; py = (double)e.y; touches += 1; }
    }
    win.close();
    jout << "touches " << touches << "\n";
    return 0;
}
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `PopupEvent`

| field | type | what it is |
|---|---|---|
| `kind` | `i64` |  |
| `x` | `i64` |  |
| `y` | `i64` |  |
| `id` | `i64` |  |
| `key` | `i64` |  |
| `msg` | `String` | kind 7: another message of the app, the words after 7777; (for example  pos;1200;1;180000) |

| call | gives | what it does |
|---|---|---|
| `x.is_down()` | `bool` | a finger went down (x, y in dots of the picture, id 0 or 1) |
| `x.is_move()` | `bool` | a finger moved |
| `x.is_up()` | `bool` | a finger was lifted |
| `x.is_key()` | `bool` | a key: `key` is the letter, or 1001 up, 1002 down, 1003 right, 1004 left |
| `x.is_closed()` | `bool` | the window was closed with its cross |
| `x.is_quit()` | `bool` | the person asked to end: Esc, q, Ctrl-C or Ctrl-D |
| `x.is_message()` | `bool` |  |
| `x.is_back()` | `bool` | the back key of the phone, when `set_back` said there is a step to go back: take one step back in your menu |

### struct `PopupCanvas`

| field | type | what it is |
|---|---|---|
| `sc` | `SoftCanvas` | draw into this (Canvas2d^ c = @win.sc;) |
| `w` | `i64` |  |
| `h` | `i64` |  |
| `ok` | `bool` | the window is open |
| `alive` | `bool` | false once the window was closed or the person asked to end |
| `gone` | `bool` | the app told that the window is closed (so there is nothing left to close) |
| `why` | `String` | when ok is false: what is missing |
| `path` | `String` |  |
| `fd` | `i64` |  |
| `buf` | `char^` |  |
| `raw` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `PopupCanvas::available()` | `bool` | true in the terminal of cmf (the app answers the messages of the window there) |
| `PopupCanvas::open(i64 width, i64 height)` | `PopupCanvas` | open the window (at most 1920 x 1080 dots) and put the terminal in raw mode; `ok` is false, with the reason in `why`, when this is not cmf |
| `x.set_back(i64 n)` | `void` | tell the app how many steps back the program can take in its own menu: while it is above 0 the back key of the phone comes as an event (`is_back`) instead of folding the window; call it again with the new number |
| `x.present()` | `void` | the picture drawn in `sc` goes to the window |
| `x.poll(i64 ms)` | `PopupEvent` | the next touch, key or end, waiting at most `ms` milliseconds (-1: until it happens); kind 0 means nothing came |
| `x.close()` | `void` | close the window and give the terminal back as it was |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `popupcanvas_shr(i64 x, i64 n)` | `i64` | a logical right shift (>> keeps the sign) |
| `popupcanvas_event(i64 kind)` | `PopupEvent` |  |
| `popupcanvas_byte(i64 ms)` | `i64` | the next byte within ms (ms < 0: wait): -1 none came, -2 the input ended |
| `popupcanvas_number(String s)` | `i64` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

The screen window of the app cmf as a canvas: draw with any code written for `<canvas2d>` / `<draw2d>`, then `present()` shows it. It also gives the touch and key events.

## The first minute

```
#import <popupcanvas>
PopupCanvas win = PopupCanvas::open(480, 270);
if !win.ok { jout << win.why << "\n"; return; }
Canvas2d^ c = @win.sc;
while win.alive { c^.clear(Color::rgb(10, 20, 40)); win.present(); win.poll(16); }
win.close();
```

## The calls you need

| call | what it does |
|---|---|
| `PopupCanvas::open(w, h)` `available()` | the window; false outside cmf |
| `win.sc` | the canvas to draw on |
| `win.present()` | show the frame |
| `win.poll(ms)` | wait for an event; then `is_down` `is_move` `is_up` `is_key` `is_closed` `is_quit` `is_back` |
| `win.close()` | end |

## Mistakes that people make

* `win.ok` is false when this is not cmf (`win.why` says it): test it.
* Draw, then `present()`, then `poll()`: without `poll` the window gets no events.
* Close the window when you leave.

## Memory

One `SoftCanvas` of the size of the window.

## Cost

`present()` sends the whole picture to the app.
