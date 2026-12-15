# menu: menus for the terminal

```
#import <menu>
i64 r = Menu::choose("What now?", "install\tget a tool\nupdate\tnewer versions\nlist");   // the number of the line, -1 when Esc
```

* `Menu::choose(title, items)`: a list. Up/Down, Enter, a number 1-9, `q` or Esc.
* `Menu::palette(title, items)`: type to find. The letters must be in the text in the same order (`ins` finds `install`, `unstall`); a start of a word and letters that follow each other score more; the quiet words (after the tab) count too.
* `Menu::settings(title, items, "1 0 1")`: marks `[x]`/`[ ]`; Space turns one, Enter returns the marks (`"1 1 1"`), Esc returns `""`.
* Items: lines joined by `\n`; a line is `label` or `label<TAB>quiet words`.
* Pure parts, tested without a screen: `score`, `filter`, `render`, `mark_line`, `cut` (a letter is never cut in the middle).

The rules for a tool are in `CLI-STANDARD.md` section 12 of the compiler repository. A menu is never the only way: every choice is also a word of the command line.
