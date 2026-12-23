# `<jexui>` — the widget toolkit: a tree of widgets, row / column layout with weights, focus, mouse and keys, a theme, drawing on any Canvas2d

Version 0.1.0 · source: [`libs/jexui.j`](../libs/jexui.j) · license MPL-2.0

## Install and use

```
jex install jexui        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove jexui         # take it away
```

In your program:

```
#import <jexui>
```

Build: `jexcmp program.jex -o program`

## What it is

The library part of the toolkit the owner named `jexui` (plan: simugui). Widgets are data (label, button, check box, text box, progress bar, spacer, row, column); `layout(w, h)` places them by simple rules written in the header so a test can compute them by hand; `mouse` and `key` route input and return event texts (`click:ok`, `check:dark:1`, `text:name:Ann`, `focus:name`); `draw` paints on any `Canvas2d` (SoftCanvas, GlCanvas, TermCanvas). No display is needed. It does not replace `<ui>` yet.

## The first minute

```
#import <jexui>
Jexui u = Jexui::make();
i64 bar = u.row(0, "bar", 4, 8);
u.button(bar, "ok", "OK");
u.textbox(0, "name", "Ann");
u.layout(320, 200);
String ev = u.mouse(1, 10, 10);   ev = u.mouse(3, 10, 10);   // "click:ok"
u.draw(@canvas);
```

## The calls you need

| call | what it does |
|---|---|
| `row` `col` `label` `button` `check` `textbox` `progress` `spacer` | add a widget: (parent, id, ...) returns its number; root is 0 |
| `set_weight(n, w)` `set_size(n, w, h)` | share of free room; fixed size |
| `layout(w, h)` then `x y w h (n)` | the place of every node |
| `mouse(action, x, y)` | 1 down, 2 move, 3 up; returns an event text or "" |
| `key(code)` | Tab, Shift-Tab, letters, Backspace, Left, Right, Home, End, Enter, space |
| `text(id)` `checked(id)` `focused()` `set_text` `set_progress` | read and change state |
| `textview` `list` `tabs` (parent, id, lines or names) | lines split by `\n`, tab names by `\|`; events `select:id:i`, `tab:id:i`; `selected(id)` |
| `table(parent, id, rows)` | header line + rows, cells split by `\|`; `select:id:i` counts data rows |
| `set_hidden(id, bool)` | hide a widget and its room (show only the page of the chosen tab) |
| `draw(@canvas)` | paint the whole picture |

## Mistakes that people make

* Call `layout` again after the window changes size or a widget is added.
* The key numbers are those of `<jextui>` (Tab 9, Enter 13, Backspace 127, arrows from 1114118).
* A click is a down and an up on the same widget.
* Pass the canvas with `@`.
* Free the toolkit.

## Memory

A few arrays of small values for each widget.

## Cost

Layout is O(n^2) in the number of widgets (n is small).

## See also

`<ui>`, `<jextui>`, `<jexgui>`, `<canvas2d>`, `<softcanvas>`.

## About (the header of the library)

```
jexui 0.1.0 -- the widget toolkit (the library part: the owner named it 2026-12-23, plan: orders/simu-plans/plan-simugui.md): a tree of widgets as data, a layout of rows and columns with fixed sizes and weights, focus with a tab order, the mouse and the keys routed to the widgets, a theme, and drawing on any Canvas2d (SoftCanvas, GlCanvas, TermCanvas ...). It runs with no display: tests and pictures use a SoftCanvas.   #import <jexui>   (license: MPL-2.0)
  using Jexui;   // the short form: then write the calls without Jexui::   (the full form Jexui::name(...) always works)
  Jexui u = Jexui::make();                                   // the root (node 0) is a column
  i64 bar = u.row(0, "bar", 4, 8);                           // a row inside node 0: id, padding, gap between its children
  i64 ok = u.button(bar, "ok", "OK");   u.label(bar, "msg", "ready");   u.spacer(bar, 1);   u.check(bar, "dark", "dark", false);     // children: (parent, id, text ...); spacer(parent, weight) takes the room that is left
  u.textbox(0, "name", "Ann");   u.progress(0, "p", 40);   u.set_weight(u.find("name"), 1);   u.set_size(ok, 80, 0);                     // set_weight: share of the free room; set_size: a fixed width / height (0: from the content)
  u.layout(320, 200);                                         // fills the place of every node: u.x(i) u.y(i) u.w(i) u.h(i)   (whole numbers, dots of the surface)
  String ev = u.mouse(1, 30, 10);   ev = u.mouse(3, 30, 10);   // 1 down, 2 move, 3 up: "click:ok", "check:dark:1", "focus:name" or ""
  ev = u.key(Jextui::TAB()) ...  u.key(97)                    // keys go to the widget that has the focus: Tab moves it (a text box takes letters, Backspace, Left, Right, Home, End)
  u.draw(@canvas);                                            // the whole picture on any Canvas2d^;  u.text("name")  u.checked("dark")  u.focused()  u.set_text(id, s)  u.set_progress(id, p)
The layout rules (so that a test can compute them by hand): a box has padding p and gap g; its children are placed one after the other along its main axis (a row: left to right, a column: top to bottom), each at its fixed size
or its natural size; the room that is left (the size of the box minus 2p, the gaps and the sizes) is shared among the children with a weight, in proportion to the weights (the last one takes what is left of the division); a child is
as wide (in a column) or as high (in a row) as the inside of the box unless it has a fixed size there. Natural sizes: a letter is 8 x 16 dots; a label is its text; a button its text + 16 wide and 24 high; a check box 24 + its text;
a text box 120 x 24; a progress bar 100 x 12; a spacer 0 x 0; a box is the sum of its children along its axis and the biggest across, plus 2p. A node outside its parent is cut to the room that is left (never a negative size).
Keys: this library uses its own numbers for the special keys: the ones of <jextui> (Jextui::TAB() ...), copied here as Jexui::TAB() ... so that no other library is needed.
```

## Example

File `examples/jexui.jex`; build and run it:

```
jexcmp examples/jexui.jex -o jexui && ./jexui
```

```jex
// a small form laid out and drawn without a display; prints the place of every widget
#import <stdlib>
#import <softcanvas>
#import <jexui>

fnv main() {
    Jexui u = Jexui::make();
    u.pad[0] = 4; u.gap[0] = 6;
    i64 bar = u.row(0, "bar", 0, 8);
    u.button(bar, "ok", "OK");
    u.spacer(bar, 1);
    u.check(bar, "dark", "dark", false);
    u.textbox(0, "name", "Ann");
    u.layout(320, 100);
    for i in 0..u.kind.len { jout << u.kind[i] << " " << u.x(i) << "," << u.y(i) << " " << u.w(i) << "x" << u.h(i) << "\n"; }
    jout << u.mouse(1, 10, 10) << u.mouse(3, 10, 10) << "\n";
    SoftCanvas sc;
    sc.make(320, 100);
    u.draw(@sc);
    sc.free();
    u.free();
}
```

Output:

```
col 0,0 320x100
row 4,4 312x24
button 4,4 32x24
spacer 44,4 208x24
check 260,4 56x24
textbox 4,34 312x24
click:ok
```
