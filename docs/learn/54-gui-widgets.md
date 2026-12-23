# 6.10 Windows: tabs and tables

For: someone new to the language. Subject: Windows (jexui). Assumes: lesson 17.
Next: [55-json-zip](55-json-zip.md)

## Teach

1. Save the program as `widgets.jex`.
2. A tab bar and a table are added to the same column; the table gets a fixed size of 200 by 36.
3. Send the mouse and the keys and read what each one answers: `tab:...`, `select:...`.
4. Work out the five lines by hand (the sizes and places are in the Read part), then run.

**Exercise:** Hide the table with `u.set_hidden("t", true)`, call `layout` again and say where it is now.

## Read

A tab bar is one widget: the names are written `One|Two|Three`, each tab is its name in letters of 8 dots plus 16 (so `One` is 40 wide, `Two` 40 and `Three` 56: they start at 0, 40 and 80). A press at x = 45 is in the second tab: the answer is `tab:tabs:1`; the Right key moves to the third: `tab:tabs:2`. A table takes a header line and the rows (`name|size` then `ab|1` ...). The header stays and the rows scroll; a table of 36 dots high shows the header and one row. The table starts under the tab bar (24 high), so its first row is at y from 42 to 58: a press at y = 45 selects row 0 (`select:t:0`), Down gives row 1 and End the last row, 2 (three data rows in all). The picture is drawn on a `SoftCanvas` (no window is needed): the tab that is selected is painted with the accent colour, the others with the panel colour.

## Show

```jex
#import <stdlib>
#import <softcanvas>
#import <jexui>

void main() {
    Jexui u = Jexui::make();
    i64 tabs = u.tabs(0, "tabs", "One|Two|Three");
    i64 table = u.table(0, "t", "name|size\nab|1\ncdef|22\ng|3");
    u.set_size(table, 200, 36);
    u.layout(300, 100);
    jout << u.mouse(1, 45, 5) << "\n";
    jout << u.key(Jexui::RIGHT()) << "\n";
    jout << u.mouse(1, 10, 45) << "\n";
    jout << u.key(Jexui::DOWN()) << " " << u.key(Jexui::END()) << "\n";
    jout << "selected row " << u.selected("t") << " of " << u.lines(table) << "\n";
    SoftCanvas sc;
    sc.make(300, 100);
    u.draw(@sc);
    jout << (sc.get(82, 2) == u.c_accent) << " " << (sc.get(2, 2) == u.c_panel) << "\n";
    sc.free();
    u.free();
}
```

Run it: `jexcmp 54-gui-widgets.jex -o prog && ./prog`. The output is:

```text
tab:tabs:1
tab:tabs:2
select:t:0
select:t:1 select:t:2
selected row 2 of 3
true true
```

The first press gives `tab:tabs:1`, the Right key `tab:tabs:2`. The press in the table selects row 0; then Down gives row 1 and End gives row 2. The table has 3 data rows and row 2 is selected. In the picture the pixel (82, 2) belongs to the third tab (selected): the accent colour: `true`; the pixel (2, 2) belongs to the first tab (not selected): the panel colour: `true`.
