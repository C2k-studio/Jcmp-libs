# Lesson: a menu in your tool

```
 What now?                      <- the title
 › install   get a tool         <- the arrow: the chosen line; the quiet words after it
   update   newer versions
   list
 Up/Down  Enter choose  Esc leave
```

1. `#import <menu>` and write the lines: `String items = "install\tget a tool\nupdate\tnewer versions";`
2. `i64 r = Menu::choose("What now?", items);` returns 0 for the first line, 1 for the second, -1 when the person pressed Esc.
3. For a long list use `Menu::palette`: the person types `ins` and only the lines that have i, n, s in that order stay, the best first.
4. For many settings use `Menu::settings(title, items, "1 0 1")`: Space turns a mark, Enter returns the new marks.
5. Keep the word on the command line too (`mytool install NAME`): a menu is never the only way.

Try it: `jexcmp examples/menu_demo.jex -o menu_demo && ./menu_demo palette`.
