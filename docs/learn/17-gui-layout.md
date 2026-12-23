# 6.9 A window: layout and events

For: someone new to the language. Subject: Windows (jexui). Assumes: lesson 5.
Next: [18-cookies](18-cookies.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Add a second button after the label and find out where it is.

## Read

`<jexui>` keeps the widgets as data: you add them to a tree (a row of a button, a label, a spacer and a check box), call `layout(width, height)` and every widget has a place (`x`, `y`, `w`, `h`). The rules are in the header and are simple enough to do by hand: the root has padding 4, so the row is at 4,4 and is 312 wide; a letter is 8 wide, so the button `OK` is 2 * 8 + 16 = 32 wide and 8 + 16 = 24 high; the label starts after the button and the gap of 8: 4 + 32 + 8 = 44; the spacer takes what is left (weight 1): 312 - 32 - 40 - 56 - 3 * 8 = 160; the check box starts at 44 + 40 + 8 + 160 + 8 = 260. The mouse is routed to the widgets: a press and a release on the button give the event `click:ok`; on the check box `check:dark:1`. Nothing needs a display: `draw` paints on any canvas (a window later).

## Show

```jex
#import <stdlib>
#import <jexui>

void main() {
    Jexui u = Jexui::make();
    u.pad[0] = 4;
    u.gap[0] = 6;
    i64 bar = u.row(0, "bar", 0, 8);
    i64 ok = u.button(bar, "ok", "OK");
    i64 msg = u.label(bar, "msg", "ready");
    i64 sp = u.spacer(bar, 1);
    i64 dark = u.check(bar, "dark", "dark", false);
    u.layout(320, 100);
    jout << "button " << u.x(ok) << "," << u.y(ok) << " " << u.w(ok) << "x" << u.h(ok) << "\n";
    jout << "label at " << u.x(msg) << ", spacer " << u.w(sp) << " wide, check at " << u.x(dark) << "\n";
    String down = u.mouse(1, 10, 10);
    String up = u.mouse(3, 10, 10);
    jout << "click gives [" << down << "] then [" << up << "]\n";
    u.mouse(1, 270, 10);
    jout << u.mouse(3, 270, 10) << " " << u.checked("dark") << "\n";
    u.free();
}
```

Run it: `jexcmp 17-gui-layout.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
button 4,4 32x24
label at 44, spacer 160 wide, check at 260
click gives [] then [click:ok]
check:dark:1 true
```
